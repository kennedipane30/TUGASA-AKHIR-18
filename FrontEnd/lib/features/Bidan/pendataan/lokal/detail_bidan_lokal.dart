import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/config/api_client.dart';
import '../../../../core/lokal/local_database.dart';
import '../../../../service/imunisasi_service.dart';
import '../../../../service/kpsp_service.dart';
import '../../../../service/sinkron_service.dart';

/// Offline-first untuk halaman pemeriksaan bidan.
///
/// - Detail kunjungan (GET /bidan/pendaftaran/:id) disimpan di database HP setiap
///   kali berhasil diambil, sehingga halaman Catat/Edit Pemeriksaan tetap terbuka
///   saat offline.
/// - Pemeriksaan yang disimpan di HP (pending/gagal) ditimpakan ke detail, supaya
///   bidan melihat isian terakhirnya sendiri.

const _awalanDetail = 'detail_bidan:';

/// Gangguan jaringan (bukan error dari server).
bool galatJaringanBidan(Object e) =>
    e is DioException &&
    e.response == null &&
    (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.unknown);

/// Detail satu kunjungan untuk bidan beserta asal datanya.
class DetailBidanLokal {
  final Map<String, dynamic> detail;
  final bool offline;
  const DetailBidanLokal(this.detail, {this.offline = false});
}

/// Ambil detail dari server (lalu simpan salinannya di HP); bila server tidak
/// dapat dihubungi, pakai salinan di HP. Isian bidan yang belum terkirim selalu
/// ditimpakan.
Future<DetailBidanLokal> ambilDetailBidan(String pendaftaranId) async {
  final db = LocalDatabase.instance;
  Map<String, dynamic> detail;
  var offline = false;
  try {
    final r = await ApiClient.dio.get(
      '/bidan/pendaftaran/$pendaftaranId',
      options: Options(receiveTimeout: const Duration(seconds: 15)),
    );
    dynamic d = r.data;
    if (d is Map && d.containsKey('data')) d = d['data'];
    detail = Map<String, dynamic>.from(d as Map);
    await db.simpanInfo('$_awalanDetail$pendaftaranId', jsonEncode(detail));
  } catch (e) {
    if (!galatJaringanBidan(e)) rethrow;
    final simpan = await db.bacaInfo('$_awalanDetail$pendaftaranId');
    if (simpan == null) {
      throw StateError('Tidak ada jaringan dan data anak ini belum tersimpan di HP. '
          'Buka halaman ini sekali saat online agar dapat dipakai offline.');
    }
    detail = Map<String, dynamic>.from(jsonDecode(simpan) as Map);
    offline = true;
  }

  final lokal = await db.pemeriksaanUntuk(pendaftaranId);
  if (lokal != null) {
    if (lokal.statusData != StatusLokal.tersinkron) {
      final isi = jsonDecode(lokal.isiJson);
      if (isi is Map && isi.isNotEmpty) {
        _timpaIsiLokal(detail, Map<String, dynamic>.from(isi));
      }
    } else if (offline && lokal.paketServerJson != null) {
      final paket = jsonDecode(lokal.paketServerJson!);
      if (paket is Map) _timpaPaketServer(detail, Map<String, dynamic>.from(paket));
    }
  }
  // Riwayat imunisasi awal yang dicatat di HP.
  final anak = detail['anak'];
  final anakId = anak is Map ? (anak['id']?.toString() ?? '') : '';
  if (anakId.isNotEmpty) {
    final ra = await db.riwayatAwalUntuk(anakId);
    if (ra != null) {
      if (ra.statusData == StatusLokal.gagal) {
        detail['riwayat_awal_gagal'] = ra.pesanSync ?? 'Riwayat imunisasi ditolak server.';
      } else if (detail['status_riwayat_imunisasi'] != 'dikonfirmasi') {
        // Belum terkirim (atau salinan detail di HP masih lama): sudah dicatat bidan.
        detail['status_riwayat_imunisasi'] = 'dikonfirmasi';
      }
    }
  }
  return DetailBidanLokal(detail, offline: offline);
}

/// Simpan riwayat imunisasi sebelum posyandu di HP, lalu kirim ke server bila
/// online (ditunggu sebentar). Mengembalikan pesan untuk bidan.
Future<String> simpanRiwayatAwalLokal({
  required String anakId,
  required String status,
  required List<Map<String, dynamic>> items,
  required List<Map<String, dynamic>> mandiri,
}) async {
  final db = LocalDatabase.instance;
  final id = await db.simpanRiwayatAwal(
    anakId: anakId,
    isi: {'status': status, 'items': items, 'mandiri': mandiri},
  );
  final s = SinkronService.instance;
  unawaited(s.sinkronSekarang());
  final batas = DateTime.now().add(const Duration(seconds: 15));
  while (DateTime.now().isBefore(batas)) {
    final r = await db.riwayatAwal(id);
    if (r == null) break;
    if (r.statusData == StatusLokal.tersinkron) {
      return 'Riwayat imunisasi anak tersimpan ke server';
    }
    if (r.statusData == StatusLokal.gagal) {
      return 'Riwayat imunisasi ditolak server: ${r.pesanSync ?? '-'}';
    }
    if (!s.status.value.berjalan) break;
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }
  return 'Riwayat imunisasi tersimpan di HP dan akan dikirim otomatis saat online';
}

/// Simpan salinan detail beberapa kunjungan di HP (dipanggil saat antrean dimuat
/// online), beserta lembar KPSP dan kartu imunisasi anak, sehingga semua anak di
/// antrean dapat dibuka dan dicatat (termasuk imunisasi) saat offline.
Future<void> simpanDetailBidanUntukOffline(List<String> pendaftaranIds) async {
  final kpsp = KpspService();
  final imunisasi = ImunisasiService();
  final usiaTersimpan = <int>{};
  // Jadwal imunisasi rutin untuk form riwayat imunisasi awal (offline).
  try {
    await imunisasi.jadwalMaster();
  } catch (_) {}
  for (final id in pendaftaranIds) {
    try {
      final d = await ambilDetailBidan(id);
      if (d.offline) return; // jaringan putus: hentikan, coba lagi saat antrean dimuat ulang
      // Lembar KPSP sesuai umur anak ikut disimpan agar KPSP dapat diisi offline.
      final usia = int.tryParse(d.detail['usia_bulan']?.toString() ?? '') ?? 0;
      if (usia > 0 && usiaTersimpan.add(usia)) await kpsp.lembar(usia);
      // Kartu imunisasi anak ikut disimpan agar imunisasi dapat dicatat offline.
      final anak = d.detail['anak'];
      final anakId = anak is Map ? (anak['id']?.toString() ?? '') : '';
      if (anakId.isNotEmpty) await imunisasi.kartuAnak(anakId);
    } catch (_) {
      // Gagal satu anak tidak menghentikan yang lain.
    }
  }
}

/// Isian bidan di HP (body PUT /bidan/pendaftaran/:id/catatan) -> bentuk detail server.
void _timpaIsiLokal(Map<String, dynamic> detail, Map<String, dynamic> isi) {
  final lama = detail['catatan'];
  detail['catatan'] = {
    if (lama is Map) ...Map<String, dynamic>.from(lama),
    'catatan_evaluasi': isi['catatan_evaluasi'] ?? '',
    'saran_gizi': isi['saran_gizi'] ?? '',
    'foto_bukti': isi['foto_bukti'] ?? '',
  };
  final imun = isi['imunisasi'];
  detail['imunisasi'] = [
    if (imun is List)
      for (final e in imun.whereType<Map>())
        {
          'jenis_imunisasi_id': e['jenis_imunisasi_id'],
          'dosis_ke': e['dosis_ke'],
          'kondisi_anak': e['kondisi_anak'] ?? '',
        },
  ];
  final sup = isi['suplemen'];
  detail['suplemen'] = [
    if (sup is List)
      for (final e in sup.whereType<Map>())
        {
          'jenis': e['nama'] ?? '',
          'dosis': e['dosis'] ?? '',
          'jumlah': e['jumlah'] ?? 1,
          'satuan': e['satuan'] ?? '',
          'aturan_pakai': e['aturan_pakai'] ?? '',
          'catatan': e['catatan'] ?? '',
        },
  ];
  final kpsp = isi['kpsp'];
  if (kpsp is Map) {
    detail['kpsp'] = Map<String, dynamic>.from(kpsp);
  } else {
    detail.remove('kpsp');
  }
}

/// Paket pemeriksaan terbaru dari server (hasil sinkron) -> bentuk detail server.
void _timpaPaketServer(Map<String, dynamic> detail, Map<String, dynamic> paket) {
  if (paket['catatan'] is Map) detail['catatan'] = paket['catatan'];
  if (paket['imunisasi'] is List) detail['imunisasi'] = paket['imunisasi'];
  if (paket['suplemen'] is List) detail['suplemen'] = paket['suplemen'];
  if (paket['kpsp'] is Map) {
    detail['kpsp'] = paket['kpsp'];
  } else {
    detail.remove('kpsp');
  }
}
import 'package:dio/dio.dart';

import '../../../../core/lokal/local_database.dart';
import '../../../OrangTua/pendaftaran/pendaftaran_page.dart' show JadwalTerdekatData;
import '../pendataan_page.dart' show AntreanKader;

// ============================================================================
// PENDATAAN KADER - OFFLINE-FIRST
// Antrean pendataan dari server, atau dari database HP saat offline; pengukuran
// disimpan di HP lebih dulu lalu dikirim otomatis oleh sinkron.
// ============================================================================

/// Hasil memuat antrean pendataan: dari server, atau dari HP bila offline.
class DataAntreanKader {
  final JadwalTerdekatData? jadwal;
  final List<AntreanKader> antrean;
  final bool offline;

  const DataAntreanKader(this.jadwal, this.antrean, {this.offline = false});
}

/// Gangguan jaringan (bukan error dari server): pakai data di HP.
bool galatJaringan(Object e) =>
    e is DioException &&
    e.response == null &&
    (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.unknown);

/// Muat jadwal terdekat & antrean: server lebih dulu; bila tidak dapat dihubungi,
/// dari database lokal HP. Pengukuran yang belum terkirim selalu ikut ditandai.
Future<DataAntreanKader> muatAntreanKader() async {
  try {
    final j = await JadwalTerdekatData.ambil();
    final list = j == null ? <AntreanKader>[] : await AntreanKader.ambil(j.id);
    return DataAntreanKader(j, await AntreanKader.gabungLokal(list));
  } catch (e) {
    if (!galatJaringan(e)) rethrow;
    final r = await LocalDatabase.instance.jadwalAktifTerdekat();
    if (r == null) {
      throw StateError('Tidak ada jaringan dan data posyandu belum tersimpan di HP. '
          'Sambungkan internet sekali untuk mengambil data antrean.');
    }
    final tgl = DateTime.tryParse(r.tanggal) ?? DateTime.now();
    final j = JadwalTerdekatData(
      id: r.id,
      tanggal: tgl,
      jamMulai: r.jamMulai.length >= 5 ? r.jamMulai.substring(0, 5) : r.jamMulai,
      jamSelesai: (r.jamSelesai ?? '').length >= 5 ? r.jamSelesai!.substring(0, 5) : (r.jamSelesai ?? ''),
      lokasi: r.lokasi,
      pendaftaranBuka: null,
      checkinBuka: null,
      anak: const [],
    );
    final list = await AntreanKader.ambilLokal(r.id);
    return DataAntreanKader(j, await AntreanKader.gabungLokal(list), offline: true);
  }
}

/// Simpan pengukuran di HP lebih dulu (status pending); worker sinkron mengirimnya.
Future<void> simpanPengukuranLokal(
  AntreanKader a, {
  required double bb,
  required double tb,
  double? lk,
  double? lila,
  required String keluhan,
  required bool sakit,
  required bool asi,
  required String catatan,
}) =>
    LocalDatabase.instance.simpanPengukuran(
      pendaftaranId: a.pendaftaranId,
      anakId: a.anakId,
      bbKg: bb,
      tbCm: tb,
      lingkarKepalaCm: lk,
      lilaCm: lila,
      keluhan: keluhan,
      sedangSakit: sakit,
      asiEksklusif: asi,
      catatan: catatan,
    );
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/config/api_client.dart';
import '../../../../../core/lokal/cache_lokal.dart';

/// Hasil menjalankan satu perubahan akun di server.
enum _Hasil { berhasil, offline, ditolak }

/// Antrean perubahan akun petugas (kelola akun sekretaris) yang disimpan di HP.
///
/// Prinsip offline-first:
/// - Tambah, ubah, aktif/nonaktif, dan hapus akun disimpan di HP lebih dulu
///   (status "pending"), lalu dikirim ke server saat online.
/// - Akun baru BELUM dapat dipakai login sampai tersinkron, karena akunnya baru
///   dibuat di server saat dikirim. Begitu juga perubahan PIN / nonaktif / hapus
///   baru berlaku setelah tersinkron.
/// - Bila server menolak (mis. No. HP sudah dipakai), perubahan ditandai
///   "ditolak" beserta alasannya dan tidak dikirim ulang.
///
/// Antrean disimpan per akun sekretaris (lewat [CacheLokal]) sehingga tidak
/// terhapus walaupun HP dipakai login akun lain.
class AntreanAkun {
  AntreanAkun._();

  static const _kunci = 'antrean_akun';
  static const _uuid = Uuid();
  static Future<void>? _berjalan;

  // ------------------------------------------------------------------ penyimpanan

  static Future<List<Map<String, dynamic>>> semua() async {
    final d = await CacheLokal.baca(_kunci);
    if (d is! List) return [];
    return d.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> _tulis(List<Map<String, dynamic>> antrean) =>
      CacheLokal.simpanPasti(_kunci, antrean);

  /// Tambah satu perubahan ke antrean; mengembalikan kunci perubahan.
  static Future<String> tambahOp(String op, {int? id, String? lokal, required Map<String, dynamic> data}) async {
    final antrean = await semua();
    final kunci = _uuid.v4();
    antrean.add({
      'kunci': kunci,
      'op': op, // tambah | ubah | aktif | hapus
      if (id != null) 'id': id,
      if (lokal != null) 'lokal': lokal,
      'data': data,
      'status': 'pending',
      'waktu': DateTime.now().toIso8601String(),
    });
    await _tulis(antrean);
    return kunci;
  }

  /// Ganti seluruh antrean (dipakai saat menggabung perubahan untuk akun yang sama).
  static Future<void> simpanSemua(List<Map<String, dynamic>> antrean) => _tulis(antrean);

  /// Buang satu perubahan (mis. yang ditolak server, atau akun baru yang dibatalkan).
  static Future<void> buang(String kunci) async {
    final antrean = await semua();
    antrean.removeWhere((o) => o['kunci'] == kunci);
    await _tulis(antrean);
  }

  static Future<int> jumlahPending() async =>
      (await semua()).where((o) => o['status'] == 'pending').length;

  // ------------------------------------------------------------------ pengiriman

  /// Kirim semua perubahan "pending" ke server, berurutan dari yang terlama.
  /// Mengembalikan false bila berhenti karena server tidak dapat dihubungi
  /// (sisa perubahan dicoba lagi otomatis saat online).
  static Future<bool> kirim() async {
    // Satu pengiriman pada satu waktu; panggilan lain menunggu yang berjalan.
    while (_berjalan != null) {
      await _berjalan;
    }
    final selesai = Completer<void>();
    _berjalan = selesai.future;
    try {
      return await _kirimSekali();
    } finally {
      _berjalan = null;
      selesai.complete();
    }
  }

  static Future<bool> _kirimSekali() async {
    var antrean = await semua();
    for (final op in List<Map<String, dynamic>>.from(antrean)) {
      if (op['status'] != 'pending') continue;
      final (hasil, pesan) = await _jalankan(op);
      antrean = await semua();
      final i = antrean.indexWhere((o) => o['kunci'] == op['kunci']);
      if (i < 0) continue; // sudah dibuang pengguna selama pengiriman
      switch (hasil) {
        case _Hasil.berhasil:
          antrean.removeAt(i);
          await _tulis(antrean);
        case _Hasil.ditolak:
          antrean[i] = {...antrean[i], 'status': 'ditolak', 'pesan': pesan ?? 'Ditolak server'};
          await _tulis(antrean);
        case _Hasil.offline:
          return false;
      }
    }
    return true;
  }

  static Future<(_Hasil, String?)> _jalankan(Map<String, dynamic> op) async {
    final data = Map<String, dynamic>.from(op['data'] as Map? ?? {});
    final id = op['id'];
    try {
      switch (op['op']) {
        case 'tambah':
          await ApiClient.dio.post('/sekretaris/users', data: data);
        case 'ubah':
          await ApiClient.dio.put('/sekretaris/users/$id', data: data);
        case 'aktif':
          await ApiClient.dio.patch('/sekretaris/users/$id/aktif', data: data);
        case 'hapus':
          await ApiClient.dio.delete('/sekretaris/users/$id');
        default:
          return (_Hasil.ditolak, 'Perubahan tidak dikenal');
      }
      return (_Hasil.berhasil, null);
    } on DioException catch (e) {
      final r = e.response;
      // Tidak ada jawaban, sesi berakhir, atau server sedang bermasalah: coba lagi nanti.
      if (r == null || r.statusCode == 401 || (r.statusCode ?? 0) >= 500) {
        return (_Hasil.offline, null);
      }
      // Akun yang akan dihapus ternyata sudah tidak ada: anggap selesai.
      if (op['op'] == 'hapus' && r.statusCode == 404) return (_Hasil.berhasil, null);
      // Akun baru ditolak karena No. HP sudah ada: bisa jadi kiriman sebelumnya
      // sudah sampai tetapi jawabannya hilang. Cek daftar akun di server.
      if (op['op'] == 'tambah' && r.statusCode == 409 && await _sudahAda(data)) {
        return (_Hasil.berhasil, null);
      }
      final d = r.data;
      final pesan = d is Map && d['error'] != null ? d['error'].toString() : 'Ditolak server (kode ${r.statusCode})';
      return (_Hasil.ditolak, pesan);
    }
  }

  static Future<bool> _sudahAda(Map<String, dynamic> data) async {
    try {
      final res = await ApiClient.dio.get('/sekretaris/users');
      final list = (res.data['users'] as List?) ?? [];
      return list.whereType<Map>().any((u) =>
          u['no_hp']?.toString() == data['no_hp']?.toString() &&
          u['nama']?.toString().trim().toLowerCase() == data['nama']?.toString().trim().toLowerCase());
    } catch (_) {
      return false;
    }
  }
}
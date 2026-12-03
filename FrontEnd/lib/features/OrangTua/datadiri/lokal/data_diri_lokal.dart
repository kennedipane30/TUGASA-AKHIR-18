import 'dart:async';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/config/api_client.dart';
import '../../../../core/lokal/cache_lokal.dart';

/// Perubahan data diri yang ditolak server (mis. NIK sudah terdaftar).
class PerubahanDitolak implements Exception {
  final String pesan;
  const PerubahanDitolak(this.pesan);

  @override
  String toString() => pesan;
}

enum _Hasil { berhasil, offline, ditolak }

/// Antrean perubahan Data Diri orang tua (data orang tua, tambah / ubah / hapus /
/// arsip / aktifkan anak) yang disimpan di HP.
///
/// Prinsip offline-first:
/// - Setiap perubahan disimpan di HP lebih dulu (status "pending"), lalu
///   dikirim ke server saat online (langsung bila online, otomatis saat online
///   kembali lewat sinkron).
/// - Selama belum tersinkron, perubahan BELUM berlaku: data yang tampil dan
///   dipakai tetap data server terakhir.
/// - Bila server menolak, perubahan ditandai "ditolak" beserta alasannya dan
///   tidak dikirim ulang.
///
/// Antrean disimpan per akun (lewat [CacheLokal]) sehingga tidak hilang
/// walaupun HP dipakai login akun lain.
class AntreanDataDiri {
  AntreanDataDiri._();

  static const _kunci = 'antrean_data_diri';
  static const _uuid = Uuid();
  static Future<void>? _berjalan;

  static Future<List<Map<String, dynamic>>> semua() async {
    final d = await CacheLokal.baca(_kunci);
    if (d is! List) return [];
    return d.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> _tulis(List<Map<String, dynamic>> antrean) =>
      CacheLokal.simpanPasti(_kunci, antrean);

  /// Buang satu perubahan (mis. yang ditolak server).
  static Future<void> buang(String kunci) async {
    final antrean = await semua();
    antrean.removeWhere((o) => o['kunci'] == kunci);
    await _tulis(antrean);
  }

  /// Simpan perubahan di HP lalu coba kirim. Mengembalikan true bila sudah
  /// tersimpan di server, false bila baru tersimpan di HP (menunggu sinkron).
  /// Penolakan server diteruskan sebagai [PerubahanDitolak].
  static Future<bool> jalankan(
    String metode,
    String path, {
    Map<String, dynamic>? data,
    required String label,
  }) async {
    final antrean = await semua();
    final kunci = _uuid.v4();
    antrean.add({
      'kunci': kunci,
      'metode': metode,
      'path': path,
      if (data != null) 'data': data,
      'label': label,
      'status': 'pending',
      'waktu': DateTime.now().toIso8601String(),
    });
    await _tulis(antrean);
    await kirim();

    final op = (await semua()).where((o) => o['kunci'] == kunci).firstOrNull;
    if (op == null) return true;
    if (op['status'] == 'ditolak') {
      await buang(kunci);
      throw PerubahanDitolak((op['pesan'] ?? 'Ditolak server').toString());
    }
    return false;
  }

  /// Kirim semua perubahan "pending" berurutan dari yang terlama. Mengembalikan
  /// false bila berhenti karena server tidak dapat dihubungi.
  static Future<bool> kirim() async {
    while (_berjalan != null) {
      await _berjalan;
    }
    final selesai = Completer<void>();
    _berjalan = selesai.future;
    try {
      for (final op in await semua()) {
        if (op['status'] != 'pending') continue;
        final (hasil, pesan) = await _jalankanSatu(op);
        final antrean = await semua();
        final i = antrean.indexWhere((o) => o['kunci'] == op['kunci']);
        if (i < 0) continue;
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
    } finally {
      _berjalan = null;
      selesai.complete();
    }
  }

  static Future<(_Hasil, String?)> _jalankanSatu(Map<String, dynamic> op) async {
    try {
      await ApiClient.dio.request(
        op['path'].toString(),
        data: op['data'],
        options: Options(
          method: op['metode'].toString(),
          receiveTimeout: const Duration(seconds: 15),
        ),
      );
      return (_Hasil.berhasil, null);
    } on DioException catch (e) {
      final r = e.response;
      // Tidak ada jawaban, sesi berakhir, atau server bermasalah: coba lagi nanti.
      if (r == null || r.statusCode == 401 || (r.statusCode ?? 0) >= 500) {
        return (_Hasil.offline, null);
      }
      // Data anak yang akan dihapus ternyata sudah tidak ada: anggap selesai.
      if (op['metode'] == 'DELETE' && r.statusCode == 404) return (_Hasil.berhasil, null);
      final d = r.data;
      final pesan = d is Map && d['error'] != null
          ? d['error'].toString()
          : 'Ditolak server (kode ${r.statusCode})';
      return (_Hasil.ditolak, pesan);
    }
  }
}
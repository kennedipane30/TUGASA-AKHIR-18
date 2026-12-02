import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../token_storage.dart';
import 'local_database.dart';

/// Salinan jawaban server (GET) di HP agar halaman lihat data (Semua Anak,
/// Riwayat Pemeriksaan, Imunisasi Anak) tetap dapat dibuka saat offline.
/// Dipakai akun sekretaris, kader & bidan. Salinan disimpan per akun
/// (id akun + posyandu dari token login), jadi HP yang dipakai bergantian
/// beberapa akun tidak saling menghapus salinan, dan setiap akun hanya
/// membaca salinannya sendiri.
class CacheLokal {
  CacheLokal._();

  static const _awalan = 'cache:';
  static const _awalanWaktu = 'cache_waktu:';

  /// "uid|pos" dari token login; kosong bila belum login.
  static Future<String> _akun() async {
    try {
      final t = await TokenStorage.read();
      if (t == null) return '';
      final b = t.split('.');
      if (b.length != 3) return '';
      final isi = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(b[1]))));
      if (isi is! Map) return '';
      return '${isi['uid'] ?? ''}|${isi['pos'] ?? ''}';
    } catch (_) {
      return '';
    }
  }

  static Future<String> _kunci(String awalan, String kunci) async => '$awalan${await _akun()}:$kunci';

  /// Ambil dari server lalu simpan salinannya. Bila server tidak dapat dihubungi
  /// (tidak ada jawaban), pakai salinan terakhir di HP; bila belum ada salinan,
  /// galat jaringan diteruskan.
  static Future<dynamic> ambil(String kunci, Future<dynamic> Function() server) async {
    try {
      final d = await server();
      await simpan(kunci, d);
      return d;
    } on DioException catch (e) {
      if (e.response != null) rethrow;
      final s = await baca(kunci);
      if (s == null) rethrow;
      return s;
    }
  }

  static Future<void> simpan(String kunci, dynamic data) async {
    try {
      await LocalDatabase.instance.simpanInfo(await _kunci(_awalan, kunci), jsonEncode(data));
    } catch (_) {}
  }

  /// Seperti [simpan], tetapi galat diteruskan. Dipakai untuk data yang tidak
  /// boleh hilang diam-diam (mis. antrean perubahan akun yang belum terkirim).
  static Future<void> simpanPasti(String kunci, dynamic data) async {
    await LocalDatabase.instance.simpanInfo(await _kunci(_awalan, kunci), jsonEncode(data));
  }

  static Future<dynamic> baca(String kunci) async {
    try {
      final s = await LocalDatabase.instance.bacaInfo(await _kunci(_awalan, kunci));
      return s == null ? null : jsonDecode(s);
    } catch (_) {
      return null;
    }
  }

  // ------------------------------------------------------------------ foto bukti

  static Future<Directory> _folderFoto() async {
    final dasar = await getApplicationSupportDirectory();
    final d = Directory('${dasar.path}/cache_bukti');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  /// Nama file aman (nama dari server, tanpa garis miring).
  static String _namaFile(String nama) => nama.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

  /// Simpan salinan foto bukti dari server.
  static Future<void> simpanFoto(String nama, List<int> bytes) async {
    if (nama.isEmpty || bytes.isEmpty) return;
    try {
      final d = await _folderFoto();
      await File('${d.path}/${_namaFile(nama)}').writeAsBytes(bytes, flush: true);
    } catch (_) {}
  }

  /// Salinan foto bukti di HP; null bila belum ada.
  static Future<List<int>?> bacaFoto(String nama) async {
    if (nama.isEmpty) return null;
    try {
      final f = File('${(await _folderFoto()).path}/${_namaFile(nama)}');
      return await f.exists() ? await f.readAsBytes() : null;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> adaFoto(String nama) async => (await bacaFoto(nama)) != null;

  /// Hapus semua salinan foto.
  static Future<void> hapusSemuaFoto() async {
    try {
      final d = await _folderFoto();
      if (await d.exists()) await d.delete(recursive: true);
    } catch (_) {}
  }

  /// Semua nama foto bukti (kunci "foto_bukti") di dalam JSON.
  static Set<String> cariFoto(dynamic v) {
    final out = <String>{};
    void jalan(dynamic x) {
      if (x is Map) {
        x.forEach((k, nilai) {
          if (k == 'foto_bukti' && nilai is String && nilai.trim().isNotEmpty) {
            out.add(nilai.trim());
          } else {
            jalan(nilai);
          }
        });
      } else if (x is List) {
        x.forEach(jalan);
      }
    }

    jalan(v);
    return out;
  }

  /// true bila [nama] belum berhasil dijalankan dalam [jeda] terakhir. Dipakai
  /// untuk membatasi penyimpanan data offline di latar belakang.
  static Future<bool> perluJalan(String nama, Duration jeda) async {
    try {
      final s = await LocalDatabase.instance.bacaInfo(await _kunci(_awalanWaktu, nama));
      final lalu = int.tryParse(s ?? '');
      final kini = DateTime.now().millisecondsSinceEpoch;
      return lalu == null || kini - lalu >= jeda.inMilliseconds;
    } catch (_) {
      return false;
    }
  }

  /// Catat bahwa [nama] baru saja selesai dijalankan.
  static Future<void> tandaiJalan(String nama) async {
    try {
      await LocalDatabase.instance
          .simpanInfo(await _kunci(_awalanWaktu, nama), '${DateTime.now().millisecondsSinceEpoch}');
    } catch (_) {}
  }
}
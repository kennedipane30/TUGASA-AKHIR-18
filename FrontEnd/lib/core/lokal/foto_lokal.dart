import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Foto bukti yang diambil saat offline.
///
/// Foto disimpan di folder aplikasi HP dan diberi nama "lokal:<uuid>.<ext>".
/// Nama ini dipakai sementara di isian bidan (foto_bukti). Saat sinkron, foto
/// diunggah ke server lebih dulu, lalu nama lokal di isian diganti nama file
/// dari server sebelum data dikirim.
class FotoLokal {
  FotoLokal._();

  static const awalan = 'lokal:';

  static bool adalah(String? nama) => nama != null && nama.startsWith(awalan);

  static Future<Directory> _folder() async {
    final dasar = await getApplicationSupportDirectory();
    final d = Directory('${dasar.path}/bukti_lokal');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  /// Salin foto ke folder aplikasi; mengembalikan nama "lokal:...".
  static Future<String> simpan(String path) async {
    final titik = path.lastIndexOf('.');
    final ext = titik >= 0 && titik > path.lastIndexOf(RegExp(r'[\\/]'))
        ? path.substring(titik + 1).toLowerCase()
        : 'jpg';
    final nama = '${const Uuid().v4()}.$ext';
    final d = await _folder();
    await File(path).copy('${d.path}/$nama');
    return '$awalan$nama';
  }

  /// File foto lokal; null bila bukan foto lokal atau file sudah tidak ada.
  static Future<File?> file(String nama) async {
    if (!adalah(nama)) return null;
    final d = await _folder();
    final f = File('${d.path}/${nama.substring(awalan.length)}');
    return await f.exists() ? f : null;
  }

  static Future<void> hapus(String nama) async {
    try {
      final f = await file(nama);
      if (f != null) await f.delete();
    } catch (_) {}
  }

  /// Semua nama foto lokal di dalam JSON (dicari sampai ke dalam list/map).
  static Set<String> cari(dynamic v) {
    final out = <String>{};
    void jalan(dynamic x) {
      if (x is String) {
        if (adalah(x)) out.add(x);
      } else if (x is Map) {
        x.values.forEach(jalan);
      } else if (x is List) {
        x.forEach(jalan);
      }
    }

    jalan(v);
    return out;
  }

  /// Ganti nama foto lokal di dalam JSON sesuai [peta] (lokal -> nama server).
  static dynamic ganti(dynamic v, Map<String, String> peta) {
    if (v is String) return peta[v] ?? v;
    if (v is Map) return v.map((k, x) => MapEntry(k, ganti(x, peta)));
    if (v is List) return v.map((x) => ganti(x, peta)).toList();
    return v;
  }
}
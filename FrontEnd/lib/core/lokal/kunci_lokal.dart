import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

/// Rahasia yang disimpan di Android Keystore (lewat flutter_secure_storage):
///   - kunci enkripsi database lokal (dibuat acak sekali per instalasi),
///   - ID perangkat (UUID) untuk header X-Perangkat-ID saat sinkron.
///
/// Keduanya tetap ada setelah logout; hilang bila aplikasi di-uninstall
/// (database lokal juga ikut terhapus).
class KunciLokal {
  KunciLokal._();

  static const _s = FlutterSecureStorage();
  static const _kunciDb = 'kunci_db_lokal';
  static const _perangkat = 'perangkat_id';

  static String? _cacheKunci;
  static String? _cachePerangkat;

  /// Kunci database lokal: 64 karakter heksadesimal (32 byte acak).
  static Future<String> kunciDatabase() async {
    final ada = _cacheKunci ?? await _s.read(key: _kunciDb);
    if (ada != null && ada.isNotEmpty) return _cacheKunci = ada;
    final baru = _acakHex(32);
    await _s.write(key: _kunciDb, value: baru);
    return _cacheKunci = baru;
  }

  /// ID perangkat (UUID v4), dibuat sekali lalu dipakai terus.
  static Future<String> perangkatId() async {
    final ada = _cachePerangkat ?? await _s.read(key: _perangkat);
    if (ada != null && ada.isNotEmpty) return _cachePerangkat = ada;
    final baru = const Uuid().v4();
    await _s.write(key: _perangkat, value: baru);
    return _cachePerangkat = baru;
  }

  static String _acakHex(int jumlahByte) {
    final r = Random.secure();
    final b = StringBuffer();
    for (var i = 0; i < jumlahByte; i++) {
      b.write(r.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return b.toString();
  }
}
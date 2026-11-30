import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/token_storage.dart';
import '../../service/sinkron_service.dart';
import 'auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final _svc = AuthService();

  Map<String, dynamic>? user;
  bool loading = false;
  bool initialized = false;

  String? get role => user?['role'];

  /// Data akun terakhir disimpan di HP (Keystore) agar aplikasi tetap dapat
  /// dibuka saat offline tanpa harus login ulang.
  static const _simpanan = FlutterSecureStorage();
  static const _kunciUser = 'user_cache';

  Future<void> _simpanUser(Map<String, dynamic>? u) async {
    try {
      if (u == null) {
        await _simpanan.delete(key: _kunciUser);
      } else {
        await _simpanan.write(key: _kunciUser, value: jsonEncode(u));
      }
    } catch (e) {
      debugPrint('data akun gagal disimpan di HP: $e');
    }
  }

  Future<Map<String, dynamic>?> _bacaUser() async {
    try {
      if (await TokenStorage.read() == null) return null;
      final s = await _simpanan.read(key: _kunciUser);
      if (s == null) return null;
      return Map<String, dynamic>.from(jsonDecode(s) as Map);
    } catch (_) {
      return null;
    }
  }

  /// true bila PIN dibuat/direset petugas dan wajib diganti pemilik akun.
  bool get wajibGantiPin => user?['wajib_ganti_pin'] == true;

  /// Memulihkan sesi dari token tersimpan.
  ///
  /// Apa pun hasilnya, [initialized] wajib menjadi true: selama masih false,
  /// main.dart menahan layar di CircularProgressIndicator. Maka pemanggilan
  /// dibatasi waktu dan dibungkus try/finally, supaya backend yang mati atau
  /// alamat yang salah berujung ke halaman login, bukan loading tanpa henti.
  Future<void> restoreSession() async {
    try {
      user = await _svc.me().timeout(const Duration(seconds: 15));
      await _simpanUser(user);
      // Sesi pulih: kirim antrean HP & ambil perubahan server.
      if (user != null) SinkronService.instance.setelahSimpan();
    } catch (e) {
      // Server tidak dapat dihubungi (offline): pakai data akun di HP.
      debugPrint('restoreSession offline: $e');
      user = await _bacaUser();
    } finally {
      initialized = true;
      notifyListeners();
    }
  }

  /// [noHp]: format +62 (mis. +6281234567890).
  Future<void> login(String noHp, String pin) async {
    loading = true;
    notifyListeners();
    try {
      user = await _svc.login(noHp, pin);
      await _simpanUser(user);
      // Login berhasil: ambil data posyandu ke database lokal & kirim antrean HP.
      SinkronService.instance.setelahSimpan();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _svc.logout();
    await _simpanUser(null);
    user = null;
    notifyListeners();
  }
}
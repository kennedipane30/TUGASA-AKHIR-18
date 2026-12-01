import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/config/api_client.dart';
import 'sinkron_service.dart';

/// Status koneksi aplikasi untuk ditampilkan di beranda.
enum StatusKoneksi {
  /// Belum pernah dicek.
  memeriksa,

  /// HP terhubung dan server merespons.
  online,

  /// Tidak ada jaringan, atau server tidak merespons.
  offline,
}

/// Memantau koneksi HP ke server: perubahan jaringan HP (WiFi / data) dan
/// cek server (GET /health, batas 3 detik) setiap 30 detik.
class KoneksiService {
  KoneksiService._();
  static final KoneksiService instance = KoneksiService._();

  static const batasCek = Duration(seconds: 3);
  static const jedaCek = Duration(seconds: 30);

  final status = ValueNotifier<StatusKoneksi>(StatusKoneksi.memeriksa);

  final _koneksi = Connectivity();
  late final Dio _dio = Dio(BaseOptions(baseUrl: ApiClient.baseUrl));
  StreamSubscription<List<ConnectivityResult>>? _pantau;
  Timer? _timer;
  bool _mengecek = false;

  /// Mulai memantau (aman dipanggil berkali-kali).
  void mulai() {
    if (_pantau != null) return;
    _pantau = _koneksi.onConnectivityChanged.listen((_) => cek());
    _timer = Timer.periodic(jedaCek, (_) => cek());
    cek();
  }

  /// Berhenti memantau.
  Future<void> berhenti() async {
    await _pantau?.cancel();
    _pantau = null;
    _timer?.cancel();
    _timer = null;
  }

  /// Cek sekarang: jaringan HP, lalu server.
  Future<void> cek() async {
    if (_mengecek) return;
    _mengecek = true;
    try {
      final jaringan = await _koneksi.checkConnectivity();
      final adaJaringan = jaringan.any((x) => x != ConnectivityResult.none);
      final baru = adaJaringan && await _serverSehat() ? StatusKoneksi.online : StatusKoneksi.offline;
      final lama = status.value;
      status.value = baru;
      // Baru kembali online: kirim data HP yang belum terkirim.
      if (lama == StatusKoneksi.offline && baru == StatusKoneksi.online) {
        SinkronService.instance.setelahSimpan();
      }
    } catch (_) {
      status.value = StatusKoneksi.offline;
    } finally {
      _mengecek = false;
    }
  }

  Future<bool> _serverSehat() async {
    try {
      final r = await _dio
          .get('/health', options: Options(sendTimeout: batasCek, receiveTimeout: batasCek))
          .timeout(batasCek + const Duration(milliseconds: 500));
      final d = r.data;
      return r.statusCode == 200 && d is Map && d['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }
}
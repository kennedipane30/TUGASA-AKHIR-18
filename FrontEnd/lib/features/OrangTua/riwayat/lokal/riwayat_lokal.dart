import 'package:dio/dio.dart';

import '../../../../core/config/api_client.dart';
import '../../../../core/lokal/cache_lokal.dart';
import '../../../../service/imunisasi_service.dart';
import '../../datadiri/data_orang_tua_page.dart' show KeluargaApi;

/// Data orang tua untuk Grafik Perkembangan dan Riwayat Pemeriksaan yang
/// disimpan di HP. Saat online data diambil dari server lalu disalin ke HP;
/// saat offline salinan terakhir yang dipakai. Salinan disimpan per akun,
/// jadi tidak hilang walaupun HP dipakai login akun lain.
class RiwayatOrangTuaLokal {
  RiwayatOrangTuaLokal._();

  static const _pathRiwayat = '/riwayat';
  static const _pathKeluarga = '/keluarga';
  static const _pathImunisasi = '/imunisasi';
  static const _tugas = 'riwayat_orangtua';

  static Options get _opsi => Options(receiveTimeout: const Duration(seconds: 15));

  static Future<dynamic> _getRiwayat() async =>
      (await ApiClient.dio.get(_pathRiwayat, options: _opsi)).data;

  static Future<dynamic> _getImunisasi() async =>
      (await ApiClient.dio.get(_pathImunisasi, options: _opsi)).data;

  /// Riwayat pemeriksaan semua anak (isi sama dengan GET /riwayat).
  static Future<dynamic> riwayat() => CacheLokal.ambil(_pathRiwayat, _getRiwayat);

  /// Data keluarga (isi sama dengan KeluargaApi.ambil()).
  static Future<Map<String, dynamic>> keluarga() async {
    final d = await CacheLokal.ambil(_pathKeluarga, KeluargaApi.ambil);
    return Map<String, dynamic>.from(d as Map);
  }

  /// Daftar jenis imunisasi (isi sama dengan GET /imunisasi).
  static Future<dynamic> masterImunisasi() => CacheLokal.ambil(_pathImunisasi, _getImunisasi);

  static bool _sedangMenyimpan = false;

  /// Dipanggil dari beranda orang tua: simpan riwayat, data keluarga, jenis
  /// imunisasi, dan foto bukti imunisasi di HP agar Grafik Perkembangan dan
  /// Riwayat Pemeriksaan dapat dibuka saat offline tanpa perlu dibuka lebih dulu.
  /// Diulang paling cepat tiap 10 menit supaya data baru ikut tersimpan.
  static Future<void> simpanUntukOffline() async {
    if (_sedangMenyimpan) return;
    if (!await CacheLokal.perluJalan(_tugas, const Duration(minutes: 10))) return;
    _sedangMenyimpan = true;
    try {
      final riwayat = await _getRiwayat();
      await CacheLokal.simpan(_pathRiwayat, riwayat);
      await CacheLokal.simpan(_pathKeluarga, await KeluargaApi.ambil());
      await CacheLokal.simpan(_pathImunisasi, await _getImunisasi());

      final imunisasi = ImunisasiService();
      for (final foto in CacheLokal.cariFoto(riwayat)) {
        if (await CacheLokal.adaFoto(foto)) continue;
        try {
          await imunisasi.ambilBukti(foto);
        } on Exception {
          // foto gagal: dicoba lagi pada penyimpanan berikutnya
        }
      }
      await CacheLokal.tandaiJalan(_tugas);
    } on Exception {
      // offline / gagal: dicoba lagi saat beranda dibuka berikutnya
    } finally {
      _sedangMenyimpan = false;
    }
  }
}
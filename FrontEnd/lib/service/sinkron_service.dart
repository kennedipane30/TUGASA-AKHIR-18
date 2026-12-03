import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../core/config/api_client.dart';
import '../features/Bidan/pendataan/lokal/foto_lokal.dart';
import '../features/Sekretaris/akun/lokal/akun_lokal.dart';
import '../features/OrangTua/datadiri/lokal/data_diri_lokal.dart';
import '../features/Kader/keluarga/lokal/keluarga_lokal.dart';
import '../core/lokal/kunci_lokal.dart';
import '../core/lokal/local_database.dart';
import '../core/token_storage.dart';

/// Nama tugas latar belakang (Android WorkManager).
const _tugasBerkala = 'posyanducare-sinkron-berkala';
const _tugasTertunda = 'posyanducare-sinkron-tertunda';
const _namaTugas = 'sinkronPosyanduCare';

/// Titik masuk tugas latar belakang: dijalankan Android walau aplikasi tertutup,
/// ketika HP terhubung ke jaringan.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      final hasil = await SinkronService.instance.sinkronSekarang(dariLatar: true);
      // false = Android mencoba lagi nanti (mis. server belum dapat dihubungi).
      return hasil != HasilSinkron.gagalJaringan;
    } catch (e) {
      debugPrint('sinkron latar gagal: $e');
      return false;
    }
  });
}

enum HasilSinkron {
  berhasil, // health OK, antrean terkirim, perubahan server diambil
  offline, // HP tidak terhubung ke jaringan apa pun: tidak dicoba
  gagalJaringan, // server tidak merespons / melewati batas waktu
  tidakLogin, // belum login atau sesi berakhir
  ditunda, // ada data akun lain yang belum terkirim
}

/// Status sinkron untuk ditampilkan di layar.
@immutable
class StatusSinkron {
  final bool berjalan;
  final HasilSinkron? hasilTerakhir;
  final DateTime? terakhirBerhasil;
  final String? pesan;

  const StatusSinkron({
    this.berjalan = false,
    this.hasilTerakhir,
    this.terakhirBerhasil,
    this.pesan,
  });

  StatusSinkron salin({
    bool? berjalan,
    HasilSinkron? hasilTerakhir,
    DateTime? terakhirBerhasil,
    String? pesan,
  }) =>
      StatusSinkron(
        berjalan: berjalan ?? this.berjalan,
        hasilTerakhir: hasilTerakhir ?? this.hasilTerakhir,
        terakhirBerhasil: terakhirBerhasil ?? this.terakhirBerhasil,
        pesan: pesan,
      );
}

/// Worker sinkron offline-first.
///
/// Alur satu kali sinkron:
///   1. Tidak ada jaringan -> tidak dicoba, data menunggu di HP.
///   2. GET /health (batas 3 detik).
///   3. PUSH antrean pending per paket 20 data (batas 5 detik), data lama lebih dulu,
///      sampai antrean habis. Jawaban per data diterapkan ke database lokal.
///   4. PULL perubahan sejak waktu sinkron terakhir (jam server).
///
/// Gagal -> dicoba lagi dengan jeda 30 detik, 1 menit, 2 menit (lalu tiap 2 menit),
/// dan langsung dicoba saat HP kembali terhubung. Saat aplikasi tertutup, Android
/// WorkManager menjalankan sinkron ketika jaringan tersedia.
class SinkronService {
  SinkronService._();
  static final SinkronService instance = SinkronService._();

  static const batasHealth = Duration(seconds: 3);
  static const batasKirim = Duration(seconds: 5);
  static const batasTerimaPull = Duration(seconds: 30);
  static const jedaUlang = [
    Duration(seconds: 10),
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 2),
  ];
  static const paket = 20;
  static const _maksPaketSekaliJalan = 50;

  final status = ValueNotifier<StatusSinkron>(const StatusSinkron());

  final _koneksi = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _pantauKoneksi;
  Timer? _timerUlang;
  int _percobaan = 0;
  bool _berjalan = false;
  bool _mintaLagi = false;
  bool _dimulai = false;

  late final Dio _dio = Dio(BaseOptions(baseUrl: ApiClient.baseUrl));

  LocalDatabase get _db => LocalDatabase.instance;

  // ------------------------------------------------------------------ mulai / berhenti

  /// Dipanggil sekali di main(): pantau koneksi, daftarkan tugas latar belakang.
  Future<void> mulai() async {
    if (_dimulai) return;
    _dimulai = true;
    try {
      await Workmanager().initialize(callbackDispatcher);
      await Workmanager().registerPeriodicTask(
        _tugasBerkala,
        _namaTugas,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
    } catch (e) {
      debugPrint('workmanager gagal disiapkan: $e');
    }

    _pantauKoneksi = _koneksi.onConnectivityChanged.listen((hasil) {
      if (_adaJaringan(hasil)) {
        // Begitu koneksi kembali, antrean dikirim. Jeda 2 detik: jaringan HP
        // yang baru tersambung biasanya belum langsung dapat dipakai.
        _percobaan = 0;
        _timerUlang?.cancel();
        _timerUlang = Timer(const Duration(seconds: 2), () => unawaited(sinkronSekarang()));
      }
    });
    unawaited(sinkronSekarang());
  }

  Future<void> berhenti() async {
    await _pantauKoneksi?.cancel();
    _pantauKoneksi = null;
    _timerUlang?.cancel();
    _dimulai = false;
  }

  /// Minta Android menjalankan sinkron saat jaringan tersedia (juga bila aplikasi
  /// ditutup). Dipanggil setelah data disimpan di HP saat offline / sinkron gagal.
  Future<void> jadwalkanLatar() async {
    try {
      await Workmanager().registerOneOffTask(
        _tugasTertunda,
        _namaTugas,
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingWorkPolicy.replace,
        initialDelay: const Duration(seconds: 10),
      );
    } catch (e) {
      debugPrint('jadwal sinkron latar gagal: $e');
    }
  }

  /// Dipanggil setelah data disimpan di HP: kirim segera bila online.
  void setelahSimpan() {
    unawaited(sinkronSekarang());
  }

  // ------------------------------------------------------------------ sinkron

  /// Jalankan satu kali sinkron. Panggilan saat sinkron sedang berjalan tidak
  /// dobel: sinkron diulang sekali lagi setelah yang sekarang selesai.
  Future<HasilSinkron> sinkronSekarang({bool dariLatar = false}) async {
    if (_berjalan) {
      _mintaLagi = true;
      return HasilSinkron.berhasil;
    }
    _berjalan = true;
    _ubahStatus(berjalan: true);
    HasilSinkron hasil;
    try {
      do {
        _mintaLagi = false;
        hasil = await _sinkronSekali();
      } while (_mintaLagi && hasil == HasilSinkron.berhasil);
    } catch (e, st) {
      debugPrint('sinkron gagal: $e');
      debugPrintStack(stackTrace: st);
      hasil = HasilSinkron.gagalJaringan;
    } finally {
      _berjalan = false;
    }

    if (hasil == HasilSinkron.berhasil) {
      _percobaan = 0;
      _timerUlang?.cancel();
      _ubahStatus(berjalan: false, hasil: hasil, terakhirBerhasil: DateTime.now());
    } else {
      _ubahStatus(berjalan: false, hasil: hasil, pesan: _pesanHasil(hasil));
      if (!dariLatar &&
          (hasil == HasilSinkron.gagalJaringan || hasil == HasilSinkron.offline)) {
        if (await _db.jumlahPending() > 0) await jadwalkanLatar();
        if (hasil == HasilSinkron.gagalJaringan) _jadwalkanUlang();
      }
    }
    return hasil;
  }

  Future<HasilSinkron> _sinkronSekali() async {
    // 1. Ada jaringan?
    if (!_adaJaringan(await _koneksi.checkConnectivity())) return HasilSinkron.offline;

    // 2. Sudah login? (role & posyandu dibaca dari token)
    final token = await TokenStorage.read();
    final akun = _AkunToken.dari(token);
    if (token == null || akun == null) return HasilSinkron.tidakLogin;

    // Data belum terkirim dicatat per peran beserta pemiliknya. Satu HP boleh
    // dipakai bergantian (mis. akun kader lalu akun bidan): data setiap peran
    // dikirim oleh akun pemiliknya sendiri. Data peran ini milik akun lain
    // (mis. kader lain) ditunda sampai akun pemiliknya masuk kembali.
    final kunciPeran = '$_awalanPemilikPeran${akun.role}';
    final pemilikPeran = await _db.bacaInfo(kunciPeran);
    if (pemilikPeran != null &&
        pemilikPeran != akun.pemilik &&
        await _db.jumlahPendingPeran(akun.role) > 0) {
      return HasilSinkron.ditunda;
    }

    // Akun/posyandu lain: salinan server (termasuk salinan halaman lihat data)
    // dibuang; data yang belum terkirim tetap disimpan.
    final pemilik = await _db.bacaInfo(LocalDatabase.infoPosyandu);
    if (pemilik != null && pemilik != akun.pemilik) {
      final simpanPeran = <String, String>{};
      for (final p in const ['kader', 'bidan']) {
        final v = await _db.bacaInfo('$_awalanPemilikPeran$p');
        if (v != null) simpanPeran['$_awalanPemilikPeran$p'] = v;
      }
      await _db.hapusSalinanServer();
      // Salinan foto bukti tidak dihapus: dipakai lagi saat akun sebelumnya
      // login kembali (salinan data lihat-offline juga disimpan per akun).
      for (final e in simpanPeran.entries) {
        await _db.simpanInfo(e.key, e.value);
      }
    }
    await _db.simpanInfo(LocalDatabase.infoPosyandu, akun.pemilik);
    if (akun.role == 'kader' || akun.role == 'bidan') {
      await _db.simpanInfo(kunciPeran, akun.pemilik);
    }

    // Sekretaris: kirim perubahan akun petugas (kelola akun) yang tersimpan di HP.
    if (akun.role == 'sekretaris') {
      return await AntreanAkun.kirim() ? HasilSinkron.berhasil : HasilSinkron.gagalJaringan;
    }

    // Orang tua: kirim perubahan Data Diri yang tersimpan di HP.
    if (akun.role == 'orang_tua') {
      return await AntreanDataDiri.kirim() ? HasilSinkron.berhasil : HasilSinkron.gagalJaringan;
    }

    // Hanya kader & bidan yang mengirim / mengambil data sinkron.
    if (akun.role != 'kader' && akun.role != 'bidan') return HasilSinkron.berhasil;

    final header = await _header(token);

    // 3. Server merespons?
    if (!await _sehat()) return HasilSinkron.gagalJaringan;

    // 4a. Bidan: foto bukti yang diambil saat offline diunggah lebih dulu, lalu
    //     nama foto di isian diganti nama file dari server.
    if (akun.role == 'bidan' && !await _unggahFotoTertunda(header)) {
      return HasilSinkron.gagalJaringan;
    }

    // 4b. Kader: kirim perubahan data keluarga (ubah keluarga, tambah / ubah
    //     anak) yang tersimpan di HP.
    if (akun.role == 'kader' && !await AntreanKeluargaKader.kirim()) {
      return HasilSinkron.gagalJaringan;
    }

    // 4. Push antrean (data lama lebih dulu) sampai habis. Data yang sudah dicoba
    //    pada sinkron ini tidak dikirim lagi (mis. dijawab error oleh server).
    final sudahDicoba = <String>{};
    for (var i = 0; i < _maksPaketSekaliJalan; i++) {
      final items = (await _ambilAntrean(akun.role, paket + sudahDicoba.length))
          .where((x) => !sudahDicoba.contains(x['id']))
          .take(paket)
          .toList();
      if (items.isEmpty) break;
      sudahDicoba.addAll(items.map((x) => x['id'].toString()));
      final hasil = await _push(items, header);
      if (hasil == null) return HasilSinkron.gagalJaringan;
      if (hasil == _HasilPush.sesiBerakhir) return HasilSinkron.tidakLogin;
      if (hasil == _HasilPush.semuaError) return HasilSinkron.gagalJaringan;
    }

    // 5. Pull perubahan dari server.
    final pull = await _pull(header);
    if (pull == _HasilPush.sesiBerakhir) return HasilSinkron.tidakLogin;
    if (pull == null) return HasilSinkron.gagalJaringan;
    return HasilSinkron.berhasil;
  }

  Future<List<Map<String, dynamic>>> _ambilAntrean(String role, int batas) async {
    if (role == 'kader') {
      final rows = await _db.pengukuranPending(batas: batas);
      return rows.map(_db.itemPushPengukuran).toList();
    }
    // Bidan: riwayat imunisasi awal, pemeriksaan & rujukan digabung, data lama
    // lebih dulu (server mendahulukan riwayat imunisasi awal dalam satu paket).
    final riwayat = await _db.riwayatAwalPending(batas: batas);
    final periksa = await _db.pemeriksaanPending(batas: batas);
    final rujuk = await _db.rujukanPending(batas: batas);
    final antrean = <(int, Map<String, dynamic>)>[
      for (final x in riwayat) (x.diubahLokal, _db.itemPushRiwayatAwal(x)),
      for (final x in periksa) (x.diubahLokal, _db.itemPushPemeriksaan(x)),
      for (final x in rujuk) (x.diubahLokal, _db.itemPushRujukan(x)),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return antrean.take(batas).map((x) => x.$2).toList();
  }

  /// Unggah foto lokal yang dipakai data pending (riwayat imunisasi awal &
  /// pemeriksaan bidan). false = gagal jaringan (push ditunda).
  Future<bool> _unggahFotoTertunda(Map<String, String> header) async {
    final peta = <String, String>{};
    Future<bool> proses(String isiJson, Future<void> Function(String) simpan) async {
      final isi = jsonDecode(isiJson);
      final lokal = FotoLokal.cari(isi);
      if (lokal.isEmpty) return true;
      for (final n in lokal) {
        if (peta.containsKey(n)) continue;
        final f = await FotoLokal.file(n);
        if (f == null) {
          peta[n] = ''; // file hilang: data tetap dikirim tanpa foto
          continue;
        }
        final nama = await _unggahFoto(f, header);
        if (nama == null) return false;
        peta[n] = nama;
      }
      await simpan(jsonEncode(FotoLokal.ganti(isi, peta)));
      return true;
    }

    for (final r in await _db.riwayatAwalPending(batas: 500)) {
      if (!await proses(r.isiJson, (s) => _db.ubahIsiRiwayatAwal(r.id, s))) return false;
    }
    for (final r in await _db.pemeriksaanPending(batas: 500)) {
      if (!await proses(r.isiJson, (s) => _db.ubahIsiPemeriksaan(r.id, s))) return false;
    }
    for (final n in peta.keys) {
      await FotoLokal.hapus(n);
    }
    return true;
  }

  Future<String?> _unggahFoto(File f, Map<String, String> header) async {
    try {
      final form = FormData.fromMap({
        'file': await MultipartFile.fromFile(f.path, filename: f.uri.pathSegments.last),
      });
      final r = await _dio.post(
        '/imunisasi/bukti',
        data: form,
        options: Options(
          headers: header,
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      final d = _isi(r.data);
      final nama = d is Map ? d['nama']?.toString() : null;
      return (nama == null || nama.isEmpty) ? null : nama;
    } on DioException catch (e) {
      debugPrint('unggah foto gagal: ${e.type} ${e.response?.statusCode}');
      return null;
    }
  }

  Future<bool> _sehat() async {
    try {
      final r = await _dio.get(
        '/health',
        options: Options(
          sendTimeout: batasHealth,
          receiveTimeout: batasHealth,
        ),
      ).timeout(batasHealth + const Duration(milliseconds: 500));
      final d = r.data;
      return r.statusCode == 200 && d is Map && d['status'] == 'ok';
    } on DioException catch (e) {
      debugPrint('health gagal: ${e.type}');
      return false;
    } on TimeoutException {
      return false;
    }
  }

  /// null = gagal jaringan / batas waktu (data tetap pending).
  Future<_HasilPush?> _push(List<Map<String, dynamic>> items, Map<String, String> header) async {
    try {
      final r = await _dio.post(
        '/sync/push',
        data: {'items': items},
        options: Options(
          headers: header,
          sendTimeout: batasKirim,
          receiveTimeout: batasKirim,
        ),
      ).timeout(batasKirim + const Duration(seconds: 1));
      final d = _isi(r.data);
      final hasil = d is Map ? d['hasil'] : null;
      if (hasil is! List) return null;
      await _db.terapkanHasilPush(hasil);
      final waktu = d is Map ? d['waktu_server']?.toString() : null;
      if (waktu != null) await _db.simpanInfo(LocalDatabase.infoPushTerakhir, waktu);
      final semuaError =
          hasil.isNotEmpty && hasil.every((h) => h is Map && h['status'] == 'error');
      return semuaError ? _HasilPush.semuaError : _HasilPush.ok;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) return _HasilPush.sesiBerakhir;
      debugPrint('push gagal: ${e.type} ${e.response?.statusCode} ${e.response?.data}');
      return null;
    } on TimeoutException {
      return null;
    }
  }

  /// Naikkan bila isi pull bertambah (mis. 2 = rujukan & data anak rujukan):
  /// HP yang sudah pernah sinkron akan melakukan sinkron penuh sekali.
  static const _versiPull = '2';
  static const _infoVersiPull = 'versi_pull';

  Future<_HasilPush?> _pull(Map<String, String> header) async {
    try {
      if (await _db.bacaInfo(_infoVersiPull) != _versiPull) {
        await _db.hapusInfo(LocalDatabase.infoPullTerakhir);
      }
      final since = await _db.bacaInfo(LocalDatabase.infoPullTerakhir);
      final r = await _dio.get(
        '/sync/pull',
        queryParameters: {if (since != null && since.isNotEmpty) 'since': since},
        options: Options(
          headers: header,
          sendTimeout: batasKirim,
          receiveTimeout: batasTerimaPull,
        ),
      );
      final d = _isi(r.data);
      if (d is! Map) return null;
      await _db.terapkanPull(Map<String, dynamic>.from(d));
      await _db.simpanInfo(_infoVersiPull, _versiPull);
      return _HasilPush.ok;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) return _HasilPush.sesiBerakhir;
      debugPrint('pull gagal: ${e.type} ${e.response?.statusCode}');
      return null;
    }
  }

  Future<Map<String, String>> _header(String token) async => {
        'Authorization': 'Bearer $token',
        'X-Perangkat-ID': await KunciLokal.perangkatId(),
        'X-Platform': 'android',
        'X-Nama-Perangkat': 'android',
        'X-Versi-Aplikasi': '1.0.0',
      };

  // ------------------------------------------------------------------ jeda ulang

  void _jadwalkanUlang() {
    _timerUlang?.cancel();
    final jeda = jedaUlang[_percobaan < jedaUlang.length ? _percobaan : jedaUlang.length - 1];
    _percobaan++;
    _timerUlang = Timer(jeda, () => unawaited(sinkronSekarang()));
  }

  // ------------------------------------------------------------------ bantuan

  static const _awalanPemilikPeran = 'pemilik_peran:';

  static bool _adaJaringan(List<ConnectivityResult> hasil) =>
      hasil.any((x) => x != ConnectivityResult.none);

  static dynamic _isi(dynamic d) => d is Map && d.containsKey('data') ? d['data'] : d;

  static String? _pesanHasil(HasilSinkron h) => switch (h) {
        HasilSinkron.offline => 'Tidak ada jaringan. Data tersimpan di HP dan dikirim otomatis saat online.',
        HasilSinkron.gagalJaringan => 'Server belum dapat dihubungi. Data tetap aman di HP dan dikirim ulang otomatis.',
        HasilSinkron.tidakLogin => 'Sesi berakhir. Silakan masuk kembali agar data dapat dikirim.',
        HasilSinkron.ditunda => 'Ada data akun lain yang belum terkirim di HP ini.',
        HasilSinkron.berhasil => null,
      };

  void _ubahStatus({
    required bool berjalan,
    HasilSinkron? hasil,
    DateTime? terakhirBerhasil,
    String? pesan,
  }) {
    status.value = status.value.salin(
      berjalan: berjalan,
      hasilTerakhir: hasil,
      terakhirBerhasil: terakhirBerhasil,
      pesan: pesan,
    );
  }
}

enum _HasilPush { ok, semuaError, sesiBerakhir }

/// Isi token login (JWT): uid, role, pos. Hanya dibaca, tidak diverifikasi
/// (verifikasi tetap di server).
class _AkunToken {
  final String uid;
  final String role;
  final String pos;

  const _AkunToken(this.uid, this.role, this.pos);

  String get pemilik => '$uid|$pos';

  static _AkunToken? dari(String? token) {
    if (token == null) return null;
    final bagian = token.split('.');
    if (bagian.length != 3) return null;
    try {
      final isi = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(bagian[1]))));
      if (isi is! Map) return null;
      return _AkunToken(
        isi['uid']?.toString() ?? '',
        isi['role']?.toString() ?? '',
        isi['pos']?.toString() ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/config/api_client.dart';
import '../core/lokal/cache_lokal.dart';
import '../core/pages/notifikasi/notifikasi_page.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> notifikasiLatarBelakang(RemoteMessage message) async {
  await Firebase.initializeApp();
}

final Options _opsi = Options(receiveTimeout: const Duration(seconds: 15));

class NotifikasiItem {
  final String id;
  final String jenis;
  final String judul;
  final String isi;
  final String? objekId;
  final String objekTabel;
  final DateTime dibuat;
  bool sudahDibaca;

  NotifikasiItem({
    required this.id,
    required this.jenis,
    required this.judul,
    required this.isi,
    required this.objekId,
    this.objekTabel = '',
    required this.dibuat,
    required this.sudahDibaca,
  });

  factory NotifikasiItem.fromApi(Map<String, dynamic> j) {
    final t = DateTime.tryParse(j['created_at']?.toString() ?? '');
    return NotifikasiItem(
      id: j['id']?.toString() ?? '',
      jenis: j['jenis']?.toString() ?? '',
      judul: j['judul']?.toString() ?? '',
      isi: j['isi']?.toString() ?? '',
      objekId: j['objek_id']?.toString(),
      objekTabel: j['objek_tabel']?.toString() ?? '',
      dibuat: (t ?? DateTime.now()).toLocal(),
      sudahDibaca: j['sudah_dibaca'] == true,
    );
  }
}

class NotifikasiService {
  NotifikasiService._();
  static final NotifikasiService instance = NotifikasiService._();

  static const AndroidNotificationChannel _kanal = AndroidNotificationChannel(
    'jadwal_posyandu',
    'Jadwal Posyandu',
    description: 'Pengingat jadwal posyandu dan pembukaan check-in',
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin _lokal = FlutterLocalNotificationsPlugin();

  /// Jumlah notifikasi belum dibaca (untuk lencana lonceng).
  final ValueNotifier<int> belumDibaca = ValueNotifier<int>(0);

  /// Bertambah setiap ada notifikasi baru (halaman daftar memuat ulang).
  final ValueNotifier<int> versi = ValueNotifier<int>(0);

  bool _siap = false;
  bool _firebaseSiap = false;
  bool _masuk = false;
  bool _bukaTertunda = false;
  String? _idTertunda;
  String? _jenisTertunda;
  String? _objekTertunda;
  String? _token;
  Timer? _timer;
  StreamSubscription<String>? _subToken;
  StreamSubscription<RemoteMessage>? _subPesan;
  StreamSubscription<RemoteMessage>? _subBuka;

  // -------------------------------------------------------------------------
  // Inisialisasi
  // -------------------------------------------------------------------------
  Future<void> init() async {
    if (_siap) return;
    _siap = true;

    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(notifikasiLatarBelakang);
      _firebaseSiap = true;
    } catch (e) {
      debugPrint('notifikasi: Firebase gagal diinisialisasi: $e');
    }

    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _lokal.initialize(
        const InitializationSettings(android: android, iOS: ios),
        onDidReceiveNotificationResponse: (r) => _bukaDariPayload(r.payload),
      );
      await _lokal
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_kanal);

      final awalLokal = await _lokal.getNotificationAppLaunchDetails();
      if (awalLokal?.didNotificationLaunchApp == true) {
        final (id, jenis, objek) = _bacaPayload(awalLokal?.notificationResponse?.payload);
        _bukaTertunda = true;
        _idTertunda = id;
        _jenisTertunda = jenis;
        _objekTertunda = objek;
      }
    } catch (e) {
      debugPrint('notifikasi: notifikasi lokal gagal diinisialisasi: $e');
    }

    if (!_firebaseSiap) return;

    try {
      final fm = FirebaseMessaging.instance;
      await fm.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      _subPesan = FirebaseMessaging.onMessage.listen(_pesanDepan);
      _subBuka = FirebaseMessaging.onMessageOpenedApp.listen(
        (m) => bukaHalaman(
          notifikasiId: m.data['notifikasi_id']?.toString(),
          jenis: m.data['jenis']?.toString(),
          objekId: (m.data['anak_id'] ?? m.data['objek_id'])?.toString(),
        ),
      );
      _subToken = fm.onTokenRefresh.listen((t) {
        _token = t;
        if (_masuk) _kirimToken(t);
      });

      final awal = await fm.getInitialMessage();
      if (awal != null) {
        _bukaTertunda = true;
        _idTertunda = awal.data['notifikasi_id']?.toString();
        _jenisTertunda = awal.data['jenis']?.toString();
        _objekTertunda = (awal.data['anak_id'] ?? awal.data['objek_id'])?.toString();
      }
    } catch (e) {
      debugPrint('notifikasi: FCM gagal diinisialisasi: $e');
    }
  }

  void dispose() {
    _timer?.cancel();
    _subToken?.cancel();
    _subPesan?.cancel();
    _subBuka?.cancel();
  }

  // -------------------------------------------------------------------------
  // Sesi
  // -------------------------------------------------------------------------
  Future<void> setelahLogin() async {
    if (_masuk) return;
    _masuk = true;

    await perbaruiJumlah();
    unawaited(simpanUntukOffline());
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) {
        unawaited(perbaruiJumlah());
        // Daftar notifikasi disimpan di HP paling cepat tiap 10 menit.
        unawaited(simpanUntukOffline());
      },
    );

    if (_firebaseSiap) {
      try {
        final fm = FirebaseMessaging.instance;
        await fm.requestPermission(alert: true, badge: true, sound: true);
        final t = await fm.getToken();
        if (t != null && t.isNotEmpty) {
          _token = t;
          await _kirimToken(t);
        }
      } catch (e) {
        debugPrint('notifikasi: gagal mengambil token FCM: $e');
      }
    }

    if (_bukaTertunda) {
      _bukaTertunda = false;
      final id = _idTertunda;
      final jenis = _jenisTertunda;
      final objek = _objekTertunda;
      _idTertunda = null;
      _jenisTertunda = null;
      _objekTertunda = null;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => bukaHalaman(notifikasiId: id, jenis: jenis, objekId: objek),
      );
    }
  }

  /// Dipanggil sebelum logout (token akun masih berlaku).
  Future<void> sebelumLogout() async {
    final t = _token;
    if (t == null || t.isEmpty) return;
    try {
      await ApiClient.dio.delete(
        '/perangkat/token',
        data: {'token': t},
        options: _opsi,
      );
    } catch (_) {}
  }

  /// Dipanggil setelah sesi berakhir.
  Future<void> setelahLogout() async {
    if (!_masuk) return;
    _masuk = false;
    _timer?.cancel();
    _timer = null;
    belumDibaca.value = 0;
    if (_firebaseSiap) {
      try {
        await FirebaseMessaging.instance.deleteToken();
      } catch (_) {}
    }
    _token = null;
  }

  Future<void> _kirimToken(String token) async {
    try {
      await ApiClient.dio.post(
        '/perangkat/token',
        data: {
          'token': token,
          'platform': defaultTargetPlatform.name,
          'nama_perangkat': defaultTargetPlatform.name,
          'versi_aplikasi': '1.0.0',
        },
        options: _opsi,
      );
    } catch (e) {
      debugPrint('notifikasi: gagal mengirim token perangkat: $e');
    }
  }

  // -------------------------------------------------------------------------
  // Pesan masuk
  // -------------------------------------------------------------------------
  Future<void> _pesanDepan(RemoteMessage m) async {
    final judul = m.notification?.title ??
        m.data['judul']?.toString() ??
        'Posyandu';
    final isi = m.notification?.body ?? m.data['isi']?.toString() ?? '';

    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _lokal.show(
          DateTime.now().millisecondsSinceEpoch ~/ 1000 % 2147483647,
          judul,
          isi,
          NotificationDetails(
            android: AndroidNotificationDetails(
              _kanal.id,
              _kanal.name,
              channelDescription: _kanal.description,
              importance: Importance.high,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
              styleInformation: BigTextStyleInformation(isi),
            ),
          ),
          payload: [
            m.data['notifikasi_id']?.toString() ?? '',
            m.data['jenis']?.toString() ?? '',
            (m.data['anak_id'] ?? m.data['objek_id'])?.toString() ?? '',
          ].join('|'),
        );
      } catch (e) {
        debugPrint('notifikasi: gagal menampilkan notifikasi: $e');
      }
    }

    versi.value++;
    await perbaruiJumlah();
  }

  /// Payload notifikasi lokal: "notifikasi_id|jenis|objek_id".
  (String?, String?, String?) _bacaPayload(String? p) {
    if (p == null || p.isEmpty) return (null, null, null);
    final b = p.split('|');
    String? ambil(int i) => (i < b.length && b[i].isNotEmpty) ? b[i] : null;
    return (ambil(0), ambil(1), ambil(2));
  }

  void _bukaDariPayload(String? p) {
    final (id, jenis, objek) = _bacaPayload(p);
    bukaHalaman(notifikasiId: id, jenis: jenis, objekId: objek);
  }

  /// Membuka tujuan notifikasi. Peringatan 2T/BGM langsung ke detail anak
  /// (petugas) atau grafik anak (orang tua); selain itu ke daftar notifikasi.
  void bukaHalaman({String? notifikasiId, String? jenis, String? objekId}) {
    final nav = navigatorKey.currentState;
    if (!_masuk || nav == null) {
      _bukaTertunda = true;
      _idTertunda = notifikasiId;
      _jenisTertunda = jenis;
      _objekTertunda = objekId;
      return;
    }
    if (notifikasiId != null && notifikasiId.isNotEmpty) {
      tandaiDibaca(notifikasiId);
    }
    bukaObjekNotifikasi(nav, jenis ?? '', objekId);
  }

  // -------------------------------------------------------------------------
  // API
  // -------------------------------------------------------------------------
  // ---------------------------------------------------------------- salinan HP
  //
  // Halaman pertama daftar notifikasi (semua & belum dibaca) dan jumlah belum
  // dibaca disimpan di HP per akun, jadi notifikasi tetap dapat dilihat saat
  // offline dan tidak hilang walaupun HP dipakai akun lain.

  static const _kunciJumlah = '/notifikasi/jumlah-belum-dibaca';
  static String _kunciDaftar(bool hanyaBelumDibaca) =>
      '/notifikasi?belum_dibaca=$hanyaBelumDibaca';

  Future<dynamic> _serverDaftar(int limit, int offset, bool hanyaBelumDibaca) async {
    final r = await ApiClient.dio.get(
      '/notifikasi',
      queryParameters: {
        'limit': limit,
        'offset': offset,
        if (hanyaBelumDibaca) 'belum_dibaca': 'true',
      },
      options: _opsi,
    );
    return r.data;
  }

  bool _sedangMenyimpan = false;

  /// Simpan daftar notifikasi di HP agar dapat dilihat saat offline tanpa perlu
  /// membuka halaman notifikasi. Diulang paling cepat tiap 10 menit.
  Future<void> simpanUntukOffline() async {
    if (!_masuk || _sedangMenyimpan) return;
    if (!await CacheLokal.perluJalan('notifikasi', const Duration(minutes: 10))) return;
    _sedangMenyimpan = true;
    try {
      for (final belum in const [false, true]) {
        await CacheLokal.simpan(_kunciDaftar(belum), await _serverDaftar(20, 0, belum));
      }
      await CacheLokal.tandaiJalan('notifikasi');
    } on DioException {
      // offline / gagal: dicoba lagi pada pengecekan berikutnya
    } finally {
      _sedangMenyimpan = false;
    }
  }

  Future<(List<NotifikasiItem>, int)> ambil({
    int limit = 20,
    int offset = 0,
    bool hanyaBelumDibaca = false,
  }) async {
    final halamanPertama = offset == 0 && limit == 20;
    dynamic d;
    var dariHp = false;
    try {
      d = await _serverDaftar(limit, offset, hanyaBelumDibaca);
      if (halamanPertama) await CacheLokal.simpan(_kunciDaftar(hanyaBelumDibaca), d);
    } on DioException catch (e) {
      // Offline: pakai salinan halaman pertama yang tersimpan di HP.
      if (e.response != null || !halamanPertama) rethrow;
      d = await CacheLokal.baca(_kunciDaftar(hanyaBelumDibaca));
      if (d == null) rethrow;
      dariHp = true;
    }
    final list = <NotifikasiItem>[];
    var total = 0;
    if (d is Map) {
      final data = d['data'];
      if (data is List) {
        for (final e in data) {
          if (e is Map) {
            list.add(NotifikasiItem.fromApi(Map<String, dynamic>.from(e)));
          }
        }
      }
      total = int.tryParse(d['total']?.toString() ?? '') ?? list.length;
      // Salinan HP hanya berisi halaman pertama: tidak ada halaman berikutnya.
      if (dariHp) total = list.length;
      final belum = int.tryParse(d['belum_dibaca']?.toString() ?? '');
      if (belum != null && !dariHp) belumDibaca.value = belum;
    }
    return (list, total);
  }

  Future<void> perbaruiJumlah() async {
    if (!_masuk) return;
    try {
      final r = await ApiClient.dio.get(
        '/notifikasi/jumlah-belum-dibaca',
        options: _opsi,
      );
      final d = r.data;
      dynamic v;
      if (d is Map) {
        v = d['data'] is Map ? (d['data'] as Map)['belum_dibaca'] : d['belum_dibaca'];
      }
      belumDibaca.value = int.tryParse(v?.toString() ?? '') ?? 0;
      await CacheLokal.simpan(_kunciJumlah, belumDibaca.value);
    } on DioException catch (e) {
      // Offline: tampilkan jumlah belum dibaca terakhir yang tersimpan di HP.
      if (e.response == null) {
        final simpan = await CacheLokal.baca(_kunciJumlah);
        if (simpan is int && _masuk) belumDibaca.value = simpan;
      }
    } catch (_) {}
  }

  Future<void> tandaiDibaca(String id) async {
    try {
      await ApiClient.dio.patch('/notifikasi/$id/baca', options: _opsi);
    } catch (_) {}
    await perbaruiJumlah();
  }

  Future<void> tandaiSemuaDibaca() async {
    await ApiClient.dio.post('/notifikasi/baca-semua', options: _opsi);
    belumDibaca.value = 0;
  }

  Future<void> hapus(String id) async {
    await ApiClient.dio.delete('/notifikasi/$id', options: _opsi);
    await perbaruiJumlah();
  }

  /// Hapus beberapa notifikasi terpilih. Mengembalikan jumlah yang terhapus.
  Future<int> hapusBanyak(List<String> ids) async {
    if (ids.isEmpty) return 0;
    final r = await ApiClient.dio.post(
      '/notifikasi/hapus',
      data: {'ids': ids},
      options: _opsi,
    );
    await perbaruiJumlah();
    return _jumlahDihapus(r.data);
  }

  /// Hapus semua notifikasi; [hanyaSudahDibaca] = hanya yang sudah dibaca.
  /// Mengembalikan jumlah yang terhapus.
  Future<int> hapusSemua({bool hanyaSudahDibaca = false}) async {
    final r = await ApiClient.dio.post(
      '/notifikasi/hapus-semua',
      queryParameters: {
        if (hanyaSudahDibaca) 'sudah_dibaca': 'true',
      },
      options: _opsi,
    );
    if (!hanyaSudahDibaca) belumDibaca.value = 0;
    await perbaruiJumlah();
    return _jumlahDihapus(r.data);
  }

  int _jumlahDihapus(dynamic d) {
    if (d is Map && d['data'] is Map) {
      return int.tryParse((d['data'] as Map)['dihapus']?.toString() ?? '') ?? 0;
    }
    return 0;
  }
}
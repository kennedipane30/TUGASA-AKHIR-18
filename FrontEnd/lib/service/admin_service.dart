import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../core/config/api_client.dart';
import '../core/lokal/cache_lokal.dart';
import '../core/utils/posyandu.dart';
import '../features/Sekretaris/akun/lokal/akun_lokal.dart';

class StaffAkun {
  final int id; // 0 bila akun baru belum tersinkron
  final String nama;
  final String role; // kader | bidan
  final String posyandu;
  final bool aktif;
  final String noHp; // format +62, dipakai untuk login

  /// Id sementara akun baru yang masih di HP (belum ada di server).
  final String idLokal;

  /// '' (tersinkron), 'pending' (menunggu dikirim), atau 'ditolak'.
  final String statusSinkron;

  /// Alasan penolakan server (bila [statusSinkron] == 'ditolak').
  final String pesanSinkron;

  /// Kunci perubahan di antrean yang terakhir mengenai akun ini.
  final String kunciPerubahan;

  /// Hapus akun sudah disimpan di HP tetapi belum dikirim.
  final bool akanDihapus;

  const StaffAkun({
    required this.id,
    required this.nama,
    required this.role,
    required this.posyandu,
    required this.aktif,
    this.noHp = '',
    this.idLokal = '',
    this.statusSinkron = '',
    this.pesanSinkron = '',
    this.kunciPerubahan = '',
    this.akanDihapus = false,
  });

  String get labelPeran => role == 'bidan' ? 'Bidan' : 'Kader';
  String get labelPosyandu => posyanduLabel(posyandu);

  /// Akun baru yang belum ada di server (belum dapat dipakai login).
  bool get belumTersinkron => idLokal.isNotEmpty;
  bool get pending => statusSinkron == 'pending';
  bool get ditolak => statusSinkron == 'ditolak';

  /// Teks keterangan sinkron untuk ditampilkan; '' bila sudah tersinkron.
  String get labelSinkron {
    if (ditolak) return 'Ditolak: $pesanSinkron';
    if (!pending) return '';
    if (belumTersinkron) return 'Belum tersinkron, belum dapat dipakai login';
    if (akanDihapus) return 'Akan dihapus saat online';
    return 'Perubahan menunggu sinkron';
  }

  factory StaffAkun.fromJson(Map<String, dynamic> j) => StaffAkun(
        id: (j['id'] as num).toInt(),
        nama: (j['nama'] ?? '').toString(),
        role: (j['role'] ?? '').toString(),
        posyandu: (j['posyandu'] ?? '').toString(),
        aktif: j['is_active'] == true,
        noHp: (j['no_hp'] ?? '').toString(),
      );

  StaffAkun salin({
    String? nama,
    String? role,
    bool? aktif,
    String? noHp,
    String? statusSinkron,
    String? pesanSinkron,
    String? kunciPerubahan,
    bool? akanDihapus,
  }) =>
      StaffAkun(
        id: id,
        nama: nama ?? this.nama,
        role: role ?? this.role,
        posyandu: posyandu,
        aktif: aktif ?? this.aktif,
        noHp: noHp ?? this.noHp,
        idLokal: idLokal,
        statusSinkron: statusSinkron ?? this.statusSinkron,
        pesanSinkron: pesanSinkron ?? this.pesanSinkron,
        kunciPerubahan: kunciPerubahan ?? this.kunciPerubahan,
        akanDihapus: akanDihapus ?? this.akanDihapus,
      );
}

String posyanduLabel(String kode) => labelPosyandu(kode);

/// Layanan akun untuk sekretaris. Server hanya mengembalikan dan mengubah
/// akun milik desa sekretaris yang sedang login. Semua akun memakai PIN 6 digit.
///
/// Offline-first: tambah, ubah, aktif/nonaktif, dan hapus disimpan di HP dulu
/// lalu dikirim ke server (langsung bila online, otomatis saat online kembali).
/// Method tersebut mengembalikan true bila sudah tersimpan di server, false bila
/// baru tersimpan di HP. Penolakan server saat online diteruskan sebagai galat.
class AdminService {
  static const _kunciDaftar = '/sekretaris/users';

  String _pesan(DioException e) {
    final d = e.response?.data;
    if (d is Map && d['error'] != null) return d['error'].toString();
    return 'Tidak dapat terhubung ke server';
  }

  /// Daftar akun: dari server (salinannya disimpan di HP), atau salinan terakhir
  /// saat offline, ditambah perubahan yang belum terkirim.
  Future<List<StaffAkun>> daftarStaff() async {
    await AntreanAkun.kirim();
    List<StaffAkun> dasar;
    try {
      final res = await ApiClient.dio.get(_kunciDaftar);
      final list = (res.data['users'] as List?) ?? [];
      await CacheLokal.simpan(_kunciDaftar, list);
      dasar = _dariJson(list);
    } on DioException catch (e) {
      final simpan = e.response == null ? await CacheLokal.baca(_kunciDaftar) : null;
      if (simpan is! List) throw Exception(_pesan(e));
      dasar = _dariJson(simpan);
    }
    return _gabungAntrean(dasar, await AntreanAkun.semua());
  }

  /// Dipanggil dari beranda sekretaris: simpan daftar akun petugas di HP agar
  /// Kelola Akun dapat dibuka saat offline walaupun belum pernah dibuka.
  /// Perubahan akun yang belum terkirim ikut dikirim. Paling cepat tiap 10 menit.
  Future<void> simpanUntukOffline() async {
    if (!await CacheLokal.perluJalan('kelola_akun', const Duration(minutes: 10))) return;
    try {
      await AntreanAkun.kirim();
      final res = await ApiClient.dio.get(_kunciDaftar);
      await CacheLokal.simpan(_kunciDaftar, (res.data['users'] as List?) ?? []);
      await CacheLokal.tandaiJalan('kelola_akun');
    } on DioException {
      // offline / gagal: dicoba lagi saat beranda dibuka berikutnya
    }
  }

  List<StaffAkun> _dariJson(List list) => list
      .whereType<Map>()
      .map((e) => StaffAkun.fromJson(Map<String, dynamic>.from(e)))
      .toList();

  /// Terapkan perubahan di antrean ke daftar akun dari server.
  List<StaffAkun> _gabungAntrean(List<StaffAkun> dasar, List<Map<String, dynamic>> antrean) {
    final hasil = [...dasar];
    int cari(Map<String, dynamic> op) => op['lokal'] != null
        ? hasil.indexWhere((a) => a.idLokal == op['lokal'])
        : hasil.indexWhere((a) => a.id == op['id']);

    for (final op in antrean) {
      final data = Map<String, dynamic>.from(op['data'] as Map? ?? {});
      final status = (op['status'] ?? 'pending').toString();
      final pesan = (op['pesan'] ?? '').toString();
      final kunci = (op['kunci'] ?? '').toString();
      if (op['op'] == 'tambah') {
        hasil.add(StaffAkun(
          id: 0,
          idLokal: (op['lokal'] ?? kunci).toString(),
          nama: (data['nama'] ?? '').toString(),
          role: (data['role'] ?? '').toString(),
          posyandu: dasar.isNotEmpty ? dasar.first.posyandu : '',
          aktif: true,
          noHp: (data['no_hp'] ?? '').toString(),
          statusSinkron: status,
          pesanSinkron: pesan,
          kunciPerubahan: kunci,
        ));
        continue;
      }
      final i = cari(op);
      if (i < 0) continue;
      final a = hasil[i];
      final terapkan = status == 'pending'; // yang ditolak tidak mengubah tampilan data
      hasil[i] = switch (op['op']) {
        'ubah' => a.salin(
            nama: terapkan ? data['nama']?.toString() : null,
            role: terapkan ? data['role']?.toString() : null,
            noHp: terapkan ? data['no_hp']?.toString() : null,
            statusSinkron: status,
            pesanSinkron: pesan,
            kunciPerubahan: kunci),
        'aktif' => a.salin(
            aktif: terapkan ? data['is_active'] == true : null,
            statusSinkron: status,
            pesanSinkron: pesan,
            kunciPerubahan: kunci),
        'hapus' => a.salin(
            akanDihapus: terapkan, statusSinkron: status, pesanSinkron: pesan, kunciPerubahan: kunci),
        _ => a,
      };
    }
    return hasil;
  }

  /// Kirim antrean lalu laporkan nasib perubahan [kunci]:
  /// true = tersimpan di server, false = masih di HP, galat = ditolak server.
  Future<bool> _kirimDanCek(String kunci) async {
    await AntreanAkun.kirim();
    final op = (await AntreanAkun.semua()).where((o) => o['kunci'] == kunci).firstOrNull;
    if (op == null) return true;
    if (op['status'] == 'ditolak') {
      // Pengguna sedang di layar ini: tampilkan alasannya, perubahan tidak disimpan.
      await AntreanAkun.buang(kunci);
      throw Exception((op['pesan'] ?? 'Ditolak server').toString());
    }
    return false;
  }

  Future<bool> tambah({
    required String nama,
    required String noHp,
    required String pin,
    required String role,
  }) async {
    final kunci = await AntreanAkun.tambahOp('tambah',
        lokal: const Uuid().v4(),
        data: {'nama': nama, 'no_hp': noHp, 'pin': pin, 'role': role});
    return _kirimDanCek(kunci);
  }

  /// Ubah akun yang sudah ada di server (pakai [ubahAkun] untuk akun dari daftar).
  Future<bool> ubah(
    int id, {
    required String nama,
    required String noHp,
    required String role,
    String? pin,
  }) =>
      ubahAkun(StaffAkun(id: id, nama: nama, role: role, posyandu: '', aktif: true, noHp: noHp),
          nama: nama, noHp: noHp, role: role, pin: pin);

  Future<bool> ubahAkun(
    StaffAkun akun, {
    required String nama,
    required String noHp,
    required String role,
    String? pin,
  }) async {
    final antrean = await AntreanAkun.semua();
    final data = <String, dynamic>{
      'nama': nama,
      'no_hp': noHp,
      'role': role,
      if (pin != null && pin.isNotEmpty) 'pin': pin,
    };

    // Akun baru yang belum terkirim: cukup perbarui isian akun barunya.
    if (akun.belumTersinkron) {
      final i = antrean.indexWhere((o) => o['op'] == 'tambah' && o['lokal'] == akun.idLokal);
      if (i < 0) throw Exception('Akun ini sudah tidak ada di antrean');
      final lama = Map<String, dynamic>.from(antrean[i]['data'] as Map);
      antrean[i] = {
        ...antrean[i],
        'data': {...lama, ...data},
        'status': 'pending',
      }..remove('pesan');
      await AntreanAkun.simpanSemua(antrean);
      return _kirimDanCek(antrean[i]['kunci'].toString());
    }

    // Akun di server: gabung dengan perubahan sebelumnya yang belum terkirim.
    final i = antrean.indexWhere((o) => o['op'] == 'ubah' && o['id'] == akun.id && o['status'] == 'pending');
    if (i >= 0) {
      final lama = Map<String, dynamic>.from(antrean[i]['data'] as Map);
      antrean[i] = {...antrean[i], 'data': {...lama, ...data}};
      await AntreanAkun.simpanSemua(antrean);
      return _kirimDanCek(antrean[i]['kunci'].toString());
    }
    return _kirimDanCek(await AntreanAkun.tambahOp('ubah', id: akun.id, data: data));
  }

  /// Membuat PIN sementara untuk akun yang lupa PIN. Mengembalikan PIN sementara.
  /// Tetap online: PIN sementara dibuat oleh server.
  Future<String> resetPin(int id) async {
    try {
      final res = await ApiClient.dio.post('/sekretaris/users/$id/reset-pin');
      return (res.data['data']?['pin_sementara'] ?? '').toString();
    } on DioException catch (e) {
      throw Exception(_pesan(e));
    }
  }

  Future<bool> setAktif(int id, bool aktif) =>
      setAktifAkun(StaffAkun(id: id, nama: '', role: '', posyandu: '', aktif: !aktif), aktif);

  Future<bool> setAktifAkun(StaffAkun akun, bool aktif) async {
    if (akun.belumTersinkron) {
      throw Exception('Akun ini belum tersinkron. Status aktif dapat diubah setelah tersinkron.');
    }
    final antrean = await AntreanAkun.semua();
    // Perubahan aktif/nonaktif sebelumnya yang belum terkirim diganti yang terbaru.
    antrean.removeWhere((o) => o['op'] == 'aktif' && o['id'] == akun.id && o['status'] == 'pending');
    await AntreanAkun.simpanSemua(antrean);
    return _kirimDanCek(await AntreanAkun.tambahOp('aktif', id: akun.id, data: {'is_active': aktif}));
  }

  Future<bool> hapus(int id) =>
      hapusAkun(StaffAkun(id: id, nama: '', role: '', posyandu: '', aktif: true));

  Future<bool> hapusAkun(StaffAkun akun) async {
    final antrean = await AntreanAkun.semua();
    // Akun baru yang belum terkirim: cukup dibatalkan dari HP.
    if (akun.belumTersinkron) {
      antrean.removeWhere((o) => o['op'] == 'tambah' && o['lokal'] == akun.idLokal);
      await AntreanAkun.simpanSemua(antrean);
      return true;
    }
    // Perubahan lain untuk akun ini yang belum terkirim tidak perlu dikirim lagi.
    antrean.removeWhere((o) => o['id'] == akun.id && o['status'] == 'pending');
    await AntreanAkun.simpanSemua(antrean);
    return _kirimDanCek(await AntreanAkun.tambahOp('hapus', id: akun.id, data: {}));
  }

  /// Buang perubahan yang ditolak server (atau batalkan perubahan yang belum terkirim).
  Future<void> buangPerubahan(StaffAkun akun) async {
    if (akun.kunciPerubahan.isNotEmpty) await AntreanAkun.buang(akun.kunciPerubahan);
  }
}
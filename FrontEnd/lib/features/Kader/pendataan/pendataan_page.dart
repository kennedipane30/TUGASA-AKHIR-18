import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/config/api_client.dart';
import '../../../core/lokal/local_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../service/kbm_model.dart';
import '../../../service/imunisasi_service.dart' show usiaDariLahir;
import '../../../service/sinkron_service.dart';
import '../../OrangTua/pendaftaran/pendaftaran_page.dart';
import 'catat_pengukuran_page.dart';
import 'edit_pengukuran_page.dart';

const hijauHeaderPendataan = Color(0xFF065F46);
const _teksGelap = Color(0xFF1F2937);

/// Garis tepi field & kotak di dalam kartu: hitam lembut.
const _garis = Color(0xFFB8BEC6);

/// Warna aksen kartu: hijau lembut senada header.
const _aksen = Color(0xFF5E9C84);

/// Bayangan lembut di bawah kartu (pengganti garis tepi).
const _bayangan = AppColors.bayanganKartu;

BoxDecoration _dekorKartu({Color warna = Colors.white}) => BoxDecoration(
      color: warna,
      borderRadius: BorderRadius.circular(16),
      boxShadow: _bayangan,
    );

/// Kepala kartu: judul kapital tebal di kiri, keterangan di kanan, garis aksen di bawah.
Widget _kepala(String judul, {String? kanan}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                judul.toUpperCase(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16.5,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                  color: _teksGelap,
                ),
              ),
            ),
            if (kanan != null && kanan.isNotEmpty) ...[
              const SizedBox(width: 10),
              Text(
                kanan,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: _teksGelap,
                ),
              ),
            ],
          ],
        ),
      ),
      Container(height: 3, color: _aksen),
    ],
  );
}

/// Kartu putih berbayang; [judul] opsional.
Widget _kartu({
  String? judul,
  String? kanan,
  Color warna = Colors.white,
  required Widget child,
}) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 14),
    clipBehavior: Clip.antiAlias,
    decoration: _dekorKartu(warna: warna),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (judul != null) _kepala(judul, kanan: kanan),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: child,
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// MODEL
// ---------------------------------------------------------------------------

class AntreanKader {
  final String pendaftaranId;
  final String anakId;
  final String nama;
  final String jk;
  final DateTime? tanggalLahir;
  final int usiaBulan;
  final int? nomor;
  final String sumber;
  final bool sudahDiukur;
  final bool sudahDicatatBidan;
  final PenilaianTimbang? penilaian;

  /// Status pengukuran di HP (offline-first): null = tidak ada data HP yang
  /// tertunda; StatusLokal.pending = belum terkirim; StatusLokal.gagal = ditolak server.
  final String? statusLokal;
  final String? pesanLokal;

  AntreanKader({
    required this.pendaftaranId,
    required this.anakId,
    required this.nama,
    required this.jk,
    required this.tanggalLahir,
    required this.usiaBulan,
    required this.nomor,
    required this.sumber,
    required this.sudahDiukur,
    required this.sudahDicatatBidan,
    this.penilaian,
    this.statusLokal,
    this.pesanLokal,
  });

  AntreanKader _denganLokal({required bool diukur, String? status, String? pesan}) => AntreanKader(
        pendaftaranId: pendaftaranId,
        anakId: anakId,
        nama: nama,
        jk: jk,
        tanggalLahir: tanggalLahir,
        usiaBulan: usiaBulan,
        nomor: nomor,
        sumber: sumber,
        sudahDiukur: diukur,
        sudahDicatatBidan: sudahDicatatBidan,
        penilaian: penilaian,
        statusLokal: status,
        pesanLokal: pesan,
      );

  bool get belumTerkirim => statusLokal == StatusLokal.pending;
  bool get gagalTerkirim => statusLokal == StatusLokal.gagal;

  factory AntreanKader.fromApi(Map<String, dynamic> j) => AntreanKader(
        pendaftaranId: j['pendaftaran_id']?.toString() ?? '',
        anakId: j['anak_id']?.toString() ?? '',
        nama: j['nama']?.toString() ?? '',
        jk: j['jenis_kelamin']?.toString() ?? '',
        tanggalLahir: _tglLahir(j['tanggal_lahir']),
        usiaBulan: int.tryParse(j['usia_bulan']?.toString() ?? '') ?? 0,
        nomor: int.tryParse(j['nomor_antrean']?.toString() ?? ''),
        sumber: j['sumber']?.toString() ?? '',
        sudahDiukur: j['sudah_diukur'] == true,
        sudahDicatatBidan: j['sudah_dicatat_bidan'] == true,
        penilaian: PenilaianTimbang.dari(j['penilaian']),
      );

  String get kodeNomor =>
      nomor == null ? '-' : 'A-${nomor.toString().padLeft(3, '0')}';

  /// Usia detail, mis. "27 hari", "1 bulan 3 hari", "1 tahun 2 bulan".
  String get usia {
    final lahir = tanggalLahir;
    if (lahir != null) return usiaDariLahir(lahir, DateTime.now());
    final th = usiaBulan ~/ 12;
    final bl = usiaBulan % 12;
    if (th == 0) return '$usiaBulan bulan';
    return bl == 0 ? '$th tahun' : '$th tahun $bl bulan';
  }

  /// GET /kader/jadwal/:id/antrean (anak yang sudah check-in lewat scan orang tua),
  /// urutan dari server: siapa yang check-in lebih dulu.
  static Future<List<AntreanKader>> ambil(String jadwalId) async {
    final r = await ApiClient.dio.get(
      '/kader/jadwal/$jadwalId/antrean',
      options: Options(
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    dynamic d = r.data;
    if (d is Map && d.containsKey('data')) d = d['data'];
    if (d is! List) return [];

    final list = d
        .map(
          (e) => AntreanKader.fromApi(
            Map<String, dynamic>.from(e as Map),
          ),
        )
        .toList();

    return list;
  }

  /// Antrean dari database lokal HP (saat server tidak dapat dihubungi).
  static Future<List<AntreanKader>> ambilLokal(String jadwalId) async {
    final rows = await LocalDatabase.instance.antreanJadwal(jadwalId);
    final now = DateTime.now();
    return [
      for (final r in rows)
        AntreanKader(
          pendaftaranId: r.pendaftaran.id,
          anakId: r.anak.id,
          nama: r.anak.nama,
          jk: r.anak.jenisKelamin,
          tanggalLahir: _tglLahir(r.anak.tanggalLahir),
          usiaBulan: _usiaBulanPenuh(_tglLahir(r.anak.tanggalLahir), now),
          nomor: r.pendaftaran.nomorAntrean,
          sumber: r.pendaftaran.sumber,
          sudahDiukur: r.pengukuran != null,
          sudahDicatatBidan: r.pemeriksaan != null,
        ),
    ];
  }

  /// Tandai anak yang pengukurannya masih tertunda / gagal di HP: dianggap sudah
  /// diukur (data aman di HP) dan diberi keterangan status kirimnya.
  static Future<List<AntreanKader>> gabungLokal(List<AntreanKader> list) async {
    final db = LocalDatabase.instance;
    final out = <AntreanKader>[];
    for (final a in list) {
      final u = await db.pengukuranUntuk(a.pendaftaranId);
      if (u == null || u.statusData == StatusLokal.tersinkron) {
        out.add(a._denganLokal(diukur: a.sudahDiukur || u != null));
      } else {
        out.add(a._denganLokal(diukur: true, status: u.statusData, pesan: u.pesanSync));
      }
    }
    return out;
  }
}

int _usiaBulanPenuh(DateTime? lahir, DateTime pada) {
  if (lahir == null) return 0;
  var b = (pada.year - lahir.year) * 12 + pada.month - lahir.month;
  if (pada.day < lahir.day) b--;
  return b < 0 ? 0 : b;
}

/// Hasil memuat antrean pendataan: dari server, atau dari HP bila offline.
class DataAntreanKader {
  final JadwalTerdekatData? jadwal;
  final List<AntreanKader> antrean;
  final bool offline;

  const DataAntreanKader(this.jadwal, this.antrean, {this.offline = false});
}

/// Gangguan jaringan (bukan error dari server): pakai data di HP.
bool galatJaringan(Object e) =>
    e is DioException &&
    e.response == null &&
    (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.unknown);

/// Muat jadwal terdekat & antrean: server lebih dulu; bila tidak dapat dihubungi,
/// dari database lokal HP. Pengukuran yang belum terkirim selalu ikut ditandai.
Future<DataAntreanKader> muatAntreanKader() async {
  try {
    final j = await JadwalTerdekatData.ambil();
    final list = j == null ? <AntreanKader>[] : await AntreanKader.ambil(j.id);
    return DataAntreanKader(j, await AntreanKader.gabungLokal(list));
  } catch (e) {
    if (!galatJaringan(e)) rethrow;
    final r = await LocalDatabase.instance.jadwalAktifTerdekat();
    if (r == null) {
      throw StateError('Tidak ada jaringan dan data posyandu belum tersimpan di HP. '
          'Sambungkan internet sekali untuk mengambil data antrean.');
    }
    final tgl = DateTime.tryParse(r.tanggal) ?? DateTime.now();
    final j = JadwalTerdekatData(
      id: r.id,
      tanggal: tgl,
      jamMulai: r.jamMulai.length >= 5 ? r.jamMulai.substring(0, 5) : r.jamMulai,
      jamSelesai: (r.jamSelesai ?? '').length >= 5 ? r.jamSelesai!.substring(0, 5) : (r.jamSelesai ?? ''),
      lokasi: r.lokasi,
      pendaftaranBuka: null,
      checkinBuka: null,
      anak: const [],
    );
    final list = await AntreanKader.ambilLokal(r.id);
    return DataAntreanKader(j, await AntreanKader.gabungLokal(list), offline: true);
  }
}

/// Simpan pengukuran di HP lebih dulu (status pending); worker sinkron mengirimnya.
Future<void> simpanPengukuranLokal(
  AntreanKader a, {
  required double bb,
  required double tb,
  double? lk,
  double? lila,
  required String keluhan,
  required bool sakit,
  required bool asi,
  required String catatan,
}) =>
    LocalDatabase.instance.simpanPengukuran(
      pendaftaranId: a.pendaftaranId,
      anakId: a.anakId,
      bbKg: bb,
      tbCm: tb,
      lingkarKepalaCm: lk,
      lilaCm: lila,
      keluhan: keluhan,
      sedangSakit: sakit,
      asiEksklusif: asi,
      catatan: catatan,
    );

String pesanErrorPendataan(Object e) {
  if (e is StateError) return e.message;
  if (e is DioException) {
    final d = e.response?.data;
    if (d is Map && d['error'] != null) return d['error'].toString();

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Server tidak merespons. Periksa koneksi dan alamat server.';
      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke server.';
      default:
        return 'Terjadi kesalahan (kode ${e.response?.statusCode ?? '-'}).';
    }
  }

  return 'Terjadi kesalahan: $e';
}

/// Waktu mulai sesi posyandu dari tanggal jadwal dan teks jam ("08:00" / "08:00 - 12:00").
DateTime? _waktuMulaiSesi(DateTime? tanggal, String jam) {
  if (tanggal == null) return null;
  final m = RegExp(r'(\d{1,2})[:.](\d{2})').firstMatch(jam);
  if (m == null) return null;
  return DateTime(tanggal.year, tanggal.month, tanggal.day,
      int.parse(m.group(1)!), int.parse(m.group(2)!));
}

String _jamMenit(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Pesan di bagian atas halaman bila sesi posyandu belum dimulai.
Widget _bannerBelumMulai(DateTime mulai) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: _dekorKartu(warna: AppColors.kuningMuda),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.schedule, color: AppColors.kuning),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sesi posyandu belum dimulai',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
              ),
              const SizedBox(height: 4),
              Text(
                'Pendataan dapat dilakukan mulai ${formatTanggal(mulai)} '
                'pukul ${_jamMenit(mulai)} WIB.',
                style: const TextStyle(fontSize: 16, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

DateTime? _tglLahir(dynamic v) {
  final s = v?.toString() ?? '';
  if (s.length < 10) return null;
  return DateTime.tryParse(s.substring(0, 10));
}

/// Judul header (gaya teks sama dengan halaman lain).
Widget judulHeaderPendataan(String teks) {
  return Text(
    teks,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    textAlign: TextAlign.center,
    style: const TextStyle(
      fontSize: 21,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
      color: Colors.white,
    ),
  );
}

// ---------------------------------------------------------------------------
// HALAMAN ANTREAN PENDATAAN (KADER)
// ---------------------------------------------------------------------------

class KaderPendataanPage extends StatefulWidget {
  const KaderPendataanPage({super.key});

  @override
  State<KaderPendataanPage> createState() => _KaderPendataanPageState();
}

class _KaderPendataanPageState extends State<KaderPendataanPage> {
  JadwalTerdekatData? _jadwal;
  List<AntreanKader> _antrean = [];

  /// Filter daftar: false = Belum Dicatat, true = Sudah Dicatat.
  bool _lihatSudah = false;
  bool _offline = false;
  bool _memuat = true;
  String? _gagal;
  Timer? _jam;

  @override
  void initState() {
    super.initState();
    _muat();
    // Cek ulang setiap 30 detik agar pendataan terbuka otomatis saat sesi dimulai.
    _jam = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _jam?.cancel();
    super.dispose();
  }

  /// Waktu mulai sesi bila sesi BELUM dimulai; null bila pendataan sudah boleh.
  DateTime? get _mulaiNanti {
    final j = _jadwal;
    if (j == null) return null;
    final mulai = _waktuMulaiSesi(j.tanggal, j.jam);
    if (mulai == null || !DateTime.now().isBefore(mulai)) return null;
    return mulai;
  }

  Future<void> _muat() async {
    try {
      final data = await muatAntreanKader();

      if (!mounted) return;

      setState(() {
        _jadwal = data.jadwal;
        _antrean = data.antrean;
        _offline = data.offline;
        _gagal = null;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _gagal = pesanErrorPendataan(e);
        _memuat = false;
      });
    }
  }

  void _snack(String msg) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  /// Anak berikutnya yang harus diukur: yang check-in paling awal dan belum diukur.
  AntreanKader? get _giliran {
    for (final a in _antrean) {
      if (!a.sudahDiukur) return a;
    }
    return null;
  }

  Future<void> _ukur(AntreanKader a) async {
    final mulai = _mulaiNanti;
    if (mulai != null) {
      _snack('Sesi belum dimulai. Pendataan dapat dilakukan mulai pukul ${_jamMenit(mulai)} WIB');
      return;
    }
    // Pengukuran berurutan sesuai siapa yang check-in lebih dulu.
    final g = _giliran;
    if (!a.sudahDiukur && g != null && g.pendaftaranId != a.pendaftaranId) {
      _snack('Catat sesuai urutan check-in. Selesaikan ${g.nama} terlebih dahulu.');
      return;
    }
    // Bidan boleh mencatat lebih dulu; kader tetap dapat mengukur / mengubah.
    // Setelah jadwal selesai, perubahan ditolak server (pesan tampil dari server).

    // Data HP ditolak server: kader memilih pakai data server atau mengubah lagi.
    if (a.gagalTerkirim) {
      final ubah = await _tanyaDataGagal(a);
      if (ubah != true || !mounted) return;
    }

    // Belum diukur: halaman Catat. Sudah diukur: halaman Edit.
    final kembali = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => a.sudahDiukur
            ? EditPengukuranPage(anak: a)
            : CatatPengukuranPage(anak: a),
      ),
    );

    if (kembali != null) {
      // Data sudah aman di HP; kirim sekarang bila online (tanpa menahan kader).
      await SinkronService.instance.sinkronSekarang();
      await _muat();
      if (!mounted) return;
      final lokal = await LocalDatabase.instance.pengukuranUntuk(a.pendaftaranId);
      if (!mounted) return;
      if (lokal != null && lokal.statusData == StatusLokal.pending) {
        _snack('Data tersimpan di HP dan akan dikirim otomatis saat online.');
        return;
      }
      if (lokal != null && lokal.statusData == StatusLokal.gagal) {
        _snack('Data tersimpan di HP tetapi ditolak server: ${lokal.pesanSync ?? '-'}');
        return;
      }
      final hasil = (lokal != null && lokal.peringatanValidasi.isNotEmpty)
          ? lokal.peringatanValidasi
          : kembali;
      AntreanKader? baru;
      for (final x in _antrean) {
        if (x.pendaftaranId == a.pendaftaranId) baru = x;
      }
      final p = baru?.penilaian;
      if (p == null) {
        _snack(
          hasil.isEmpty
              ? 'Data pengukuran tersimpan dan diteruskan ke bidan'
              : 'Data tersimpan dan diteruskan ke bidan. Perhatian: $hasil',
        );
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Hasil Penimbangan · ${a.nama}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KotakPenilaian(p: p),
                if (hasil.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text('Perhatian: $hasil', style: const TextStyle(fontSize: 16.5, color: AppColors.kuning)),
                ],
                const SizedBox(height: 10),
                const Text('Data tersimpan dan diteruskan ke bidan.',
                    style: TextStyle(fontSize: 16.5, color: AppColors.teksRedup)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
          ],
        ),
      );
    }
  }

  /// Data pengukuran HP ditolak server (konflik / jadwal selesai / tidak valid).
  /// true = kader memilih mengubah lagi; false/null = selesai (pakai data server / batal).
  Future<bool?> _tanyaDataGagal(AntreanKader a) async {
    final db = LocalDatabase.instance;
    final lokal = await db.pengukuranUntuk(a.pendaftaranId);
    if (!mounted || lokal == null) return true;
    final dikunci = lokal.statusServer == 'dikunci';
    final pilih = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Data ${a.nama} gagal terkirim'),
        content: Text(
          '${lokal.pesanSync ?? 'Data ditolak server.'}\n\n'
          'Data di HP: BB ${_angka(lokal.bbKg)} kg, TB ${_angka(lokal.tbCm)} cm.'
          '${dikunci ? '' : '\n\nPilih "Ubah lagi" untuk memperbaiki lalu mengirim ulang.'}',
          style: const TextStyle(fontSize: 16.5, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'server'),
            child: const Text('Pakai data server'),
          ),
          if (!dikunci)
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'ubah'),
              child: const Text('Ubah lagi'),
            ),
        ],
      ),
    );
    if (pilih == 'server') {
      await db.pakaiDataServerPengukuran(lokal.id);
      await _muat();
      _snack('Data HP diganti dengan data server.');
      return false;
    }
    return pilih == 'ubah';
  }

  static String _angka(double v) =>
      (v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString()).replaceAll('.', ',');

  /// Penanda mode offline di atas daftar.
  Widget _bannerOffline() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: _dekorKartu(warna: AppColors.kuningMuda),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cloud_off, color: AppColors.kuning),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Mode offline: antrean diambil dari data di HP. Pengukuran tetap '
              'tersimpan dan dikirim otomatis saat HP kembali online.',
              style: TextStyle(fontSize: 16, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // HEADER (sama seperti halaman Imunisasi Anak: polos, judul di tengah)
  // -------------------------------------------------------------------------
  Widget _header() {
    return Container(
      width: double.infinity,
      color: hijauHeaderPendataan,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Judul di tengah
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 56),
                child: judulHeaderPendataan('Pendataan'),
              ),
              // Tombol kembali di kiri
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: InkWell(
                    onTap: () => Navigator.maybePop(context),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final j = _jadwal;
    final mulaiNanti = _mulaiNanti;

    return Scaffold(
      backgroundColor: AppColors.latar,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Column(
          children: [
            _header(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _muat,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (!_memuat && _gagal == null && _offline) _bannerOffline(),
                    // Pesan "sesi belum dimulai" hanya muncul bila sudah ada anak yang check-in.
                    if (!_memuat && _gagal == null && mulaiNanti != null && _antrean.isNotEmpty)
                      _bannerBelumMulai(mulaiNanti),
                    if (_memuat)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_gagal != null)
                      _kartu(
                        warna: AppColors.kuningMuda,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.cloud_off,
                              color: AppColors.kuning,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _gagal!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16.5,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() => _memuat = true);
                                _muat();
                              },
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      )
                    else if (j == null)
                      _kartu(
                        judul: 'Jadwal Posyandu',
                        child: const Text(
                          'Belum ada jadwal posyandu aktif. Antrean pendataan muncul setelah admin menerbitkan jadwal.',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.teksRedup,
                          ),
                        ),
                      )
                    else ...[
                      // Kartu Sesi Posyandu disembunyikan.
                      if (_antrean.isEmpty)
                        _kartu(
                          child: const Text(
                            'Belum ada anak. Data anak masuk ke sini setelah orang tua melakukan check-in dengan scan QR.',
                            style: TextStyle(fontSize: 16, color: AppColors.teksRedup),
                          ),
                        )
                      else ...[
                        _filterCatat(
                          sudah: _lihatSudah,
                          jumlahBelum: _antrean.where((a) => !a.sudahDiukur).length,
                          jumlahSudah: _antrean.where((a) => a.sudahDiukur).length,
                          onPilih: (v) => setState(() => _lihatSudah = v),
                        ),
                        if (!_antrean.any((a) => a.sudahDiukur == _lihatSudah))
                          _kartu(
                            child: Text(
                              _lihatSudah ? 'Belum ada anak yang dicatat.' : 'Semua anak sudah dicatat.',
                              style: const TextStyle(fontSize: 16, color: AppColors.teksRedup),
                            ),
                          ),
                        for (final a in _antrean.where((a) => a.sudahDiukur == _lihatSudah)) _baris(a),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Kartu antrean: hanya nomor antrean dan status (nama anak tidak
  /// ditampilkan di daftar; tetap tampil di halaman Catat / Edit).
  Widget _baris(AntreanKader a) {
    final belumMulai = _mulaiNanti != null;
    final selesai = a.sudahDiukur;
    final giliran = !selesai && !belumMulai && _giliran?.pendaftaranId == a.pendaftaranId;
    final statusDasar = a.sudahDicatatBidan
        ? (selesai ? 'Sudah dicatat bidan' : 'Dicatat bidan · belum diukur')
        : selesai
            ? 'Sudah diukur'
            : giliran
                ? 'Catat sekarang'
                : 'Menunggu giliran';
    final status = a.gagalTerkirim
        ? 'Gagal terkirim · ketuk untuk memilih'
        : a.belumTerkirim
            ? '$statusDasar · belum terkirim'
            : statusDasar;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: _dekorKartu(),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _ukur(a),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: giliran
                        ? hijauHeaderPendataan
                        : (selesai ? _aksen : Colors.transparent),
                    width: 4,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.nama,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                            color: _teksGelap,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          status,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            color: a.gagalTerkirim
                                ? AppColors.merah
                                : a.belumTerkirim
                                    ? AppColors.kuning
                                    : (selesai || giliran)
                                        ? hijauHeaderPendataan
                                        : AppColors.teksRedup,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    selesai ? 'Ubah' : 'Catat',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: _aksen,
                      decoration: TextDecoration.underline,
                      decorationColor: _aksen,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Filter daftar: "Belum Dicatat (n)" | "Sudah Dicatat (n)".
Widget _filterCatat({
  required bool sudah,
  required int jumlahBelum,
  required int jumlahSudah,
  required ValueChanged<bool> onPilih,
}) {
  Widget chip(String label, bool nilai) {
    final aktif = sudah == nilai;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: aktif,
        showCheckmark: false,
        selectedColor: const Color(0xFF065F46),
        backgroundColor: Colors.white,
        side: BorderSide(color: aktif ? const Color(0xFF065F46) : _garis, width: 1.2),
        labelStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: aktif ? Colors.white : _teksGelap,
        ),
        onSelected: (_) => onPilih(nilai),
      ),
    );
  }

  return Padding(
    padding: const EdgeInsets.only(top: 2, bottom: 12),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip('Belum Dicatat ($jumlahBelum)', false),
          chip('Sudah Dicatat ($jumlahSudah)', true),
        ],
      ),
    ),
  );
}
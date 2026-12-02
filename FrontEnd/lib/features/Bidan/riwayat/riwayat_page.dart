import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/config/api_client.dart';
import '../../../core/lokal/cache_lokal.dart';
import '../../../service/imunisasi_service.dart' show ImunisasiService;
import '../imunisasi/imunisasi_lihat_body.dart' show tampilkanBuktiImunisasi;
import '../../../core/theme/app_colors.dart';
import '../../../service/kpsp_service.dart';
import '../../../core/widgets/status_gizi_widget.dart';

part 'riwayat_detail_page.dart';

const _prefix = '/bidan/riwayat';
const _hijauHeader = Color(0xFF065F46);
const _teksGelap = Color(0xFF1F2937);

/// Garis tepi kotak di dalam kartu: hitam lembut (tidak mencolok).
const _garis = Color(0xFFB8BEC6);

// ---------------------------------------------------------------------------
// FUNGSI BANTU
// ---------------------------------------------------------------------------

String _teks(dynamic v) => v?.toString().trim() ?? '';

/// Label kondisi anak sebelum imunisasi.
String _kondisiTeks(dynamic v) {
  switch (_teks(v)) {
    case 'sehat':
      return 'Sehat';
    case 'demam_ringan':
      return 'Demam ringan';
    case 'sakit':
      return 'Sakit';
  }
  return _teks(v);
}

String _num(dynamic v) {
  final d = double.tryParse(v?.toString() ?? '');
  if (d == null) return '-';
  return d == d.roundToDouble() ? d.toStringAsFixed(0) : d.toString();
}

DateTime? _tgl(dynamic v) {
  final s = v?.toString() ?? '';
  if (s.length < 10) return null;
  return DateTime.tryParse(s.substring(0, 10));
}

const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String _fmtTgl(DateTime? t) =>
    t == null ? '-' : '${t.day} ${_bulan[t.month - 1]} ${t.year}';

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

/// Contoh: "Sabtu".
String _fmtHari(DateTime? t) => t == null ? '-' : _hari[t.weekday - 1];

/// Contoh: "08:00 - 11:30 WIB".
String _fmtWaktu(Map<String, dynamic> j) {
  final m = _jam(j['jam_mulai']);
  final s = _jam(j['jam_selesai']);
  if (m.isEmpty) return '';
  return s.isEmpty ? '$m WIB' : '$m - $s WIB';
}

DateTime _tambahBulan(DateTime d, int n) {
  final total = d.month - 1 + n;
  final y = d.year + total ~/ 12;
  final m = total % 12 + 1;
  final akhir = DateTime.utc(y, m + 1, 0).day;
  return DateTime.utc(y, m, d.day > akhir ? akhir : d.day);
}

/// Usia detail dari [lahir] sampai [pada] (default hari ini).
/// Contoh: "27 hari", "1 bulan 3 hari", "1 tahun 2 bulan", "2 tahun".
String _usiaDetail(DateTime lahir, [DateTime? pada]) {
  final p = pada ?? DateTime.now();
  final a = DateTime.utc(lahir.year, lahir.month, lahir.day);
  final b = DateTime.utc(p.year, p.month, p.day);
  if (b.isBefore(a)) return '0 hari';

  var bulan = (b.year - a.year) * 12 + b.month - a.month;
  if (_tambahBulan(a, bulan).isAfter(b)) bulan--;
  final hari = b.difference(_tambahBulan(a, bulan)).inDays;
  final tahun = bulan ~/ 12;
  final sisaBulan = bulan % 12;

  if (bulan == 0) return '$hari hari';
  if (tahun == 0) return hari == 0 ? '$bulan bulan' : '$bulan bulan $hari hari';
  return sisaBulan == 0 ? '$tahun tahun' : '$tahun tahun $sisaBulan bulan';
}

/// Usia dari tanggal lahir bila ada; bila tidak, dari jumlah bulan.
String _usia(int bln, {dynamic lahir, DateTime? pada}) {
  final l = _tgl(lahir);
  if (l != null) return _usiaDetail(l, pada);
  final th = bln ~/ 12;
  final sisa = bln % 12;
  if (th == 0) return '$bln bulan';
  return sisa == 0 ? '$th tahun' : '$th tahun $sisa bulan';
}

String _jam(dynamic v) {
  final s = _teks(v);
  return s.length >= 5 ? s.substring(0, 5) : s;
}

String _pesanError(Object e) {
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

/// GET dari server; salinannya disimpan di HP sehingga riwayat yang pernah
/// dibuka (atau disimpan otomatis) tetap dapat dilihat saat offline.
Future<dynamic> _get(String path) => CacheLokal.ambil(path, () => _getServer(path));

Future<dynamic> _getServer(String path) async {
  final r = await ApiClient.dio.get(
    path,
    options: Options(
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  dynamic d = r.data;
  if (d is Map && d.containsKey('data')) d = d['data'];
  return d;
}

/// Dipanggil dari beranda: simpan riwayat di HP untuk offline tanpa perlu
/// membuka halaman riwayat lebih dulu.
Future<void> simpanRiwayatBidanUntukOffline() async {
  try {
    final d = await _get('$_prefix/jadwal');
    await _simpanRiwayatUntukOffline(_daftarPeta(d));
  } catch (_) {
    // offline / gagal: dicoba lagi saat beranda atau riwayat dibuka berikutnya
  }
}

bool _sedangMenyimpan = false;

/// Simpan riwayat 3 jadwal posyandu terakhir yang SUDAH berlangsung (daftar anak,
/// hasil setiap anak, dan foto bukti) di HP agar dapat dibuka saat offline.
/// Jadwal yang belum berlangsung dilewati karena belum berisi data.
/// Diulang paling cepat tiap 10 menit, supaya data baru ikut tersimpan.
Future<void> _simpanRiwayatUntukOffline(List<Map<String, dynamic>> jadwal) async {
  const tugas = 'riwayat$_prefix';
  if (_sedangMenyimpan) return;
  if (!await CacheLokal.perluJalan(tugas, const Duration(minutes: 10))) return;
  _sedangMenyimpan = true;
  try {
    try {
      await CacheLokal.simpan('/imunisasi', await _getServer('/imunisasi'));
    } on DioException catch (e) {
      if (e.response == null) return; // offline
    }

    final kini = DateTime.now();
    final besok = DateTime(kini.year, kini.month, kini.day).add(const Duration(days: 1));
    final sudah = jadwal.where((j) {
      final t = _tgl(j['tanggal']);
      return t != null && t.isBefore(besok);
    }).toList()
      ..sort((a, b) => _tgl(b['tanggal'])!.compareTo(_tgl(a['tanggal'])!));

    for (final j in sudah.take(3)) {
      if (!await _simpanJadwalUntukOffline(_teks(j['id']))) return; // offline
    }
    await CacheLokal.tandaiJalan(tugas);
  } catch (_) {
    // gagal: dicoba lagi lain kali
  } finally {
    _sedangMenyimpan = false;
  }
}

/// Simpan daftar anak satu jadwal beserta hasil & foto bukti setiap anak.
/// [anak] diisi bila daftarnya sudah diambil (tidak perlu diambil ulang).
/// Mengembalikan false bila koneksi ke server terputus.
Future<bool> _simpanJadwalUntukOffline(String jadwalId,
    {List<Map<String, dynamic>>? anak}) async {
  if (jadwalId.isEmpty) return true;
  try {
    var daftar = anak;
    if (daftar == null) {
      final pathAnak = '$_prefix/jadwal/$jadwalId/anak';
      final d = await _getServer(pathAnak);
      await CacheLokal.simpan(pathAnak, d);
      daftar = _daftarPeta(d);
    }
    for (final a in daftar) {
      final pid = _teks(a['pendaftaran_id']);
      if (pid.isEmpty) continue;
      try {
        final pathHasil = '$_prefix/pendaftaran/$pid';
        final hasil = await _getServer(pathHasil);
        await CacheLokal.simpan(pathHasil, hasil);
        // Foto bukti ikut disimpan agar dapat dilihat saat offline.
        for (final foto in CacheLokal.cariFoto(hasil)) {
          if (await CacheLokal.adaFoto(foto)) continue;
          try {
            await ImunisasiService().ambilBukti(foto);
          } catch (_) {}
        }
      } on DioException catch (e) {
        if (e.response == null) return false; // offline
        // anak ini gagal (mis. belum ada hasil): lanjut ke anak berikutnya
      }
    }
    return true;
  } on DioException catch (e) {
    return e.response != null;
  }
}

List<Map<String, dynamic>> _daftarPeta(dynamic d) {
  final list = <Map<String, dynamic>>[];

  if (d is List) {
    for (final e in d) {
      if (e is Map) {
        list.add(Map<String, dynamic>.from(e));
      }
    }
  }

  return list;
}

Widget _gagalKartu(String pesan, VoidCallback ulang) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.kuningMuda,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _bayangan,
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, color: AppColors.kuning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              pesan,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16.5,
              ),
            ),
          ),
          TextButton(
            onPressed: ulang,
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );

/// Judul header (gaya teks sama dengan halaman lain).
Widget _judulTebal(String teks) {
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
// HEADER (sama seperti halaman Imunisasi Anak: polos, judul di tengah)
// Dipakai oleh ketiga halaman riwayat. Tombol kembali hanya muncul
// bila ada halaman sebelumnya (sama seperti AppBar lama).
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  final String judul;

  const _Header(this.judul);

  @override
  Widget build(BuildContext context) {
    final bisaKembali = Navigator.canPop(context);

    return Container(
      width: double.infinity,
      color: _hijauHeader,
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
                child: _judulTebal(judul),
              ),
              // Tombol kembali di kiri
              if (bisaKembali)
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
}

/// Kerangka halaman: header polos di atas, isi di bawahnya.
Widget _halaman({required String judul, required Widget isi}) {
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
          _Header(judul),
          Expanded(child: isi),
        ],
      ),
    ),
  );
}

Widget _memuatBox() => const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Center(child: CircularProgressIndicator()),
    );

// ---------------------------------------------------------------------------
// KOMPONEN KARTU (SERAGAM DENGAN HALAMAN LAIN)
// ---------------------------------------------------------------------------

/// Bayangan lembut di bawah kartu (pengganti garis tepi).
const _bayangan = AppColors.bayanganKartu;

/// Warna aksen kartu: hijau lembut senada header.
const _aksen = Color(0xFF5E9C84);

BoxDecoration _dekorKartu() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: _bayangan,
    );

/// Kepala kartu: judul tebal kapital (dan sub judul) di kiri, keterangan di kanan,
/// lalu garis aksen di bawahnya.
Widget _kepala(String judul, {String? sub, String? kanan}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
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
                  if (sub != null && sub.isNotEmpty)
                    Text(sub,
                        style: const TextStyle(
                            fontSize: 15.5, fontWeight: FontWeight.w600, color: _teksGelap)),
                ],
              ),
            ),
            if (kanan != null && kanan.isNotEmpty) ...[
              const SizedBox(width: 10),
              Text(kanan,
                  style: const TextStyle(
                      fontSize: 15.5, fontWeight: FontWeight.w600, color: _teksGelap)),
            ],
          ],
        ),
      ),
      Container(height: 3, color: _aksen),
    ],
  );
}

/// Kartu berjudul (kepala + isi).
Widget _kartu({required String title, String? sub, String? kanan, required Widget child}) =>
    Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: _dekorKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _kepala(title, sub: sub, kanan: kanan),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: child,
          ),
        ],
      ),
    );

/// Satu bagian isi kartu: ikon kecil + label tebal, nilai langsung di sampingnya.
Widget _bagian(IconData ikon, String label, String nilai) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(ikon, size: 18, color: _aksen),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label : ',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: _teksGelap),
                ),
                TextSpan(
                  text: nilai.isEmpty ? '-' : nilai,
                  style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF374151)),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 15.5, height: 1.35),
          ),
        ),
      ],
    ),
  );
}

/// Baris "Label : nilai" (satu warna hitam).
Widget _barisInfo(String label, String nilai, {double lebar = 130}) {
  const gaya = TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, height: 1.35, color: _teksGelap);
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: lebar, child: Text(label, style: gaya)),
        const Text(': ', style: gaya),
        Expanded(child: Text(nilai.isEmpty ? '-' : nilai, style: gaya)),
      ],
    ),
  );
}

/// Tautan "Lihat detail" (hijau lembut bergaris bawah).
const _tautanDetail = Text(
  'Lihat detail',
  style: TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
    color: _aksen,
    decoration: TextDecoration.underline,
    decorationColor: _aksen,
  ),
);

/// Teks abu untuk keadaan kosong.
Widget _teksKosong(String teks) =>
    Text(teks, style: const TextStyle(fontSize: 16, color: AppColors.teksRedup));

// ---------------------------------------------------------------------------
// HALAMAN 1: DAFTAR TANGGAL POSYANDU
// ---------------------------------------------------------------------------

class BidanRiwayatPage extends StatefulWidget {
  const BidanRiwayatPage({super.key});

  @override
  State<BidanRiwayatPage> createState() => _BidanRiwayatPageState();
}

class _BidanRiwayatPageState extends State<BidanRiwayatPage> {
  List<Map<String, dynamic>> _data = [];
  bool _memuat = true;
  String? _gagal;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final d = await _get('$_prefix/jadwal');
      final list = _daftarPeta(d);

      list.sort((a, b) {
        final ta = _tgl(a['tanggal']) ?? DateTime(1970);
        final tb = _tgl(b['tanggal']) ?? DateTime(1970);
        return tb.compareTo(ta);
      });
      unawaited(_simpanRiwayatUntukOffline(list));

      if (!mounted) return;
      setState(() {
        _data = list;
        _gagal = null;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _gagal = _pesanError(e);
        _memuat = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _halaman(
      judul: 'Riwayat Pemeriksaan',
      isi: RefreshIndicator(
        onRefresh: _muat,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (_memuat)
              _memuatBox()
            else if (_gagal != null)
              _gagalKartu(_gagal!, () {
                setState(() => _memuat = true);
                _muat();
              })
            else if (_data.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
                decoration: _dekorKartu(),
                child: const Text('Belum ada jadwal posyandu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: AppColors.teksRedup)),
              )
            else
              for (final j in _data) _baris(j),
          ],
        ),
      ),
    );
  }

  Widget _baris(Map<String, dynamic> j) {
    final t = _tgl(j['tanggal']);
    final checkin = int.tryParse(_teks(j['jumlah_checkin'])) ?? 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DecoratedBox(
        decoration: _dekorKartu(),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => _DaftarAnakPage(jadwal: j)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _kepala(_fmtHari(t), sub: _fmtTgl(t), kanan: _fmtWaktu(j)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _bagian(Icons.location_on_outlined, 'Lokasi', _teks(j['lokasi'])),
                            _bagian(Icons.how_to_reg_outlined, 'Anak check-in', '$checkin anak'),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 10, bottom: 8),
                        child: _tautanDetail,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
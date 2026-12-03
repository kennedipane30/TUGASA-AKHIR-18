import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/config/api_client.dart';
import '../../../core/lokal/cache_lokal.dart';
import '../../../service/koneksi_service.dart';
import '../../../core/theme/app_colors.dart';
import 'edit_jadwal_page.dart';
import 'riwayat_jadwal_page.dart';
import 'tambah_jadwal_page.dart';

// ---------------------------------------------------------------------------
// MODEL
// ---------------------------------------------------------------------------
class JadwalItem {
  final String id;
  final String posyandu;
  final DateTime tanggal;
  final String jamMulai;
  final String jamSelesai;
  final String lokasi;
  final String status;
  final String alasanBatal;

  /// Hak kelola dari server (aturan kunci jadwal ada di backend).
  final int jumlahTerdaftar;
  final int jumlahCheckin;
  final bool bolehUbah;
  final bool bolehBatal;
  final bool bolehHapus;
  final String alasanKunci;

  JadwalItem({
    required this.id,
    required this.posyandu,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.lokasi,
    required this.status,
    required this.alasanBatal,
    this.jumlahTerdaftar = 0,
    this.jumlahCheckin = 0,
    this.bolehUbah = true,
    this.bolehBatal = true,
    this.bolehHapus = false,
    this.alasanKunci = '',
  });

  factory JadwalItem.fromApi(Map<String, dynamic> j) {
    final t = j['tanggal']?.toString() ?? '';
    final tgl = t.length >= 10 ? DateTime.tryParse(t.substring(0, 10)) : null;
    String jam(dynamic v) {
      final s = v?.toString() ?? '';
      return s.length >= 5 ? s.substring(0, 5) : s;
    }

    return JadwalItem(
      id: j['id']?.toString() ?? '',
      posyandu: j['posyandu']?.toString() ?? '',
      tanggal: tgl ?? DateTime.now(),
      jamMulai: jam(j['jam_mulai']),
      jamSelesai: jam(j['jam_selesai']),
      lokasi: j['lokasi']?.toString() ?? '',
      status: j['status']?.toString() ?? 'terjadwal',
      alasanBatal: j['alasan_batal']?.toString() ?? '',
      jumlahTerdaftar: int.tryParse(j['jumlah_terdaftar']?.toString() ?? '') ?? 0,
      jumlahCheckin: int.tryParse(j['jumlah_checkin']?.toString() ?? '') ?? 0,
      bolehUbah: j['boleh_ubah'] != false,
      bolehBatal: j['boleh_batal'] != false,
      bolehHapus: j['boleh_hapus'] == true,
      alasanKunci: j['alasan_kunci']?.toString() ?? '',
    );
  }

  /// Tidak ada aksi yang boleh dilakukan (sesi berjalan / sudah ada check-in).
  bool get terkunci => !bolehUbah && !bolehBatal && !bolehHapus;

  bool get aktif => status == 'terjadwal';

  /// Selesai bila jam selesai (atau jam mulai + 4 jam) sudah lewat.
  bool get selesai {
    if (status != 'terjadwal') return status == 'selesai';
    final jam = jamSelesai.isNotEmpty ? jamSelesai : jamMulai;
    final p = jam.split(':');
    final h = int.tryParse(p.isNotEmpty ? p[0] : '') ?? 0;
    final m = int.tryParse(p.length > 1 ? p[1] : '') ?? 0;
    var akhir = DateTime(tanggal.year, tanggal.month, tanggal.day, h, m);
    if (jamSelesai.isEmpty) akhir = akhir.add(const Duration(hours: 4));
    return !DateTime.now().isBefore(akhir);
  }
}

// ---------------------------------------------------------------------------
// HELPER
// ---------------------------------------------------------------------------
final Options opsiJadwal = Options(receiveTimeout: const Duration(seconds: 15));

const hijauTombolJadwal = Color(0xFF065F46); // tombol, sama dengan warna header
const warnaHeaderJadwal = Color(0xFF065F46); // warna header (sama dengan halaman imunisasi)
const teksGelapJadwal = Color(0xFF1F2937);

/// Garis tepi kartu & kolom isian: hitam lembut (tidak mencolok).
const garisKartuJadwal = Color(0xFFB8BEC6);

/// Bayangan lembut di bawah kartu (pengganti garis tepi).
const bayanganKartuJadwal = AppColors.bayanganKartu;

/// Warna aksen kartu (garis pemisah, ikon kecil, tautan): hijau lembut senada header.
const aksenKartuJadwal = Color(0xFF5E9C84);

/// Dekorasi kartu putih dengan bayangan lembut.
BoxDecoration dekorKartuJadwal() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: bayanganKartuJadwal,
    );

/// Kepala kartu: judul tebal kapital di kiri, keterangan di kanan,
/// lalu garis pemisah berwarna di bawahnya.
Widget kepalaKartuJadwal(String judul, {String? kanan}) {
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
                  color: teksGelapJadwal,
                ),
              ),
            ),
            if (kanan != null) ...[
              const SizedBox(width: 10),
              Text(kanan,
                  style: const TextStyle(
                      fontSize: 15.5, fontWeight: FontWeight.w600, color: teksGelapJadwal)),
            ],
          ],
        ),
      ),
      Container(height: 3, color: aksenKartuJadwal),
    ],
  );
}

/// Satu bagian isi kartu: ikon kecil + label tebal, nilai di bawahnya.
Widget bagianKartuJadwal(IconData ikon, String label, String nilai) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(ikon, size: 18, color: aksenKartuJadwal),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700, color: teksGelapJadwal)),
          ],
        ),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.only(left: 24),
          child: Text(nilai,
              style: const TextStyle(fontSize: 15.5, height: 1.35, color: Color(0xFF374151))),
        ),
      ],
    ),
  );
}

/// Tautan "Lihat detail" (biru bergaris bawah).
const tautanDetailJadwal = Text(
  'Lihat detail',
  style: TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
    color: aksenKartuJadwal,
    decoration: TextDecoration.underline,
    decorationColor: aksenKartuJadwal,
  ),
);

String pesanErrorJadwal(Object e) {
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

List<dynamic> _ambilList(dynamic d) {
  if (d is List) return d;
  if (d is Map) {
    for (final k in ['data', 'jadwal', 'items']) {
      if (d[k] is List) return d[k] as List;
    }
  }
  return [];
}

String fmtApiJadwal(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String fmtJamJadwal(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay? parseJamJadwal(String s) {
  final p = s.split(':');
  if (p.length < 2) return null;
  final h = int.tryParse(p[0]), m = int.tryParse(p[1]);
  if (h == null || m == null) return null;
  return TimeOfDay(hour: h, minute: m);
}

const _namaHari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _namaBulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
];

String tglPanjangJadwal(DateTime d) =>
    '${_namaHari[d.weekday - 1]}, ${d.day} ${_namaBulan[d.month - 1]} ${d.year}';

InputDecoration _dekor(String label, {String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: AppColors.isiField,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );
}

/// Judul header (gaya teks sama dengan halaman lain).
Widget judulHeaderJadwal(String teks) {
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
// HALAMAN KELOLA JADWAL (SEKRETARIS)
// ---------------------------------------------------------------------------
class AdminJadwalPage extends StatefulWidget {
  const AdminJadwalPage({super.key});

  @override
  State<AdminJadwalPage> createState() => _AdminJadwalPageState();
}

Future<dynamic> _ambilJadwalServer() async =>
    (await ApiClient.dio.get('/jadwal', options: opsiJadwal)).data;

/// Daftar jadwal: dari server (salinannya disimpan di HP per akun), atau
/// salinan terakhir di HP saat offline.
Future<dynamic> ambilJadwalSekretaris() => CacheLokal.ambil('/jadwal', _ambilJadwalServer);

/// Dipanggil dari beranda sekretaris: simpan daftar jadwal dan riwayat jadwal
/// di HP agar dapat dilihat saat offline walaupun halamannya belum pernah
/// dibuka. Diulang paling cepat tiap 10 menit.
Future<void> simpanJadwalUntukOffline() async {
  const tugas = 'jadwal_sekretaris';
  if (!await CacheLokal.perluJalan(tugas, const Duration(minutes: 10))) return;
  try {
    await CacheLokal.simpan('/jadwal', await _ambilJadwalServer());
    await simpanRiwayatJadwalUntukOffline();
    await CacheLokal.tandaiJalan(tugas);
  } on DioException {
    // offline / gagal: dicoba lagi saat beranda dibuka berikutnya
  }
}

class _AdminJadwalPageState extends State<AdminJadwalPage> {
  List<JadwalItem> _daftar = [];
  bool _memuat = true;
  String? _gagal;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final list = _ambilList(await ambilJadwalSekretaris())
          .map((e) => JadwalItem.fromApi(Map<String, dynamic>.from(e as Map)))
          .where((j) => j.status != 'dibatalkan')
          .toList();
      if (!mounted) return;
      setState(() {
        _daftar = list;
        _gagal = null;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _gagal = pesanErrorJadwal(e);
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

  /// Saat offline jadwal hanya dapat dilihat; membuat, mengubah, membatalkan,
  /// dan menghapus jadwal hanya saat online.
  Future<bool> _pastikanOnline() async {
    final koneksi = KoneksiService.instance;
    if (koneksi.status.value == StatusKoneksi.online) return true;
    await koneksi.cek();
    if (!mounted) return false;
    if (koneksi.status.value == StatusKoneksi.online) return true;
    _snack('Sedang offline. Jadwal hanya dapat dilihat; perubahan jadwal dapat dilakukan saat online.');
    return false;
  }

  Future<void> _form({JadwalItem? awal}) async {
    if (!await _pastikanOnline()) return;
    if (!mounted) return;
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            awal == null ? const AdminTambahJadwalPage() : AdminEditJadwalPage(jadwal: awal),
      ),
    );
    if (ok == true) {
      _snack(awal == null ? 'Jadwal berhasil dibuat' : 'Jadwal berhasil diubah');
      _muat();
    }
  }

  Future<void> _batalkan(JadwalItem j) async {
    if (!await _pastikanOnline()) return;
    if (!mounted) return;
    final alasan = await showDialog<String>(
      context: context,
      builder: (_) => _DialogBatal(tanggal: tglPanjangJadwal(j.tanggal)),
    );
    if (alasan == null) return;
    try {
      await ApiClient.dio.post('/sekretaris/jadwal/${j.id}/batalkan',
          data: {'alasan': alasan}, options: opsiJadwal);
      _snack('Jadwal dibatalkan');
      _muat();
    } catch (e) {
      _snack(pesanErrorJadwal(e));
    }
  }

  Future<void> _hapus(JadwalItem j) async {
    if (!await _pastikanOnline()) return;
    if (!mounted) return;
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text(
          '${tglPanjangJadwal(j.tanggal)}\n\nJadwal ini belum memiliki pendaftar, sehingga dapat dihapus.',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Kembali')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.merah, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus Jadwal'),
          ),
        ],
      ),
    );
    if (ya != true) return;
    try {
      await ApiClient.dio.delete('/sekretaris/jadwal/${j.id}', options: opsiJadwal);
      _snack('Jadwal dihapus');
      _muat();
    } catch (e) {
      _snack(pesanErrorJadwal(e));
    }
  }

  void _bukaRiwayat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminRiwayatJadwalPage()),
    );
  }

  // -------------------------------------------------------------------------
  // HEADER (sama seperti halaman Imunisasi Anak: polos, judul di tengah)
  // Tombol kembali hanya muncul bila ada halaman sebelumnya.
  // -------------------------------------------------------------------------
  Widget _header() {
    final bisaKembali = Navigator.canPop(context);

    return Container(
      width: double.infinity,
      color: warnaHeaderJadwal,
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
                child: judulHeaderJadwal('Jadwal'),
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
                        child: Icon(Icons.arrow_back, color: Colors.white, size: 22),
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
    // Jadwal yang sudah lewat tidak ditampilkan di sini, hanya di Riwayat Jadwal.
    final mendatang = _daftar.where((j) => j.aktif && !j.selesai).toList()
      ..sort((a, b) => a.tanggal.compareTo(b.tanggal));

    return Scaffold(
      backgroundColor: AppColors.latar,
      // Tombol tetap di bawah tanpa kartu/latar putih
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: hijauTombolJadwal,
                      side: const BorderSide(color: hijauTombolJadwal, width: 1.4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _bukaRiwayat,
                    child: const Text('Riwayat',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.5)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hijauTombolJadwal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => _form(),
                    child: const Text('Tambah',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.5)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
                    if (_memuat)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_gagal != null)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.kuningMuda,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE6ECE8)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(_gagal!,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500, fontSize: 16.5)),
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
                    else ...[
                      if (mendatang.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
                          decoration: dekorKartuJadwal(),
                          child: const Text(
                            'Belum ada jadwal posyandu yang akan datang.\nTekan "Tambah" untuk membuat jadwal baru.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, height: 1.4, color: AppColors.teksRedup),
                          ),
                        )
                      else
                        for (final j in mendatang) _kartu(j),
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

  Widget _kartu(JadwalItem j) {
    final jam = j.jamSelesai.isEmpty ? j.jamMulai : '${j.jamMulai} - ${j.jamSelesai}';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: dekorKartuJadwal(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          kepalaKartuJadwal(tglPanjangJadwal(j.tanggal), kanan: '$jam WIB'),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bagianKartuJadwal(
                    Icons.location_on_outlined, 'Lokasi', j.lokasi.isEmpty ? '-' : j.lokasi),
                if (j.alasanKunci.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(j.alasanKunci,
                        style: const TextStyle(
                            fontSize: 15, height: 1.35, color: Color(0xFF2563EB))),
                  ),
                ],
                if (!j.terkunci) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (j.bolehUbah)
                        Expanded(child: _tombol('Edit', hijauTombolJadwal, () => _form(awal: j))),
                      if (j.bolehUbah && (j.bolehBatal || j.bolehHapus)) const SizedBox(width: 8),
                      if (j.bolehHapus)
                        Expanded(child: _tombol('Hapus', AppColors.merah, () => _hapus(j)))
                      else if (j.bolehBatal)
                        Expanded(
                            child: _tombol('Batalkan', AppColors.merah, () => _batalkan(j))),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tombol(String teks, Color warna, VoidCallback onTap) {
    return SizedBox(
      height: 40,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: warna,
          side: BorderSide(color: warna),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: onTap,
        child: Text(teks, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// DIALOG PEMBATALAN
// ---------------------------------------------------------------------------
class _DialogBatal extends StatefulWidget {
  final String tanggal;
  const _DialogBatal({required this.tanggal});

  @override
  State<_DialogBatal> createState() => _DialogBatalState();
}

class _DialogBatalState extends State<_DialogBatal> {
  final _c = TextEditingController();
  String? _err;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Batalkan jadwal?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.tanggal,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 17)),
          const SizedBox(height: 6),
          const Text(
            'Orang tua yang sudah mendaftar akan menerima pemberitahuan bahwa jadwal diperbarui.',
            style: TextStyle(fontSize: 16, color: AppColors.teksRedup),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _c,
            maxLines: 2,
            decoration: _dekor('Alasan pembatalan').copyWith(errorText: _err),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Kembali')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.merah, foregroundColor: Colors.white),
          onPressed: () {
            final t = _c.text.trim();
            if (t.isEmpty) {
              setState(() => _err = 'Alasan wajib diisi');
              return;
            }
            Navigator.pop(context, t);
          },
          child: const Text('Batalkan Jadwal'),
        ),
      ],
    );
  }
}
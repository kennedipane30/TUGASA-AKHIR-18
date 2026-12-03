import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/lokal/local_database.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/lencana_koneksi.dart' show KartuSinkronKecil;
import '../../core/utils/posyandu.dart';
import '../../core/pages/anak/semua_anak_page.dart';
import '../../core/pages/rekap/rekap_posyandu_page.dart';
import 'laporan_bulanan/laporan_bulanan_page.dart';
import '../../service/laporan_bulanan_service.dart' show LaporanBulananService;
import '../../service/rekap_service.dart' show RekapService;
import '../../service/anak_service.dart';
import '../auth/auth_provider.dart';
import 'anak/anak_berisiko_page.dart';
import 'riwayat/riwayat_page.dart';
import 'rujukan/rujukan_page.dart';

// Warna tampilan
const _hijauTeks = Color(0xFF065F46);
const _merah = Color(0xFFE11D48);
const _kuning = Color(0xFFD97706);
const _teal = Color(0xFF0F766E);

class BidanHome extends StatefulWidget {
  const BidanHome({super.key});

  @override
  State<BidanHome> createState() => _BidanHomeState();
}

class _BidanHomeState extends State<BidanHome> {
  int? _berisiko;

  @override
  void initState() {
    super.initState();
    _muatBerisiko();
    // Riwayat pemeriksaan disimpan di HP di latar belakang agar dapat dibuka
    // saat offline walaupun halaman riwayat belum pernah dibuka.
    unawaited(simpanRiwayatBidanUntukOffline());
    // Semua Anak + detail setiap anak juga disimpan untuk offline.
    unawaited(const AnakService('/bidan').simpanUntukOffline());
    // Laporan bulanan (bulan ini & 2 bulan sebelumnya) juga disimpan untuk offline.
    unawaited(const LaporanBulananService('/bidan').simpanUntukOffline());
    // Rekap Posyandu (gizi, SKDN, tidak hadir, suplemen) juga disimpan untuk offline.
    unawaited(RekapService().simpanUntukOffline('/bidan'));
  }

  void _bukaRekap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RekapPosyanduPage(prefix: '/bidan')),
    );
  }

  void _bukaRujukan() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BidanRujukanPage()),
    );
  }

  void _bukaLaporanBulanan() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => const BidanLaporanBulananPage()),
    );
  }

  Future<void> _muatBerisiko() async {
    try {
      final d = await const AnakService('/bidan').berisiko();
      if (!mounted) return;
      setState(() => _berisiko = d.ringkas.total);
    } catch (_) {}
  }

  Future<void> _bukaBerisiko() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AnakBerisikoPage()),
    );
    _muatBerisiko();
  }

  void _bukaAnak() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SemuaAnakPage(prefix: '/bidan', bisaKelolaImunisasi: true),
      ),
    );
  }

  void _bukaRiwayat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BidanRiwayatPage()),
    );
  }

  /// Nama depan pengguna yang login, huruf kapital (mis. "KENNEDI").
  String _namaSapaan(Map? user) {
    final nama = (user?['nama'] ?? '').toString().trim();
    if (nama.isEmpty) return 'BIDAN';
    return nama.split(RegExp(r'\s+')).first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final pos = (user?['posyandu'] ?? '').toString();
    final lokasi = pos.isEmpty
        ? 'Posyandu belum ditetapkan'
        : 'Posyandu ${labelPosyandu(pos)}';

    return HomeShell(
      peran: 'Bidan',
      lokasi: lokasi,
      sapaan: _namaSapaan(user),
      kartuUtama: _kartuDeteksiDini(lokasi),
      children: [
        _menuGrid(),
        KartuSinkronKecil(hitung: _hitungSinkron),
      ],
    );
  }

  /// Data bidan di HP (riwayat imunisasi awal, pemeriksaan, rujukan).
  Future<(int, int)> _hitungSinkron() async {
    final db = LocalDatabase.instance;
    final r = await db.pantauAntrean().first;
    return (await db.jumlahPendingPeran('bidan'), r.gagal);
  }

  // -------------------------------------------------------------------------
  // KARTU STATUS: ringkasan anak yang perlu perhatian bidan
  // -------------------------------------------------------------------------
  Widget _kartuDeteksiDini(String lokasi) {
    final n = _berisiko;

    if (n == null) {
      return const KartuHome(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final aman = n == 0;
    return KartuHome(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KepalaKartuHome(
            ikon: Icons.monitor_heart_outlined,
            judul: 'Deteksi Dini',
            lencana: aman
                ? const LencanaStatusHome(teks: 'Aman')
                : LencanaStatusHome.jenis('bahaya', 'Perlu tindakan'),
          ),
          const SizedBox(height: 16),
          BarisInfoHome(
            Icons.warning_amber_rounded,
            'Berisiko',
            aman ? 'Tidak ada anak berisiko' : '$n anak perlu perhatian',
            warnaNilai: aman ? null : _merah,
          ),
          BarisInfoHome(Icons.place_outlined, 'Wilayah', lokasi),
          BarisInfoHome(Icons.today_rounded, 'Diperbarui', 'Saat halaman dibuka'),
          const SizedBox(height: 4),
          TombolUtamaHome(
            label: aman ? 'Lihat Semua Anak' : 'Lihat Anak Berisiko',
            ikon: aman ? Icons.child_care : Icons.priority_high_rounded,
            onTap: aman ? _bukaAnak : _bukaBerisiko,
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // GRID LAYANAN (ikon memakai gambar yang sudah ada)
  // -------------------------------------------------------------------------
  Widget _menuGrid() {
    return GridLayananHome(
      judul: 'Layanan Bidan',
      item: [
        ItemLayananHome(
          aset: 'deteksi_dini.png',
          cadangan: Icons.warning_amber_rounded,
          warna: _merah,
          judul: 'Deteksi\nDini',
          onTap: _bukaBerisiko,
          badge: _berisiko,
          badgeWarna: _merah,
        ),
        ItemLayananHome(
          aset: 'semua_anak.png',
          cadangan: Icons.child_care,
          warna: _hijauTeks,
          judul: 'Semua\nAnak',
          onTap: _bukaAnak,
        ),
        ItemLayananHome(
          aset: 'riwatar_pemeriksaan.png',
          cadangan: Icons.history,
          warna: _teal,
          judul: 'Riwayat\nPemeriksaan',
          onTap: _bukaRiwayat,
        ),
        ItemLayananHome(
          aset: 'surat_rujukan.png',
          cadangan: Icons.description_outlined,
          warna: _kuning,
          judul: 'Surat\nRujukan',
          onTap: _bukaRujukan,
        ),
        ItemLayananHome(
          aset: 'rekap_skdn.png',
          cadangan: Icons.assessment_outlined,
          warna: _teal,
          judul: 'Rekap\nPosyandu',
          onTap: _bukaRekap,
        ),
        ItemLayananHome(
          aset: 'laporan_bulanan.png',
          cadangan: Icons.picture_as_pdf_outlined,
          warna: _teal,
          judul: 'Laporan\nBulanan',
          onTap: _bukaLaporanBulanan,
        ),
      ],
    );
  }
}
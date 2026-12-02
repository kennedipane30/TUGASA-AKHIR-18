import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/no_hp.dart';
import '../../../service/admin_service.dart';
import 'edit_akun_page.dart';
import 'kelola_akun_page.dart';

const _teksGelap = Color(0xFF1F2937);

/// Detail satu akun petugas (kader / bidan).
/// Mengembalikan pesan (String) ke halaman Kelola Akun bila ada perubahan.
class DetailAkunPage extends StatefulWidget {
  final StaffAkun akun;
  final String desa;

  const DetailAkunPage({super.key, required this.akun, required this.desa});

  @override
  State<DetailAkunPage> createState() => _DetailAkunPageState();
}

class _DetailAkunPageState extends State<DetailAkunPage> {
  final _service = AdminService();
  late bool _aktif = widget.akun.aktif;
  bool _proses = false;
  String? _pesanKembali;

  StaffAkun get a => widget.akun;

  void _snack(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  String _bersih(Object e) => e.toString().replaceFirst('Exception: ', '');

  /// Pesan setelah perubahan: tersimpan di server, atau baru di HP.
  String _hasil(String teks, bool terkirim) =>
      terkirim ? teks : '$teks di HP. Berlaku setelah tersinkron saat online.';

  Future<void> _ubah() async {
    final hasil = await Navigator.push<(String, bool)>(
      context,
      MaterialPageRoute(builder: (_) => EditAkunPage(akun: a, desa: widget.desa)),
    );
    if (hasil == null || !mounted) return;
    Navigator.pop(context, _hasil('Akun ${hasil.$1} diperbarui', hasil.$2));
  }

  Future<void> _buangPerubahan() async {
    await _service.buangPerubahan(a);
    if (!mounted) return;
    Navigator.pop(context, 'Perubahan yang ditolak dibuang');
  }

  Future<void> _gantiStatus(bool nilai) async {
    setState(() => _proses = true);
    try {
      final terkirim = await _service.setAktifAkun(a, nilai);
      if (!mounted) return;
      setState(() => _aktif = nilai);
      _pesanKembali = _hasil('Akun ${a.nama} ${nilai ? 'diaktifkan' : 'dinonaktifkan'}', terkirim);
      _snack(_pesanKembali!);
    } catch (e) {
      _snack(_bersih(e));
    } finally {
      if (mounted) setState(() => _proses = false);
    }
  }

  Future<void> _hapus() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus akun?'),
        content: Text(a.belumTersinkron
            ? 'Akun ${a.nama} belum tersinkron. Akun ini akan dibatalkan dari HP.'
            : 'Akun ${a.nama} (${a.labelPeran} ${widget.desa}) akan dihapus dan tidak dapat login lagi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.merah, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true) return;
    setState(() => _proses = true);
    try {
      final terkirim = await _service.hapusAkun(a);
      if (!mounted) return;
      Navigator.pop(
          context,
          a.belumTersinkron
              ? 'Akun ${a.nama} dibatalkan'
              : _hasil('Akun ${a.nama} dihapus', terkirim));
    } catch (e) {
      _snack(_bersih(e));
      if (mounted) setState(() => _proses = false);
    }
  }

  // ------------------------------------------------------------------ tampilan

  /// Keterangan sinkron: menunggu dikirim, atau ditolak server beserta alasannya.
  Widget _bannerSinkron() {
    final tolak = a.ditolak;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: tolak ? AppColors.merahMuda : AppColors.kuningMuda,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(tolak ? Icons.error_outline : Icons.cloud_upload_outlined,
              color: tolak ? AppColors.merah : AppColors.kuning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tolak
                  ? 'Perubahan ditolak server: ${a.pesanSinkron}'
                  : a.belumTersinkron
                      ? 'Akun ini masih tersimpan di HP dan belum dapat dipakai login. '
                          'Akun dibuat di server otomatis saat online.'
                      : a.akanDihapus
                          ? 'Hapus akun tersimpan di HP dan dikirim otomatis saat online.'
                          : 'Perubahan tersimpan di HP dan berlaku setelah tersinkron saat online.',
              style: const TextStyle(fontSize: 15, height: 1.35, color: _teksGelap),
            ),
          ),
          if (tolak)
            TextButton(onPressed: _proses ? null : _buangPerubahan, child: const Text('Buang')),
        ],
      ),
    );
  }

  Widget _baris(String label, String? nilai) {
    const gaya = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.3, color: _teksGelap);
    final kosong = nilai == null || nilai.trim().isEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 118, child: Text(label, style: gaya)),
          const Text(': ', style: gaya),
          Expanded(
            child: Text(
              kosong ? 'Belum dilengkapi' : nilai,
              style: kosong
                  ? const TextStyle(fontSize: 16, height: 1.3, color: AppColors.teksRedup)
                  : gaya,
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu({required String judul, Widget? kanan, required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: bayanganKartuAkun,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          kepalaKartuAkun(judul, kanan: kanan),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: child,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) Navigator.pop(context, _pesanKembali);
      },
      child: Scaffold(
        backgroundColor: AppColors.latar,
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
                        foregroundColor: AppColors.merah,
                        side: const BorderSide(color: AppColors.merah, width: 1.4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _proses ? null : _hapus,
                      child: const Text('Hapus',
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
                        backgroundColor: hijauHeaderAkun,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _proses ? null : _ubah,
                      child: const Text('Edit',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.5)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: AnnotatedRegion(
          value: gayaStatusBarAkun,
          child: Column(
            children: [
              const HeaderAkun(judul: 'Detail Akun', kembali: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (a.labelSinkron.isNotEmpty) _bannerSinkron(),
                    _kartu(
                      judul: 'Data Akun',
                      kanan: Text(a.labelPeran,
                          style: const TextStyle(
                              fontSize: 15.5, fontWeight: FontWeight.w600, color: _teksGelap)),
                      child: Column(
                        children: [
                          _baris('Nama', a.nama),
                          _baris('Role', a.labelPeran),
                          _baris('No. HP', formatNoHp(a.noHp)),
                          _baris('Posyandu', widget.desa),
                        ],
                      ),
                    ),
                    _kartu(
                      judul: 'Data Diri',
                      child: Column(
                        children: [
                          // Diisi lewat fitur "lengkapi data diri" kader / bidan (menyusul).
                          _baris('NIK', null),
                          _baris('Tanggal Lahir', null),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: bayanganKartuAkun,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text('Status Akun',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600, color: _teksGelap)),
                          ),
                          Text(_aktif ? 'Aktif' : 'Nonaktif',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: _aktif ? AppColors.hijau : AppColors.teksRedup)),
                          Switch(
                            value: _aktif,
                            activeThumbColor: hijauHeaderAkun,
                            // Akun baru yang belum tersinkron belum ada di server.
                            onChanged: _proses || a.belumTersinkron ? null : _gantiStatus,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
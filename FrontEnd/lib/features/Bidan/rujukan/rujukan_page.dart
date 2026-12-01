import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/pages/rekap/rekap_posyandu_page.dart';
import '../../../core/pages/rujukan/rujukan_detail_view.dart';
import '../../../core/theme/app_colors.dart';
import '../../../service/anak_service.dart';
import '../../../service/rujukan_service.dart';
import '../../../service/sinkron_service.dart';
import 'tambah_rujukan_page.dart';
import 'detail_rujukan_page.dart';
import 'lokal/rujukan_lokal.dart';

// ============================================================================
// SURAT RUJUKAN - BIDAN
// Tab Aktif (dirujuk) / Selesai (selesai & dibatalkan), saran "Perlu Dirujuk",
// dan tombol Buat Rujukan.
// Offline-first: tab Aktif dibaca dari HP (termasuk rujukan yang belum
// terkirim); tab Selesai dari server, atau dari HP saat offline.
// ============================================================================

class BidanRujukanPage extends StatefulWidget {
  const BidanRujukanPage({super.key});

  @override
  State<BidanRujukanPage> createState() => _BidanRujukanPageState();
}

class _BidanRujukanPageState extends State<BidanRujukanPage> {
  final _svc = const RujukanService();
  int _tab = 0; // 0 aktif, 1 selesai
  List<RujukanRingkas>? _data;
  List<AnakBerisiko> _perlu = [];
  List<AnakBerisiko> _berisiko = [];
  bool _loading = true;
  String? _error;
  bool _offline = false;
  StreamSubscription<List<RujukanRingkas>>? _sub;

  @override
  void initState() {
    super.initState();
    _muat();
    // Kirim rujukan yang belum terkirim & ambil perubahan server.
    SinkronService.instance.setelahSimpan();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _dengarLokal({required bool aktif}) {
    _sub?.cancel();
    _sub = pantauRujukanLokal(aktif: aktif).listen((d) {
      if (!mounted) return;
      setState(() {
        _data = d;
        _perlu = _saringPerlu(d);
        _loading = false;
        _error = null;
      });
    }, onError: (Object e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    });
  }

  // anak yang sudah punya rujukan aktif tidak disarankan lagi
  List<AnakBerisiko> _saringPerlu(List<RujukanRingkas> aktif) {
    if (_tab != 0) return [];
    final sudah = aktif.map((e) => e.anakId).toSet();
    return _berisiko.where((a) => a.tinggi && !sudah.contains(a.anak.anakId)).toList();
  }

  Future<void> _muatBerisiko() async {
    try {
      final b = await const AnakService('/bidan').berisiko();
      if (!mounted) return;
      setState(() {
        _berisiko = b.anak;
        _perlu = _saringPerlu(_data ?? []);
      });
    } catch (_) {}
  }

  Future<void> _muat() async {
    setState(() {
      _loading = _data == null;
      _error = null;
    });
    if (_tab == 0) {
      _offline = false;
      _dengarLokal(aktif: true);
      unawaited(_muatBerisiko());
      return;
    }
    _sub?.cancel();
    _sub = null;
    try {
      final d = await _svc.daftarBidan('selesai');
      if (!mounted || _tab != 1) return;
      setState(() {
        _data = d;
        _perlu = [];
        _loading = false;
        _offline = false;
      });
    } catch (e) {
      if (!mounted || _tab != 1) return;
      // Server tidak dapat dihubungi: tampilkan rujukan selesai yang ada di HP.
      _offline = true;
      _dengarLokal(aktif: false);
    }
  }

  Future<void> _segarkan() async {
    await SinkronService.instance.sinkronSekarang();
    await _muat();
  }

  void _gantiTab(int i) {
    if (i == _tab) return;
    setState(() {
      _tab = i;
      _data = null;
      _perlu = [];
    });
    _muat();
  }

  Future<void> _buat([String? anakId]) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TambahRujukanPage(anakIdAwal: anakId)),
    );
    if (hasil == true) _muat();
  }

  Future<void> _buka(RujukanRingkas r) async {
    final ubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DetailRujukanBidanPage(id: r.id)),
    );
    if (ubah == true) _muat();
  }

  Widget _kartuTab(int i, String label) {
    final aktif = _tab == i;
    return Expanded(
      child: Material(
        color: aktif ? AppColors.hijau : Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _gantiTab(i),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: aktif ? AppColors.hijau : garisKartuRekap, width: 1.2),
            ),
            child: Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600, color: aktif ? Colors.white : Colors.black87)),
          ),
        ),
      ),
    );
  }

  Widget _kartuPerlu() {
    if (_tab != 0 || _perlu.isEmpty) return const SizedBox.shrink();
    return KartuRekap(
      title: 'Perlu Dirujuk',
      trailing: teksKananRekap('${_perlu.length} anak'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Anak dengan risiko tinggi dari penimbangan terakhir.',
              style: TextStyle(fontSize: 13.5, color: redupRujukan)),
          const SizedBox(height: 8),
          for (var i = 0; i < _perlu.length; i++)
            Container(
              margin: EdgeInsets.only(bottom: i == _perlu.length - 1 ? 0 : 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: garisRujukan, width: 1.2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_perlu[i].anak.nama,
                            style: const TextStyle(
                                fontSize: 15.5, fontWeight: FontWeight.w700, color: teksRujukan)),
                        const SizedBox(height: 2),
                        Text(_perlu[i].anak.usiaTeks,
                            style: const TextStyle(fontSize: 13.5, color: redupRujukan)),
                        const SizedBox(height: 4),
                        Text(_perlu[i].alasan.join(', '),
                            style: const TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.merah)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => _buat(_perlu[i].anak.anakId),
                    style: TextButton.styleFrom(foregroundColor: AppColors.hijau),
                    child: const Text('Rujuk', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _isi() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Text(_error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 14),
            SizedBox(
              width: 170,
              child: TombolRujukan(label: 'Coba Lagi', ikon: Icons.refresh, onTap: _segarkan),
            ),
          ],
        ),
      );
    }
    final d = _data ?? [];
    return Column(
      children: [
        if (_offline)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text('Offline: menampilkan rujukan yang tersimpan di HP.',
                style: TextStyle(fontSize: 13.5, color: redupRujukan)),
          ),
        _kartuPerlu(),
        if (d.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                const Icon(Icons.description_outlined, size: 46, color: redupRujukan),
                const SizedBox(height: 10),
                Text(_tab == 0 ? 'Belum ada rujukan aktif.' : 'Belum ada rujukan selesai.',
                    style: const TextStyle(fontSize: 15, color: redupRujukan)),
              ],
            ),
          )
        else
          for (final r in d) KartuRingkasRujukan(r, onTap: () => _buka(r)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
            headerRekap(context, 'Surat Rujukan'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                children: [
                  _kartuTab(0, 'Aktif'),
                  const SizedBox(width: 10),
                  _kartuTab(1, 'Selesai'),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _segarkan,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  children: [_isi()],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: TombolRujukan(label: 'Tambah Rujukan', ikon: Icons.add, onTap: () => _buat()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../service/koneksi_service.dart';
import '../../service/sinkron_service.dart';

/// Lencana status koneksi di header beranda: Online / Offline, dan
/// "Menyinkronkan..." saat data HP sedang dikirim (kader & bidan).
class LencanaKoneksi extends StatefulWidget {
  /// true untuk peran yang mengirim data dari HP (kader & bidan).
  final bool tampilkanSinkron;

  const LencanaKoneksi({super.key, this.tampilkanSinkron = false});

  @override
  State<LencanaKoneksi> createState() => _LencanaKoneksiState();
}

class _LencanaKoneksiState extends State<LencanaKoneksi> {
  @override
  void initState() {
    super.initState();
    KoneksiService.instance.mulai();
  }

  Widget _pil(String teks, IconData ikon, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 15, color: warna),
          const SizedBox(width: 5),
          Text(teks, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: warna)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<StatusKoneksi>(
      valueListenable: KoneksiService.instance.status,
      builder: (context, koneksi, _) => ValueListenableBuilder<StatusSinkron>(
        valueListenable: SinkronService.instance.status,
        builder: (context, sinkron, _) {
          final Widget pil;
          if (koneksi == StatusKoneksi.offline) {
            pil = _pil('Offline', Icons.cloud_off_rounded, const Color(0xFFB3261E));
          } else if (widget.tampilkanSinkron && sinkron.berjalan && koneksi == StatusKoneksi.online) {
            pil = _pil('Menyinkronkan...', Icons.sync_rounded, const Color(0xFF8A5A00));
          } else if (koneksi == StatusKoneksi.online) {
            pil = _pil('Online', Icons.cloud_done_rounded, const Color(0xFF1F7A5C));
          } else {
            pil = _pil('Memeriksa...', Icons.cloud_sync_rounded, const Color(0xFF5F6368));
          }
          return Tooltip(
            message: koneksi == StatusKoneksi.offline
                ? 'Tidak terhubung ke server. Data disimpan di HP dan dikirim otomatis saat online.'
                : 'Terhubung ke server',
            child: GestureDetector(onTap: KoneksiService.instance.cek, child: pil),
          );
        },
      ),
    );
  }
}
// ============================================================================
// KARTU SINKRONISASI KECIL (bagian bawah beranda, sama untuk semua peran)
// ============================================================================

/// Kartu kecil status sinkronisasi: berapa data di HP yang belum terkirim,
/// yang ditolak server, dan kapan terakhir berhasil sinkron. Sinkron tetap
/// berjalan otomatis; tombol di kanan hanya untuk mencoba kirim sekarang.
class KartuSinkronKecil extends StatefulWidget {
  /// Hitung data di HP milik peran ini: (belum terkirim, ditolak server).
  final Future<(int, int)> Function() hitung;

  const KartuSinkronKecil({super.key, required this.hitung});

  @override
  State<KartuSinkronKecil> createState() => _KartuSinkronKecilState();
}

class _KartuSinkronKecilState extends State<KartuSinkronKecil> {
  int _belum = 0;
  int _ditolak = 0;
  Timer? _jam;

  @override
  void initState() {
    super.initState();
    KoneksiService.instance.mulai();
    SinkronService.instance.status.addListener(_muat);
    _muat();
    // Data baru bisa masuk antrean dari halaman lain: hitung ulang berkala.
    _jam = Timer.periodic(const Duration(seconds: 20), (_) => _muat());
  }

  @override
  void dispose() {
    _jam?.cancel();
    SinkronService.instance.status.removeListener(_muat);
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final (belum, ditolak) = await widget.hitung();
      if (!mounted) return;
      if (belum != _belum || ditolak != _ditolak) {
        setState(() {
          _belum = belum;
          _ditolak = ditolak;
        });
      }
    } catch (_) {}
  }

  Future<void> _kirimSekarang() async {
    if (KoneksiService.instance.status.value == StatusKoneksi.offline) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Anda sedang offline. Data dikirim otomatis saat online.'),
      ));
      return;
    }
    try {
      await SinkronService.instance.sinkronSekarang();
    } catch (_) {}
    await _muat();
  }

  static String _dua(int n) => n.toString().padLeft(2, '0');

  static String _waktu(DateTime t) {
    final kini = DateTime.now();
    final jam = '${_dua(t.hour)}:${_dua(t.minute)}';
    final hariIni = t.year == kini.year && t.month == kini.month && t.day == kini.day;
    return hariIni ? 'hari ini $jam' : '${_dua(t.day)}/${_dua(t.month)}/${t.year} $jam';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<StatusKoneksi>(
      valueListenable: KoneksiService.instance.status,
      builder: (context, koneksi, _) => ValueListenableBuilder<StatusSinkron>(
        valueListenable: SinkronService.instance.status,
        builder: (context, st, _) {
          final offline = koneksi == StatusKoneksi.offline;
          final IconData ikon;
          final Color warna;
          final String judul;
          if (st.berjalan && !offline) {
            ikon = Icons.sync_rounded;
            warna = const Color(0xFF8A5A00);
            judul = 'Menyinkronkan...';
          } else if (_ditolak > 0) {
            ikon = Icons.error_outline_rounded;
            warna = const Color(0xFFB3261E);
            judul = '$_ditolak data ditolak server';
          } else if (_belum > 0) {
            ikon = offline ? Icons.cloud_off_rounded : Icons.cloud_upload_outlined;
            warna = const Color(0xFF8A5A00);
            judul = offline ? '$_belum data menunggu online' : '$_belum data belum terkirim';
          } else {
            ikon = Icons.cloud_done_rounded;
            warna = const Color(0xFF1F7A5C);
            judul = 'Semua data tersinkron';
          }
          final terakhir = st.terakhirBerhasil;
          final keterangan = terakhir == null
              ? 'Data dikirim otomatis saat online'
              : 'Terakhir sinkron ${_waktu(terakhir)}';

          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBEC9C2).withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(ikon, size: 18, color: warna),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          judul,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: warna),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          keterangan,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5, color: Color(0xFF3F4944)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Kirim sekarang',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF3F4944)),
                    onPressed: st.berjalan ? null : _kirimSekarang,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
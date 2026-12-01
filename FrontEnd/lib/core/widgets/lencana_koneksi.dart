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
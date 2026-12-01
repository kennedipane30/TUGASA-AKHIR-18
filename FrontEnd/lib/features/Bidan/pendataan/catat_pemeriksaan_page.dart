import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/status_gizi_widget.dart';
import '../../../service/kbm_model.dart';
import '../../../service/imunisasi_service.dart';
import '../../../service/kpsp_service.dart';
import '../../OrangTua/pendaftaran/pendaftaran_page.dart' show RencanaAnakJadwal;
import '../imunisasi/imunisasi_anak_page.dart';
import '../imunisasi/imunisasi_lihat_body.dart' show tampilkanBuktiImunisasi;
import '../../../core/lokal/foto_lokal.dart';
import '../../../core/lokal/local_database.dart' show LocalDatabase;
import 'detail_bidan_lokal.dart';

part 'form_pemeriksaan.dart';
part 'form_suplemen_page.dart';
part 'form_imunisasi_page.dart';
part 'form_kpsp_page.dart';
part 'kartu_pemeriksaan.dart';
part 'edit_pemeriksaan_page.dart';

// ---------------------------------------------------------------------------
// HALAMAN CATAT PEMERIKSAAN (anak yang belum memiliki catatan bidan)
// Imunisasi & suplemen sesuai jadwal dicentang otomatis.
// ---------------------------------------------------------------------------
class CatatPemeriksaanPage extends StatefulWidget {
  final String pendaftaranId;
  final String nomor;

  const CatatPemeriksaanPage({
    super.key,
    required this.pendaftaranId,
    required this.nomor,
  });

  @override
  State<CatatPemeriksaanPage> createState() => _CatatPemeriksaanState();
}

class _CatatPemeriksaanState extends State<CatatPemeriksaanPage>
    with _FormPemeriksaan<CatatPemeriksaanPage>,
        _FormSuplemen<CatatPemeriksaanPage>,
        _FormImunisasi<CatatPemeriksaanPage>,
        _FormKpsp<CatatPemeriksaanPage>,
        _KartuPemeriksaan<CatatPemeriksaanPage> {
  @override
  String get pendaftaranId => widget.pendaftaranId;

  @override
  String get nomor => widget.nomor;

  @override
  bool get modeEdit => false;

  @override
  void initState() {
    super.initState();
    _muat();
    _jam = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && _mulaiSesi != null) setState(() {});
    });
  }

  @override
  Future<void> _muat() async {
    try {
      // Offline-first: server lebih dulu (salinannya disimpan di HP); bila
      // offline, salinan di HP. Isian bidan yang belum terkirim ikut ditampilkan.
      final hasilDetail = await ambilDetailBidan(widget.pendaftaranId);
      final detail = hasilDetail.detail;

      // Waktu mulai sesi posyandu.
      final jd = detail['jadwal'];
      DateTime? mulaiSesi;
      if (jd is Map) {
        final t = jd['tanggal']?.toString() ?? '';
        mulaiSesi = _waktuMulaiSesi(
          t.length >= 10 ? DateTime.tryParse(t.substring(0, 10)) : null,
          jd['jam_mulai']?.toString() ?? '',
        );
      }

      // Isi awal dari catatan yang sudah ada.
      final c = detail['catatan'];
      if (c is Map) {
        _catatanOrtu.text = c['catatan_evaluasi']?.toString() ?? '';
        _saranGizi.text = c['saran_gizi']?.toString() ?? '';
        _fotoBukti = c['foto_bukti']?.toString() ?? '';
      }

      // Riwayat imunisasi sebelum posyandu.
      final status = detail['status_riwayat_imunisasi']?.toString() ?? '';
      final luar = <RiwayatImunisasi>[];
      final rl = detail['riwayat_luar'];
      if (rl is List) {
        for (final e in rl) {
          if (e is Map) luar.add(RiwayatImunisasi.fromJson(Map<String, dynamic>.from(e)));
        }
      }

      // Imunisasi yang sudah tersimpan pada kunjungan ini.
      for (final v in _imunisasiDipilih.values) {
        v.dispose();
      }
      _imunisasiDipilih.clear();
      _imunisasiSesiIni.clear();
      _kondisi = null;
      final imun = detail['imunisasi'];
      if (imun is List) {
        for (final e in imun) {
          if (e is Map && e['jenis_imunisasi_id'] != null) {
            final k = '${e['jenis_imunisasi_id']}|${e['dosis_ke']}';
            _imunisasiDipilih[k] = _PilihImunisasi();
            _imunisasiSesiIni.add(k);
          }
        }
      }

      // Kondisi anak sebelum imunisasi mengikuti pendataan kader ("Sedang sakit").
      final ukurKader = detail['pengukuran'] is Map
          ? Map<String, dynamic>.from(detail['pengukuran'] as Map)
          : const <String, dynamic>{};
      final sakitKader = ukurKader['sedang_sakit'] == true;
      _kondisi = sakitKader ? KondisiImunisasi.sakit : KondisiImunisasi.sehat;

      // Suplemen yang sudah tersimpan.
      for (final s in _suplemen) {
        s.dispose();
      }
      _suplemen.clear();
      final sup = detail['suplemen'];
      if (sup is List) {
        for (final e in sup) {
          if (e is! Map) continue;
          final jenis = e['jenis']?.toString() ?? '';
          if (jenis.isEmpty) continue;
          final dosis = e['dosis']?.toString() ?? '';
          final satuan = e['satuan']?.toString() ?? '';
          final jumlah = int.tryParse(e['jumlah']?.toString() ?? '') ?? 0;
          final dataLama = jumlah < 1;
          _suplemen.add(_BarisSuplemen(
            nama: namaSuplemen(jenis),
            dosis: dataLama ? (e['keterangan_dosis']?.toString() ?? '') : dosis,
            catatan: e['catatan']?.toString() ?? '',
            aturanPakai: e['aturan_pakai']?.toString() ?? '',
            jumlah: dataLama ? 1 : jumlah,
            satuan: satuan.isEmpty ? 'kapsul' : satuan,
            tetap: _namaVitaminA(jenis) || _namaObatCacing(jenis),
          ));
        }
      }

      // Catatan belum pernah disimpan: imunisasi & suplemen sesuai jadwal dipilih otomatis.
      final rRaw = detail['rencana'];
      final rencana = rRaw is Map ? RencanaAnakJadwal.fromApi(Map<String, dynamic>.from(rRaw)) : null;
      final usiaBln = int.tryParse(detail['usia_bulan']?.toString() ?? '') ?? 0;
      var otomatis = false;
      if (rencana != null && c is! Map) {
        // Anak sakit menurut kader: imunisasi tidak dicentang otomatis (imunisasi ditunda).
        if (status == StatusRiwayatImunisasi.dikonfirmasi && !sakitKader) {
          for (final it in rencana.imunisasi) {
            if (it.jenisImunisasiId.isEmpty) continue;
            final k = '${it.jenisImunisasiId}|${it.dosisKe}';
            if (!_imunisasiDipilih.containsKey(k)) {
              _imunisasiDipilih[k] = _PilihImunisasi();
              otomatis = true;
            }
          }
        }
        for (final it in rencana.suplemen) {
          if (_suplemenAda(it.jenis)) continue;
          _suplemen.add(it.jenis == 'vitamin_a' ? _vitaminA(usiaBln) : _obatCacing(usiaBln));
          otomatis = true;
        }
      }

      // Form suplemen langsung tampil (satu baris kosong bila belum ada suplemen).
      _siapkanFormSuplemen();

      // KPSP: umur anak menentukan lembar yang dipakai; jawaban yang sudah
      // tersimpan pada kunjungan ini ditampilkan kembali.
      _kpspUsiaAnak = usiaBln;
      _isiKpspTersimpan(detail['kpsp']);

      // Catatan baru & anak sakit menurut kader: hasil pemeriksaan diisi awal (dapat diubah bidan).
      if (c is! Map && sakitKader && _catatanOrtu.text.trim().isEmpty) {
        final keluhan = (ukurKader['keluhan'] ?? '').toString().trim();
        _catatanOrtu.text = 'Anak sedang sakit${keluhan.isEmpty ? '' : ' ($keluhan)'} '
            'sehingga imunisasi ditunda sampai anak sehat.';
      }

      // Kartu imunisasi anak (jadwal + status).
      KartuImunisasi? kartu;
      String? gagalKartu;
      final anakId = (detail['anak'] is Map) ? (detail['anak']['id']?.toString() ?? '') : '';
      if (anakId.isNotEmpty && hasilDetail.offline) {
        // Offline: pakai kartu imunisasi yang tersimpan di HP.
        kartu = await _svcImunisasi.kartuAnakLokal(anakId);
        if (kartu == null) {
          gagalKartu = 'Kartu imunisasi anak ini belum tersimpan di HP. '
              'Buka antrean sekali saat online agar imunisasi dapat dicatat offline.';
        }
      } else if (anakId.isNotEmpty) {
        try {
          // Online: dari server (salinannya disimpan di HP); jaringan putus: dari HP.
          kartu = await _svcImunisasi.kartuAnak(anakId);
        } catch (e) {
          gagalKartu = _pesanError(e);
        }
      }

      if (!mounted) return;
      setState(() {
        _detail = detail;
        _mulaiSesi = mulaiSesi;
        _statusRiwayat = status.isEmpty ? StatusRiwayatImunisasi.belumDitanya : status;
        _riwayatLuar = luar;
        _kartu = kartu;
        _gagalKartu = gagalKartu;
        _otomatis = otomatis;
        _gagal = null;
        _memuat = false;
      });
      // Lembar KPSP diambil setelah halaman tampil, supaya jaringan yang lambat
      // tidak menahan tampilnya hasil pengukuran dan imunisasi.
      unawaited(_muatKpsp());
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _gagal = _pesanError(e);
        _memuat = false;
      });
    }
  }

  Widget _header() {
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 56),
                child: _judulTebal('Catat Pemeriksaan'),
              ),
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
              child: _memuat
                  ? const Center(child: CircularProgressIndicator())
                  : _gagal != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_gagal!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17)),
                                const SizedBox(height: 12),
                                tombolHijauBidan('Coba Lagi', ikon: Icons.refresh, onPressed: () {
                                  setState(() => _memuat = true);
                                  _muat();
                                }),
                              ],
                            ),
                          ),
                        )
                      : _isi(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: (_memuat || _gagal != null) ? null : _tombolBawah(),
    );
  }

  Widget _tombolBawah() {
    final terkunci = _mulaiNanti != null;
    final label = terkunci
        ? 'Sesi Belum Dimulai'
        : _kirim
            ? 'Menyimpan...'
            : 'Simpan Catatan';

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, -2))],
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: OutlinedButton(
                  onPressed: _kirim ? null : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.merah,
                    side: const BorderSide(color: AppColors.merah, width: 1.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Batal'),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: (_kirim || terkunci) ? null : _simpan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _hijauHeader,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _hijauHeader.withValues(alpha: 0.45),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
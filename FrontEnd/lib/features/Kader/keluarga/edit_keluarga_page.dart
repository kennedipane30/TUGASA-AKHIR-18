import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/utils/no_hp.dart';
import 'form_anak.dart';
import 'keluarga.dart';
import 'lokal/keluarga_lokal.dart';

/// Edit data keluarga oleh kader.
///  - Data akun (nama, NIK, No. HP) hanya ditampilkan (tidak diubah di sini).
///  - Data keluarga (ibu, alamat, suami/ayah) dapat diubah lalu disimpan.
///  - Data anak dapat ditambah dan diubah (tidak dihapus, demi riwayat pemeriksaan).
///  - Hanya anak aktif yang ditampilkan. Anak arsip (pindah, meninggal, lulus posyandu)
///    hanya dilihat dan dikelola orang tua di Data Keluarga > Data Anak.
class EditKeluargaPage extends StatefulWidget {
  final String keluargaId;
  const EditKeluargaPage({super.key, required this.keluargaId});

  @override
  State<EditKeluargaPage> createState() => _EditKeluargaPageState();
}

class _EditKeluargaPageState extends State<EditKeluargaPage> {
  final _key = GlobalKey<FormState>();
  final _keluarga = IsianKeluarga();

  bool _memuat = true;
  bool _menyimpan = false;
  String? _galat;

  String _nama = '', _nik = '', _hp = '';
  List<IsianAnak> _anak = [];

  /// Perubahan keluarga ini yang masih di HP (belum tersinkron) / ditolak server.
  int _pending = 0;
  List<Map<String, dynamic>> _ditolak = [];

  static const _diHp = 'tersimpan di HP. Berlaku setelah tersinkron saat online.';

  Future<void> _muatAntrean() async {
    final antrean = (await AntreanKeluargaKader.semua())
        .where((o) => o['keluarga_id'] == widget.keluargaId)
        .toList();
    if (!mounted) return;
    setState(() {
      _pending = antrean.where((o) => o['status'] == 'pending').length;
      _ditolak = antrean.where((o) => o['status'] == 'ditolak').toList();
    });
  }

  Future<void> _buang(String kunci) async {
    await AntreanKeluargaKader.buang(kunci);
    await _muatAntrean();
  }

  /// Keterangan perubahan yang belum berlaku (menunggu sinkron / ditolak).
  Widget _kartuAntrean() {
    return KartuBagian(
      judul: 'Perubahan Belum Berlaku',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_pending > 0)
            Text('$_pending perubahan $_diHp',
                style: const TextStyle(fontSize: 15, height: 1.4)),
          for (final o in _ditolak)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline, size: 20, color: kkMerah),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('${o['label'] ?? 'Perubahan'} ditolak: ${o['pesan'] ?? '-'}',
                        style: const TextStyle(fontSize: 15, height: 1.4)),
                  ),
                  TextButton(
                    onPressed: () => _buang(o['kunci'].toString()),
                    child: kkTautan('Buang'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  @override
  void dispose() {
    _keluarga.dispose();
    super.dispose();
  }

  Future<void> _muat({bool diam = false}) async {
    if (!diam) {
      setState(() {
        _memuat = true;
        _galat = null;
      });
    }
    unawaited(_muatAntrean());
    try {
      final d = await KeluargaAkunApi.detail(widget.keluargaId);
      if (!mounted) return;
      final ibu = d['ibu'] is Map ? Map<String, dynamic>.from(d['ibu']) : null;
      final anak = ((d['anak'] as List?) ?? [])
          .map((e) => IsianAnak.fromApi(Map<String, dynamic>.from(e as Map)))
          .where((a) => !a.diarsipkan)
          .toList();
      setState(() {
        _nama = (ibu?['nama'] ?? '').toString();
        _nik = (ibu?['nik'] ?? '').toString();
        _hp = (ibu?['no_hp'] ?? '').toString();
        _anak = anak;
        if (!diam) _keluarga.isiDari(d);
      });
    } catch (e) {
      if (!mounted) return;
      if (diam) {
        kkSnack(context, kkPesanError(e));
      } else {
        setState(() => _galat = kkPesanError(e));
      }
    } finally {
      if (mounted && !diam) setState(() => _memuat = false);
    }
  }

  Future<void> _simpanProfil() async {
    FocusScope.of(context).unfocus();
    if (!_key.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      final terkirim = await KeluargaAkunApi.ubahProfil(widget.keluargaId, _keluarga.toJson());
      if (!mounted) return;
      kkSnack(context, terkirim ? 'Data keluarga berhasil disimpan' : 'Data keluarga $_diHp');
      await _muatAntrean();
    } catch (e) {
      if (mounted) kkSnack(context, kkPesanError(e));
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Future<void> _tambahAnak() async {
    final a = await bukaFormAnak(context);
    if (a == null || !mounted) return;
    try {
      final terkirim = await KeluargaAkunApi.tambahAnak(widget.keluargaId, a);
      if (!mounted) return;
      kkSnack(context, terkirim ? 'Data anak berhasil ditambahkan' : 'Data anak baru $_diHp');
      await _muat(diam: true);
    } catch (e) {
      if (mounted) kkSnack(context, kkPesanError(e));
    }
  }

  Future<void> _ubahAnak(IsianAnak awal) async {
    final a = await bukaFormAnak(context, awal: awal);
    if (a == null || !mounted) return;
    try {
      final terkirim = await KeluargaAkunApi.ubahAnak(widget.keluargaId, a);
      if (!mounted) return;
      kkSnack(context, terkirim ? 'Data anak berhasil diubah' : 'Perubahan data anak $_diHp');
      await _muat(diam: true);
    } catch (e) {
      if (mounted) kkSnack(context, kkPesanError(e));
    }
  }

  Widget _isi() {
    if (_memuat) {
      return const Center(child: CircularProgressIndicator(color: kkHijau));
    }
    if (_galat != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              kkKartuPesan(_galat!),
              const SizedBox(height: 12),
              TextButton(onPressed: _muat, child: kkTautan('Coba lagi')),
            ],
          ),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        children: [
          if (_pending > 0 || _ditolak.isNotEmpty) _kartuAntrean(),
          KartuBagian(
            judul: 'Data Akun',
            sub: 'Data akun tidak dapat diubah dari menu ini.',
            child: Column(
              children: [
                kkInfo('Nama', _nama),
                kkInfo('NIK', _nik),
                kkInfo('No. HP', formatNoHp(_hp)),
              ],
            ),
          ),
          Form(
            key: _key,
            child: FormDataKeluarga(isian: _keluarga, nikIbu: _nik),
          ),
          KartuBagian(
            judul: 'Data Anak',
            kanan: '${_anak.length} anak',
            child: Column(
              children: [
                for (final a in _anak) BarisAnak(anak: a, onUbah: () => _ubahAnak(a)),
                const SizedBox(height: 4),
                kkTombolGaris('Tambah Anak', ikon: Icons.add, onPressed: _tambahAnak),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final siap = !_memuat && _galat == null;
    return Scaffold(
      backgroundColor: kkLatar,
      appBar: kkAppBar('Edit Data Keluarga'),
      body: _isi(),
      bottomNavigationBar: siap
          ? BarAksi(
              labelKiri: 'Kembali',
              labelKanan: 'Simpan',
              memuat: _menyimpan,
              onKiri: () => Navigator.pop(context),
              onKanan: _simpanProfil,
            )
          : null,
    );
  }
}
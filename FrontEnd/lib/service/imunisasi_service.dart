import 'dart:convert';

import 'package:dio/dio.dart';

import '../core/config/api_client.dart';
import '../core/lokal/cache_lokal.dart';
import '../features/Bidan/pendataan/lokal/foto_lokal.dart';
import '../core/lokal/local_database.dart';

// ============================================================================
// MODEL IMUNISASI
//
// Jadwal imunisasi (master Kemenkes) berlaku untuk semua anak. Jadwal per anak
// dihitung server dari tanggal lahir + riwayat, lengkap dengan status:
//   sudah · jatuh_tempo · terlambat · belum_waktunya · menunggu · terlewat
// ============================================================================

String _s(dynamic v) => v == null ? '' : v.toString();
int _i(dynamic v) => v is int ? v : int.tryParse(_s(v)) ?? 0;
int? _iN(dynamic v) => v == null ? null : int.tryParse(_s(v));
bool _b(dynamic v) => v == true || _s(v) == 'true';
Map<String, dynamic> _m(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
List<Map<String, dynamic>> _l(dynamic v) => v is List
    ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : <Map<String, dynamic>>[];

DateTime? _tgl(dynamic v) {
  final t = _s(v);
  if (t.length < 10) return null;
  return DateTime.tryParse(t.substring(0, 10));
}

String _tglApi(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Tanggal untuk dikirim ke server (YYYY-MM-DD).
String tanggalApiImunisasi(DateTime d) => _tglApi(d);

/// Status riwayat imunisasi anak sebelum dilayani posyandu.
class StatusRiwayatImunisasi {
  static const belumDitanya = 'belum_ditanya';
  static const belumPernah = 'belum_pernah';
  static const dilaporkan = 'dilaporkan';
  static const perluDitanyakan = 'perlu_ditanyakan';
  static const dikonfirmasi = 'dikonfirmasi';

  static String label(String s) {
    switch (s) {
      case dikonfirmasi:
        return 'Sudah dicatat bidan';
      case belumPernah:
      case dilaporkan:
      case perluDitanyakan:
        return 'Akan dicatat bidan saat kunjungan pertama';
    }
    return 'Akan dicatat bidan saat kunjungan pertama';
  }
}

/// Kondisi anak sebelum imunisasi di posyandu.
class KondisiImunisasi {
  static const sehat = 'sehat';
  static const demamRingan = 'demam_ringan';
  static const sakit = 'sakit';

  static String label(String s) {
    switch (s) {
      case sehat:
        return 'Sehat';
      case demamRingan:
        return 'Demam ringan';
      case sakit:
        return 'Sakit';
    }
    return s;
  }
}

/// Status dosis imunisasi pada jadwal anak.
class StatusImunisasi {
  static const sudah = 'sudah';
  static const jatuhTempo = 'jatuh_tempo';
  static const terlambat = 'terlambat';
  static const belumWaktunya = 'belum_waktunya';
  static const menunggu = 'menunggu';
  static const terlewat = 'terlewat';
}

/// Ringkasan data anak untuk daftar pilihan (orang tua dan kader).
class AnakRingkas {
  final String id;
  final String nama;
  final String tanggalLahir;

  const AnakRingkas({required this.id, required this.nama, required this.tanggalLahir});

  factory AnakRingkas.fromJson(Map<String, dynamic> j) => AnakRingkas(
        id: '${j['id']}',
        nama: '${j['nama'] ?? '-'}',
        tanggalLahir: '${j['tanggal_lahir'] ?? ''}',
      );

  String get usia {
    final lahir = _tgl(tanggalLahir);
    if (lahir == null) return '-';
    return usiaDariLahir(lahir, DateTime.now());
  }
}

DateTime _tambahBulan(DateTime d, int n) {
  final total = d.month - 1 + n;
  final y = d.year + total ~/ 12;
  final m = total % 12 + 1;
  final akhir = DateTime.utc(y, m + 1, 0).day;
  return DateTime.utc(y, m, d.day > akhir ? akhir : d.day);
}

/// Usia detail: "27 hari", "1 bulan 3 hari", "1 tahun 2 bulan", "2 tahun".
String usiaDariLahir(DateTime lahir, DateTime pada) {
  final a = DateTime.utc(lahir.year, lahir.month, lahir.day);
  final b = DateTime.utc(pada.year, pada.month, pada.day);
  if (b.isBefore(a)) return '0 hari';

  var bulan = (b.year - a.year) * 12 + b.month - a.month;
  if (_tambahBulan(a, bulan).isAfter(b)) bulan--;
  final hari = b.difference(_tambahBulan(a, bulan)).inDays;
  final tahun = bulan ~/ 12;
  final sisa = bulan % 12;

  if (bulan == 0) return '$hari hari';
  if (tahun == 0) return hari == 0 ? '$bulan bulan' : '$bulan bulan $hari hari';
  return sisa == 0 ? '$tahun tahun' : '$tahun tahun $sisa bulan';
}

class JenisImunisasiInfo {
  final String id;
  final String kode;
  final String nama;
  final String penyakit;
  final String caraPemberian;
  final bool khususDaerah;

  const JenisImunisasiInfo({
    required this.id,
    required this.kode,
    required this.nama,
    required this.penyakit,
    required this.caraPemberian,
    required this.khususDaerah,
  });

  factory JenisImunisasiInfo.fromJson(Map<String, dynamic> j) => JenisImunisasiInfo(
        id: _s(j['id']),
        kode: _s(j['kode']),
        nama: _s(j['nama']).isEmpty ? '-' : _s(j['nama']),
        penyakit: _s(j['penyakit']),
        caraPemberian: _s(j['cara_pemberian']),
        khususDaerah: _b(j['khusus_daerah']),
      );
}

/// Satu dosis pada jadwal imunisasi master.
class JadwalImunisasi {
  final String id;
  final JenisImunisasiInfo jenis;
  final int dosisKe;
  final int jumlahDosis;
  final String kelompok; // dasar | lanjutan
  final int usiaMinBulan;
  final int usiaIdealBulan;
  final int? usiaMaksBulan;
  final int? jarakMinimalHari;
  final String keterangan;
  final String labelUsia;

  const JadwalImunisasi({
    required this.id,
    required this.jenis,
    required this.dosisKe,
    required this.jumlahDosis,
    required this.kelompok,
    required this.usiaMinBulan,
    required this.usiaIdealBulan,
    required this.usiaMaksBulan,
    required this.jarakMinimalHari,
    required this.keterangan,
    required this.labelUsia,
  });

  factory JadwalImunisasi.fromJson(Map<String, dynamic> j) => JadwalImunisasi(
        id: _s(j['id']),
        jenis: JenisImunisasiInfo.fromJson(_m(j['jenis_imunisasi'])),
        dosisKe: _i(j['dosis_ke']),
        jumlahDosis: _i(j['jumlah_dosis']),
        kelompok: _s(j['kelompok']),
        usiaMinBulan: _i(j['usia_min_bulan']),
        usiaIdealBulan: _i(j['usia_ideal_bulan']),
        usiaMaksBulan: _iN(j['usia_maks_bulan']),
        jarakMinimalHari: _iN(j['jarak_minimal_hari']),
        keterangan: _s(j['keterangan']),
        labelUsia: _s(j['label_usia']),
      );

  bool get lanjutan => kelompok == 'lanjutan';

  /// "Polio Tetes (OPV) · Dosis 2" atau tanpa dosis bila hanya satu dosis.
  String get namaDosis => jumlahDosis > 1 ? '${jenis.nama} · Dosis $dosisKe' : jenis.nama;

  String get kunci => '${jenis.id}|$dosisKe';
}

class RiwayatImunisasi {
  final String id;
  final JenisImunisasiInfo jenis;
  final int dosisKe;
  final DateTime? tanggal;
  final int usiaBulan;
  final String usiaTeks;
  final String tempat;
  final String kondisiAnak;
  final String catatan;
  final String namaPemberi;
  final bool dariPosyandu;
  final String sumber; // posyandu | luar | laporan_ortu
  final String statusKonfirmasi; // dikonfirmasi | menunggu
  final String nomorBatch;
  final String pemberiLuar;
  final String fotoBukti;
  final String reaksiKipi;
  final DateTime? kipiDilaporkanPada;
  final String kipiTindakLanjut;

  const RiwayatImunisasi({
    required this.id,
    required this.jenis,
    required this.dosisKe,
    required this.tanggal,
    required this.usiaBulan,
    required this.usiaTeks,
    required this.tempat,
    required this.kondisiAnak,
    required this.catatan,
    required this.namaPemberi,
    required this.dariPosyandu,
    this.sumber = 'posyandu',
    this.statusKonfirmasi = 'dikonfirmasi',
    this.nomorBatch = '',
    this.pemberiLuar = '',
    this.fotoBukti = '',
    this.reaksiKipi = '',
    this.kipiDilaporkanPada,
    this.kipiTindakLanjut = '',
  });

  factory RiwayatImunisasi.fromJson(Map<String, dynamic> j) => RiwayatImunisasi(
        id: _s(j['id']),
        jenis: JenisImunisasiInfo.fromJson(_m(j['jenis_imunisasi'])),
        dosisKe: _i(j['dosis_ke']),
        tanggal: _tgl(j['tanggal_pemberian']),
        usiaBulan: _i(j['usia_bulan']),
        usiaTeks: _s(j['usia_teks']),
        tempat: _s(j['tempat']),
        kondisiAnak: _s(j['kondisi_anak']),
        catatan: _s(j['catatan']),
        namaPemberi: _s(j['nama_pemberi']),
        dariPosyandu: _b(j['dari_posyandu']),
        sumber: _s(j['sumber']).isEmpty ? (_b(j['dari_posyandu']) ? 'posyandu' : 'luar') : _s(j['sumber']),
        statusKonfirmasi: _s(j['status_konfirmasi']).isEmpty ? 'dikonfirmasi' : _s(j['status_konfirmasi']),
        nomorBatch: _s(j['nomor_batch']),
        pemberiLuar: _s(j['pemberi_luar']),
        fotoBukti: _s(j['foto_bukti']),
        reaksiKipi: _s(j['reaksi_kipi']),
        kipiDilaporkanPada: DateTime.tryParse(_s(j['kipi_dilaporkan_pada']))?.toLocal(),
        kipiTindakLanjut: _s(j['kipi_tindak_lanjut']),
      );

  bool get menungguKonfirmasi => statusKonfirmasi == 'menunggu';
  bool get dariLuar => sumber != 'posyandu';

  String get labelSumber {
    switch (sumber) {
      case 'laporan_ortu':
        return menungguKonfirmasi ? 'Laporan orang tua (menunggu konfirmasi)' : 'Laporan orang tua';
      case 'luar':
        return 'Di luar posyandu';
    }
    return 'Posyandu';
  }

  /// Nama imunisasi lengkap dengan dosis, mis. "Polio Tetes (OPV) · Dosis 1".
  String get namaDosis => '${jenis.nama} · Dosis $dosisKe';
}

/// Satu dosis pada jadwal imunisasi anak, lengkap dengan status.
class JadwalImunisasiAnak {
  final JadwalImunisasi jadwal;
  final DateTime? tanggalJadwal;
  final String status;
  final String labelStatus;
  final bool opsional;
  final RiwayatImunisasi? riwayat;

  /// Tanggal posyandu tempat dosis ini diberikan (null bila jadwal belum dibuat).
  final DateTime? tanggalPosyandu;
  final bool menungguJadwal;
  final String perkiraanBulan;
  final String labelPosyandu;
  final bool susulan;
  final bool keFaskes;

  const JadwalImunisasiAnak({
    required this.jadwal,
    required this.tanggalJadwal,
    required this.status,
    required this.labelStatus,
    required this.opsional,
    required this.riwayat,
    this.tanggalPosyandu,
    this.menungguJadwal = false,
    this.perkiraanBulan = '',
    this.labelPosyandu = '',
    this.susulan = false,
    this.keFaskes = false,
  });

  factory JadwalImunisasiAnak.fromJson(Map<String, dynamic> j) => JadwalImunisasiAnak(
        jadwal: JadwalImunisasi.fromJson(j),
        tanggalJadwal: _tgl(j['tanggal_jadwal']),
        status: _s(j['status']),
        labelStatus: _s(j['label_status']),
        opsional: _b(j['opsional']),
        riwayat: j['riwayat'] is Map ? RiwayatImunisasi.fromJson(_m(j['riwayat'])) : null,
        tanggalPosyandu: _tgl(j['tanggal_posyandu']),
        menungguJadwal: _b(j['menunggu_jadwal']),
        perkiraanBulan: _s(j['perkiraan_bulan']),
        labelPosyandu: _s(j['label_posyandu']),
        susulan: _b(j['susulan']),
        keFaskes: _b(j['ke_faskes']),
      );

  /// Teks jadwal untuk ditampilkan: tanggal posyandu, bukan tanggal ideal.
  String get teksJadwal {
    if (labelPosyandu.isNotEmpty) return labelPosyandu;
    if (menungguJadwal && perkiraanBulan.isNotEmpty) {
      return 'Menunggu jadwal posyandu (sekitar $perkiraanBulan)';
    }
    return labelStatus;
  }

  bool get sudah => status == StatusImunisasi.sudah;

  /// Boleh diberikan hari ini (sesuai usia dan urutan dosis).
  bool get bisaDiberikan =>
      status == StatusImunisasi.jatuhTempo || status == StatusImunisasi.terlambat;
}

class SuplemenRiwayat {
  final String id;
  final String nama;
  final String dosis;
  final int jumlah;
  final String satuan;
  final String keterangan;
  final DateTime? tanggal;
  final String usiaTeks;
  final String catatan;
  final String namaPemberi;

  const SuplemenRiwayat({
    required this.id,
    required this.nama,
    required this.dosis,
    required this.jumlah,
    required this.satuan,
    required this.keterangan,
    required this.tanggal,
    required this.usiaTeks,
    required this.catatan,
    required this.namaPemberi,
  });

  factory SuplemenRiwayat.fromJson(Map<String, dynamic> j) => SuplemenRiwayat(
        id: _s(j['id']),
        nama: namaSuplemen(_s(j['nama'])),
        dosis: _s(j['dosis']),
        jumlah: _i(j['jumlah']),
        satuan: _s(j['satuan']),
        keterangan: _s(j['keterangan']),
        tanggal: _tgl(j['tanggal']),
        usiaTeks: _s(j['usia_teks']),
        catatan: _s(j['catatan']),
        namaPemberi: _s(j['nama_pemberi']),
      );

  String get ringkasDosis {
    if (keterangan.isNotEmpty) return keterangan;
    final b = <String>[
      if (dosis.isNotEmpty) dosis,
      if (jumlah > 0) '$jumlah $satuan'.trim(),
    ];
    return b.join(' · ');
  }
}

/// Nama suplemen dari data lama (kode) menjadi nama yang mudah dibaca.
String namaSuplemen(String jenis) {
  switch (jenis) {
    case 'vitamin_a':
      return 'Vitamin A';
    case 'obat_cacing':
      return 'Obat Cacing';
    case 'pmt':
      return 'PMT';
  }
  return jenis.isEmpty ? '-' : jenis;
}

class RingkasanImunisasi {
  final int totalDosis;
  final int sudah;
  final int jatuhTempo;
  final int terlambat;
  final int terlewat;
  final int persen;
  final bool dasarLengkap;
  final bool lanjutanLengkap;

  const RingkasanImunisasi({
    required this.totalDosis,
    required this.sudah,
    required this.jatuhTempo,
    required this.terlambat,
    required this.terlewat,
    required this.persen,
    required this.dasarLengkap,
    required this.lanjutanLengkap,
  });

  factory RingkasanImunisasi.fromJson(Map<String, dynamic> j) => RingkasanImunisasi(
        totalDosis: _i(j['total_dosis']),
        sudah: _i(j['sudah']),
        jatuhTempo: _i(j['jatuh_tempo']),
        terlambat: _i(j['terlambat']),
        terlewat: _i(j['terlewat']),
        persen: _i(j['persen']),
        dasarLengkap: _b(j['dasar_lengkap']),
        lanjutanLengkap: _b(j['lanjutan_lengkap']),
      );
}

class AnakImunisasiInfo {
  final String id;
  final String nama;
  final String jenisKelamin;
  final DateTime? tanggalLahir;
  final int usiaBulan;
  final String usiaTeks;
  final String statusRiwayatImunisasi;
  final int menungguKonfirmasi;

  const AnakImunisasiInfo({
    required this.id,
    required this.nama,
    required this.jenisKelamin,
    required this.tanggalLahir,
    required this.usiaBulan,
    required this.usiaTeks,
    this.statusRiwayatImunisasi = StatusRiwayatImunisasi.belumDitanya,
    this.menungguKonfirmasi = 0,
  });

  factory AnakImunisasiInfo.fromJson(Map<String, dynamic> j) => AnakImunisasiInfo(
        id: _s(j['id']),
        nama: _s(j['nama']),
        jenisKelamin: _s(j['jenis_kelamin']),
        tanggalLahir: _tgl(j['tanggal_lahir']),
        usiaBulan: _i(j['usia_bulan']),
        usiaTeks: _s(j['usia_teks']),
        statusRiwayatImunisasi: _s(j['status_riwayat_imunisasi']).isEmpty
            ? StatusRiwayatImunisasi.belumDitanya
            : _s(j['status_riwayat_imunisasi']),
        menungguKonfirmasi: _i(j['menunggu_konfirmasi']),
      );

  bool get riwayatDikonfirmasi => statusRiwayatImunisasi == StatusRiwayatImunisasi.dikonfirmasi;
}

/// Kartu imunisasi anak: jadwal + status, riwayat imunisasi, riwayat suplemen.
/// Imunisasi di luar jadwal program (mis. Rotavirus, PCV, Influenza), dicatat bidan.
/// Hanya riwayat: tidak memengaruhi jadwal imunisasi program.
class ImunisasiMandiri {
  final String id;
  final String namaImunisasi;
  final int dosisKe;
  final DateTime? tanggal;
  final String usiaTeks;
  final String tempat;
  final String fotoBukti;

  const ImunisasiMandiri({
    required this.id,
    required this.namaImunisasi,
    required this.dosisKe,
    required this.tanggal,
    required this.usiaTeks,
    required this.tempat,
    required this.fotoBukti,
  });

  String get namaDosis => '$namaImunisasi dosis $dosisKe';

  factory ImunisasiMandiri.fromJson(Map<String, dynamic> j) => ImunisasiMandiri(
        id: _s(j['id']),
        namaImunisasi: _s(j['nama_imunisasi']),
        dosisKe: _i(j['dosis_ke']),
        tanggal: _tgl(j['tanggal_pemberian']),
        usiaTeks: _s(j['usia_teks']),
        tempat: _s(j['tempat']),
        fotoBukti: _s(j['foto_bukti']),
      );
}

class KartuImunisasi {
  final AnakImunisasiInfo anak;
  final RingkasanImunisasi ringkasan;
  final List<JadwalImunisasiAnak> jadwal;
  final List<RiwayatImunisasi> riwayat;
  final List<SuplemenRiwayat> suplemen;
  final List<ImunisasiMandiri> imunisasiMandiri;

  const KartuImunisasi({
    required this.anak,
    required this.ringkasan,
    required this.jadwal,
    required this.riwayat,
    required this.suplemen,
    this.imunisasiMandiri = const [],
  });

  factory KartuImunisasi.fromJson(Map<String, dynamic> j) => KartuImunisasi(
        anak: AnakImunisasiInfo.fromJson(_m(j['anak'])),
        ringkasan: RingkasanImunisasi.fromJson(_m(j['ringkasan'])),
        jadwal: _l(j['jadwal']).map(JadwalImunisasiAnak.fromJson).toList(),
        riwayat: _l(j['riwayat']).map(RiwayatImunisasi.fromJson).toList(),
        suplemen: _l(j['suplemen']).map(SuplemenRiwayat.fromJson).toList(),
        imunisasiMandiri: _l(j['imunisasi_mandiri']).map(ImunisasiMandiri.fromJson).toList(),
      );

  /// Dosis yang boleh diberikan hari ini.
  List<JadwalImunisasiAnak> get dianjurkan => jadwal.where((e) => e.bisaDiberikan).toList();
}

class StatistikJenisImunisasi {
  final JenisImunisasiInfo jenis;
  final int jumlahDosis;
  final int jumlahAnak;
  final int dosisPerAnak;

  const StatistikJenisImunisasi({
    required this.jenis,
    required this.jumlahDosis,
    required this.jumlahAnak,
    required this.dosisPerAnak,
  });

  factory StatistikJenisImunisasi.fromJson(Map<String, dynamic> j) => StatistikJenisImunisasi(
        jenis: JenisImunisasiInfo.fromJson(_m(j['jenis_imunisasi'])),
        jumlahDosis: _i(j['jumlah_dosis']),
        jumlahAnak: _i(j['jumlah_anak']),
        dosisPerAnak: _i(j['dosis_per_anak']),
      );
}

class StatistikImunisasi {
  final String posyandu;
  final int jumlahAnak;
  final int totalDiberikan;
  final int totalAnakDiimunisasi;
  final int anakJatuhTempo;
  final int anakTerlambat;
  final int anakDasarLengkap;
  final int anakUsia12Bulan;
  final List<StatistikJenisImunisasi> jenis;

  const StatistikImunisasi({
    required this.posyandu,
    required this.jumlahAnak,
    required this.totalDiberikan,
    required this.totalAnakDiimunisasi,
    required this.anakJatuhTempo,
    required this.anakTerlambat,
    required this.anakDasarLengkap,
    required this.anakUsia12Bulan,
    required this.jenis,
  });

  factory StatistikImunisasi.fromJson(Map<String, dynamic> j) => StatistikImunisasi(
        posyandu: _s(j['posyandu']),
        jumlahAnak: _i(j['jumlah_anak']),
        totalDiberikan: _i(j['total_diberikan']),
        totalAnakDiimunisasi: _i(j['total_anak_diimunisasi']),
        anakJatuhTempo: _i(j['anak_jatuh_tempo']),
        anakTerlambat: _i(j['anak_terlambat']),
        anakDasarLengkap: _i(j['anak_dasar_lengkap']),
        anakUsia12Bulan: _i(j['anak_usia_12_bulan']),
        jenis: _l(j['jenis']).map(StatistikJenisImunisasi.fromJson).toList(),
      );

  /// Persentase Imunisasi Dasar Lengkap pada anak usia >= 12 bulan.
  int get persenIdl => anakUsia12Bulan == 0 ? 0 : (anakDasarLengkap * 100 ~/ anakUsia12Bulan);
}

// ============================================================================
// SERVICE
// ============================================================================

class ImunisasiService {
  String _pesanError(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['error'] != null) return data['error'].toString();
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Server tidak merespons. Periksa koneksi Anda.';
      default:
        // Server menjawab tetapi tanpa pesan JSON (mis. 404/500): tampilkan kodenya.
        final kode = e.response?.statusCode;
        if (kode != null) return 'Terjadi kesalahan server (kode $kode). Coba lagi.';
        return 'Tidak dapat terhubung ke server';
    }
  }

  dynamic _data(dynamic root) => (root is Map && root.containsKey('data')) ? root['data'] : root;

  List<AnakRingkas> _parseAnak(dynamic list) => _l(list).map(AnakRingkas.fromJson).toList();

  // ---------------------------------------------------------------- anak

  static const _kunciAnakSaya = '/keluarga/saya';

  /// Orang tua: daftar anak pada keluarganya sendiri. Salinannya disimpan di HP
  /// per akun agar imunisasi tetap dapat dilihat saat offline.
  Future<List<AnakRingkas>> anakSaya() async {
    try {
      final data = await CacheLokal.ambil(_kunciAnakSaya, () async {
        final res = await ApiClient.dio.get(_kunciAnakSaya);
        return _data(res.data);
      });
      return _parseAnak(data is Map ? data['anak'] : null);
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  static bool _sedangMenyimpanOrangTua = false;

  /// Dipanggil dari beranda orang tua: simpan daftar anak, kartu imunisasi
  /// setiap anak, jadwal imunisasi, dan foto bukti di HP agar imunisasi dapat
  /// dilihat saat offline tanpa perlu dibuka lebih dulu. Diulang paling cepat
  /// tiap 10 menit supaya data baru ikut tersimpan.
  Future<void> simpanOrangTuaUntukOffline() async {
    const tugas = 'imunisasi_orangtua';
    if (_sedangMenyimpanOrangTua) return;
    if (!await CacheLokal.perluJalan(tugas, const Duration(minutes: 10))) return;
    _sedangMenyimpanOrangTua = true;
    try {
      final res = await ApiClient.dio.get(_kunciAnakSaya);
      final data = _data(res.data);
      await CacheLokal.simpan(_kunciAnakSaya, data);
      await jadwalMaster();
      for (final a in _parseAnak(data is Map ? data['anak'] : null)) {
        if (a.id.isEmpty) continue;
        try {
          final k = await ApiClient.dio.get('/imunisasi/anak/${a.id}');
          final kartu = _m(_data(k.data));
          await _simpanKartuLokal(a.id, kartu);
          for (final foto in CacheLokal.cariFoto(kartu)) {
            if (await CacheLokal.adaFoto(foto)) continue;
            try {
              await ambilBukti(foto);
            } on Exception {
              // foto gagal: dicoba lagi pada penyimpanan berikutnya
            }
          }
        } on DioException catch (e) {
          if (e.response == null) return; // offline: dicoba lagi lain kali
        }
      }
      await CacheLokal.tandaiJalan(tugas);
    } on Exception {
      // offline / gagal: dicoba lagi saat beranda dibuka berikutnya
    } finally {
      _sedangMenyimpanOrangTua = false;
    }
  }

  /// Kader: cari anak berdasarkan nama atau NIK (hanya posyandu kader).
  /// Saat offline, dicari dari data anak di HP (hasil sinkron).
  Future<List<AnakRingkas>> cariAnak(String kata) async {
    try {
      final res = await ApiClient.dio.get('/kader/anak', queryParameters: {'cari': kata});
      return _parseAnak(_data(res.data));
    } on DioException catch (e) {
      if (e.response == null) {
        try {
          final rows = await LocalDatabase.instance.cariAnakLokal(kata);
          return rows
              .map((a) => AnakRingkas.fromJson({'id': a.id, 'nama': a.nama, 'tanggal_lahir': a.tanggalLahir}))
              .toList();
        } catch (_) {}
      }
      throw Exception(_pesanError(e));
    }
  }

  // ---------------------------------------------------------------- jadwal & kartu

  static const _kunciMaster = 'jadwal_imunisasi_master';

  /// Jadwal imunisasi rutin (master, sama untuk semua anak). Salinannya disimpan
  /// di HP agar riwayat imunisasi awal dapat dicatat saat offline.
  Future<List<JadwalImunisasi>> jadwalMaster() async {
    try {
      final res = await ApiClient.dio.get('/imunisasi/jadwal');
      final list = _l(_data(res.data));
      try {
        await LocalDatabase.instance.simpanInfo(_kunciMaster, jsonEncode(list));
      } catch (_) {}
      return list.map(JadwalImunisasi.fromJson).toList();
    } on DioException catch (e) {
      if (e.response == null) {
        try {
          final s = await LocalDatabase.instance.bacaInfo(_kunciMaster);
          if (s != null && s.isNotEmpty) {
            return _l(jsonDecode(s)).map(JadwalImunisasi.fromJson).toList();
          }
        } catch (_) {}
      }
      throw Exception(_pesanError(e));
    }
  }

  /// Kartu imunisasi anak: jadwal dengan status, riwayat imunisasi, dan suplemen.
  /// Setiap kartu yang berhasil diambil disimpan di HP; bila server tidak dapat
  /// dihubungi, salinan di HP dipakai (agar imunisasi dapat dicatat offline).
  Future<KartuImunisasi> kartuAnak(String anakId) async {
    try {
      final res = await ApiClient.dio.get('/imunisasi/anak/$anakId');
      final data = _m(_data(res.data));
      await _simpanKartuLokal(anakId, data);
      return KartuImunisasi.fromJson(data);
    } on DioException catch (e) {
      if (e.response == null) {
        final lokal = await kartuAnakLokal(anakId);
        if (lokal != null) return lokal;
      }
      throw Exception(_pesanError(e));
    }
  }

  Future<void> _simpanKartuLokal(String anakId, Map<String, dynamic> data) async {
    try {
      await LocalDatabase.instance
          .simpanInfo(LocalDatabase.kunciKartuImunisasi(anakId), jsonEncode(data));
    } catch (_) {
      // Gagal menyimpan salinan tidak menggagalkan tampilan online.
    }
  }

  /// Kartu imunisasi dari HP (salinan terakhir saat online); null bila belum ada.
  /// Riwayat imunisasi awal yang dicatat di HP dan belum terkirim ikut ditandai
  /// "sudah" agar dosis tersebut tidak diberikan dua kali.
  Future<KartuImunisasi?> kartuAnakLokal(String anakId) async {
    try {
      final db = LocalDatabase.instance;
      final s = await db.bacaInfo(LocalDatabase.kunciKartuImunisasi(anakId));
      if (s == null || s.isEmpty) return null;
      final data = _m(jsonDecode(s));
      final r = await db.riwayatAwalUntuk(anakId);
      if (r != null && r.statusData == StatusLokal.pending) {
        _timpaRiwayatAwal(data, _m(jsonDecode(r.isiJson)));
      }
      return KartuImunisasi.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  /// Tandai dosis riwayat awal (isian HP) sebagai "sudah" pada kartu.
  static void _timpaRiwayatAwal(Map<String, dynamic> kartu, Map<String, dynamic> isi) {
    final items = _l(isi['items']);
    if (items.isEmpty) return;
    final jadwal = _l(kartu['jadwal']);
    final riwayat = _l(kartu['riwayat']);
    for (final x in items) {
      final jid = _s(x['jenis_imunisasi_id']);
      final dosis = _i(x['dosis_ke']);
      for (final j in jadwal) {
        final jenis = _m(j['jenis_imunisasi']);
        if (_s(jenis['id']) != jid || _i(j['dosis_ke']) != dosis) continue;
        final rw = <String, dynamic>{
          'id': 'lokal-$jid-$dosis',
          'jenis_imunisasi': jenis,
          'dosis_ke': dosis,
          'tanggal_pemberian': x['tanggal_pemberian'],
          'tempat': x['tempat'],
          'sumber': 'luar',
          'status_konfirmasi': 'dikonfirmasi',
        };
        j['status'] = StatusImunisasi.sudah;
        j['label_status'] = 'Sudah (menunggu sinkron)';
        j['riwayat'] = rw;
        riwayat.add(rw);
      }
    }
    kartu['jadwal'] = jadwal;
    kartu['riwayat'] = riwayat;
  }

  // ---------------------------------------------------------------- foto bukti

  /// Unggah foto bukti imunisasi; mengembalikan nama file di server.
  ///
  /// [bolehLokal] true (pencatatan bidan offline-first): bila server tidak dapat
  /// dihubungi, foto disimpan di HP dan dikembalikan nama "lokal:..."; foto
  /// diunggah otomatis saat sinkron (lihat [FotoLokal]).
  Future<String> unggahBukti(String path, {bool bolehLokal = false}) async {
    try {
      final nama = path.split(RegExp(r'[\\/]')).last;
      final form = FormData.fromMap({'file': await MultipartFile.fromFile(path, filename: nama)});
      final res = await ApiClient.dio.post('/imunisasi/bukti', data: form);
      return _s(_m(_data(res.data))['nama']);
    } on DioException catch (e) {
      if (bolehLokal && e.response == null) return FotoLokal.simpan(path);
      throw Exception(_pesanError(e));
    }
  }

  /// Ambil foto bukti (byte gambar) agar dapat ditampilkan dengan sesi login.
  /// Foto yang masih tersimpan di HP (belum terunggah) dibaca dari HP.
  Future<List<int>> ambilBukti(String nama) async {
    if (FotoLokal.adalah(nama)) {
      final f = await FotoLokal.file(nama);
      return f == null ? <int>[] : await f.readAsBytes();
    }
    try {
      final res = await ApiClient.dio.get<List<int>>(
        '/imunisasi/bukti/$nama',
        options: Options(responseType: ResponseType.bytes),
      );
      final b = res.data ?? <int>[];
      // Salinan di HP agar foto tetap dapat dilihat saat offline.
      await CacheLokal.simpanFoto(nama, b);
      return b;
    } on DioException catch (e) {
      if (e.response == null) {
        final simpan = await CacheLokal.bacaFoto(nama);
        if (simpan != null) return simpan;
      }
      throw Exception(_pesanError(e));
    }
  }

  // ---------------------------------------------------------------- orang tua

  /// Orang tua melaporkan reaksi anak setelah imunisasi (diteruskan ke bidan).
  Future<void> laporKipi(String riwayatId, String reaksi) async {
    try {
      await ApiClient.dio.post('/imunisasi/riwayat/$riwayatId/kipi', data: {'reaksi': reaksi});
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  // ---------------------------------------------------------------- bidan

  /// Catat imunisasi yang diberikan di luar posyandu (berdasarkan keterangan orang tua).
  Future<void> catatRiwayat({
    required String anakId,
    required String jenisImunisasiId,
    required int dosisKe,
    required DateTime tanggal,
    String tempat = '',
    String nomorBatch = '',
    String pemberiLuar = '',
    String fotoBukti = '',
    String kondisiAnak = '',
    String catatan = '',
  }) async {
    try {
      await ApiClient.dio.post('/bidan/imunisasi/riwayat', data: {
        'anak_id': anakId,
        'jenis_imunisasi_id': jenisImunisasiId,
        'dosis_ke': dosisKe,
        'tanggal_pemberian': _tglApi(tanggal),
        'tempat': tempat,
        'nomor_batch': nomorBatch,
        'pemberi_luar': pemberiLuar,
        'foto_bukti': fotoBukti,
        'kondisi_anak': kondisiAnak,
        'catatan': catatan,
      });
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  /// Benarkan laporan imunisasi orang tua; [tanggal] diisi bila tanggal perlu diperbaiki.
  Future<void> konfirmasiRiwayat(
    String riwayatId, {
    DateTime? tanggal,
    String tempat = '',
    String nomorBatch = '',
  }) async {
    try {
      await ApiClient.dio.put('/bidan/imunisasi/riwayat/$riwayatId/konfirmasi', data: {
        'tanggal_pemberian': tanggal == null ? '' : _tglApi(tanggal),
        'tempat': tempat,
        'nomor_batch': nomorBatch,
      });
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  /// Bidan mencatat riwayat imunisasi anak sebelum posyandu (kunjungan pertama).
  /// [status]: 'sudah' | 'belum_pernah'.
  /// [items]: imunisasi program yang dicentang {jenis_imunisasi_id, dosis_ke, tanggal_pemberian, tempat, foto_bukti}.
  /// [mandiri]: imunisasi di luar program {nama_imunisasi, dosis_ke, tanggal_pemberian, tempat, foto_bukti}.
  Future<KartuImunisasi> catatRiwayatAwal({
    required String anakId,
    required String status,
    List<Map<String, dynamic>> items = const [],
    List<Map<String, dynamic>> mandiri = const [],
  }) async {
    try {
      final res = await ApiClient.dio.post('/bidan/imunisasi/anak/$anakId/riwayat-awal', data: {
        'status': status,
        'items': items,
        'mandiri': mandiri,
      });
      return KartuImunisasi.fromJson(_m(_data(res.data)));
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  /// Hapus catatan imunisasi di luar program yang salah (bidan).
  Future<void> hapusImunisasiMandiri(String id) async {
    try {
      await ApiClient.dio.delete('/bidan/imunisasi/mandiri/$id');
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  /// Riwayat imunisasi anak sudah benar; imunisasi di posyandu dapat diberikan.
  Future<void> selesaiKonfirmasi(String anakId) async {
    try {
      await ApiClient.dio.post('/bidan/imunisasi/anak/$anakId/konfirmasi-selesai');
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  /// Bidan mencatat tindak lanjut reaksi setelah imunisasi.
  Future<void> tindakLanjutKipi(String riwayatId, {String reaksi = '', required String tindakLanjut}) async {
    try {
      await ApiClient.dio.put('/bidan/imunisasi/riwayat/$riwayatId/kipi', data: {
        'reaksi': reaksi,
        'tindak_lanjut': tindakLanjut,
      });
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  Future<void> hapusRiwayat(String id) async {
    try {
      await ApiClient.dio.delete('/bidan/imunisasi/riwayat/$id');
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  // ---------------------------------------------------------------- sekretaris

  static const _kunciStatistik = '/sekretaris/imunisasi/statistik';

  /// Statistik imunisasi posyandu (sekretaris). Salinannya disimpan di HP per
  /// akun, jadi tetap dapat dibuka saat offline dan tidak hilang walau HP
  /// dipakai akun lain.
  Future<StatistikImunisasi> statistik() async {
    try {
      final d = await CacheLokal.ambil(_kunciStatistik, () async {
        final res = await ApiClient.dio.get(_kunciStatistik);
        return _data(res.data);
      });
      return StatistikImunisasi.fromJson(_m(d));
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  /// Dipanggil dari beranda sekretaris: simpan statistik & jadwal imunisasi di
  /// HP untuk offline tanpa perlu membuka halaman Imunisasi. Paling cepat tiap
  /// 10 menit supaya data baru ikut tersimpan.
  Future<void> simpanUntukOffline() async {
    const tugas = 'imunisasi_sekretaris';
    if (!await CacheLokal.perluJalan(tugas, const Duration(minutes: 10))) return;
    try {
      final res = await ApiClient.dio.get(_kunciStatistik);
      await CacheLokal.simpan(_kunciStatistik, _data(res.data));
      await jadwalMaster();
      await CacheLokal.tandaiJalan(tugas);
    } catch (_) {
      // offline / gagal: dicoba lagi saat beranda dibuka berikutnya
    }
  }
}
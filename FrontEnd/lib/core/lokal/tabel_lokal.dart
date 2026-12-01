import 'package:drift/drift.dart';

/// Tabel database lokal (drift, SQLite terenkripsi).
///
/// Data salinan server (jadwal, anak, pendaftaran) diisi dari GET /sync/pull.
/// Data yang dicatat di HP (pengukuran kader, pemeriksaan & rujukan bidan) punya
/// status_data: pending | tersinkron | gagal.
///
/// Waktu dari server disimpan sebagai teks ISO-8601 (apa adanya dari server).
/// Waktu lokal HP (diubah_lokal) disimpan sebagai epoch milidetik.

/// Status data lokal.
class StatusLokal {
  StatusLokal._();
  static const pending = 'pending'; // belum terkirim, menunggu di antrean
  static const tersinkron = 'tersinkron'; // sudah diterima server
  static const gagal = 'gagal'; // ditolak server (konflik / dikunci / ditolak)
}

@DataClassName('JadwalRow')
class JadwalLokal extends Table {
  TextColumn get id => text()();
  TextColumn get posyandu => text().withDefault(const Constant(''))();
  TextColumn get tanggal => text()(); // YYYY-MM-DD
  TextColumn get jamMulai => text().withDefault(const Constant(''))();
  TextColumn get jamSelesai => text().nullable()();
  TextColumn get lokasi => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('terjadwal'))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get updatedAt => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'jadwal_lokal';
}

@DataClassName('AnakRow')
class AnakLokal extends Table {
  TextColumn get id => text()();
  TextColumn get keluargaId => text().withDefault(const Constant(''))();
  TextColumn get nama => text()();
  TextColumn get jenisKelamin => text().withDefault(const Constant(''))(); // L | P
  TextColumn get tanggalLahir => text()(); // YYYY-MM-DD
  TextColumn get status => text().withDefault(const Constant('aktif'))();
  TextColumn get statusRiwayatImunisasi =>
      text().withDefault(const Constant('belum_ditanya'))();
  // Seluruh data anak dari server (JSON), untuk kebutuhan tampilan lain.
  TextColumn get dataJson => text().withDefault(const Constant('{}'))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get updatedAt => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'anak_lokal';
}

@DataClassName('PendaftaranRow')
class PendaftaranLokal extends Table {
  TextColumn get id => text()();
  TextColumn get jadwalId => text()();
  TextColumn get anakId => text()();
  TextColumn get statusKehadiran =>
      text().withDefault(const Constant('terdaftar'))();
  TextColumn get sumber => text().withDefault(const Constant('mandiri'))();
  IntColumn get nomorAntrean => integer().nullable()();
  TextColumn get waktuCheckin => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get updatedAt => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'pendaftaran_lokal';
}

@DataClassName('PengukuranRow')
class PengukuranLokal extends Table {
  TextColumn get id => text()(); // UUID dibuat di HP (atau dari server)
  TextColumn get pendaftaranId => text()();
  TextColumn get anakId => text()();
  TextColumn get tanggalUkur => text().withDefault(const Constant(''))();
  RealColumn get bbKg => real()();
  RealColumn get tbCm => real()();
  TextColumn get caraUkur => text().withDefault(const Constant(''))();
  RealColumn get lingkarKepalaCm => real().nullable()();
  RealColumn get lilaCm => real().nullable()();
  TextColumn get keluhan => text().withDefault(const Constant(''))();
  BoolColumn get sedangSakit => boolean().withDefault(const Constant(false))();
  BoolColumn get asiEksklusif => boolean().withDefault(const Constant(false))();
  TextColumn get catatan => text().withDefault(const Constant(''))();
  TextColumn get peringatanValidasi => text().withDefault(const Constant(''))();

  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get statusData =>
      text().withDefault(const Constant(StatusLokal.pending))();
  // Alasan dari server bila gagal (konflik / dikunci / ditolak).
  TextColumn get statusServer => text().nullable()();
  TextColumn get pesanSync => text().nullable()();
  // Data terbaru di server (JSON) saat konflik/dikunci, untuk "pakai data server".
  TextColumn get dataServerJson => text().nullable()();
  IntColumn get diubahLokal => integer()(); // epoch ms, urutan kirim (lama -> baru)
  TextColumn get updatedAt => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'pengukuran_lokal';
}

@DataClassName('PemeriksaanRow')
class PemeriksaanLokal extends Table {
  TextColumn get id => text()(); // UUID dibuat di HP (atau dari server)
  TextColumn get pendaftaranId => text()();
  // Isian bidan yang dikirim (CatatanBidanInput: catatan_evaluasi, saran_gizi,
  // foto_bukti, imunisasi[], suplemen[], kpsp) sebagai JSON.
  TextColumn get isiJson => text().withDefault(const Constant('{}'))();
  // Paket dari server (catatan + imunisasi + suplemen + kpsp) sebagai JSON.
  TextColumn get paketServerJson => text().nullable()();

  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get statusData =>
      text().withDefault(const Constant(StatusLokal.pending))();
  TextColumn get statusServer => text().nullable()();
  TextColumn get pesanSync => text().nullable()();
  IntColumn get diubahLokal => integer()();
  TextColumn get updatedAt => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'pemeriksaan_lokal';
}

/// Status surat rujukan (sama dengan server).
class StatusRujukan {
  StatusRujukan._();
  static const dirujuk = 'dirujuk';
  static const selesai = 'selesai';
  static const dibatalkan = 'dibatalkan';
}

@DataClassName('RujukanRow')
class RujukanLokal extends Table {
  TextColumn get id => text()(); // UUID dibuat di HP (atau dari server)
  TextColumn get anakId => text()();
  TextColumn get namaAnak => text().withDefault(const Constant(''))();
  // Nomor surat diberikan server saat sinkron; kosong = belum terkirim.
  TextColumn get nomor => text().withDefault(const Constant(''))();
  TextColumn get tanggal => text()(); // YYYY-MM-DD
  TextColumn get posyandu => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant(StatusRujukan.dirujuk))();
  TextColumn get keluhan => text().withDefault(const Constant(''))();
  TextColumn get diagnosis => text().withDefault(const Constant(''))();
  TextColumn get tindakan => text().withDefault(const Constant(''))();
  TextColumn get tujuan => text().withDefault(const Constant(''))();
  // Detail lengkap dari server (RujukanDetail: data_anak, rujukan_balik, dst) sebagai JSON.
  TextColumn get detailServerJson => text().nullable()();

  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get statusData =>
      text().withDefault(const Constant(StatusLokal.pending))();
  TextColumn get statusServer => text().nullable()();
  TextColumn get pesanSync => text().nullable()();
  // Data terbaru di server (JSON) saat konflik/dikunci, untuk "pakai data server".
  TextColumn get dataServerJson => text().nullable()();
  IntColumn get diubahLokal => integer()();
  TextColumn get updatedAt => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'rujukan_lokal';
}

/// Riwayat imunisasi sebelum posyandu yang dicatat bidan di HP (kunjungan pertama
/// anak). Satu baris per anak; dikirim lewat POST /sync/push (riwayat_imunisasi_awal).
@DataClassName('RiwayatAwalRow')
class RiwayatAwalLokal extends Table {
  TextColumn get id => text()(); // UUID dibuat di HP
  TextColumn get anakId => text()();
  // Isian bidan: {status: sudah | belum_pernah, items: [...], mandiri: [...]}.
  TextColumn get isiJson => text().withDefault(const Constant('{}'))();
  TextColumn get statusData =>
      text().withDefault(const Constant(StatusLokal.pending))();
  TextColumn get statusServer => text().nullable()();
  TextColumn get pesanSync => text().nullable()();
  // Kartu imunisasi terbaru dari server (JSON) saat tersinkron / dikunci.
  TextColumn get dataServerJson => text().nullable()();
  IntColumn get diubahLokal => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'riwayat_awal_lokal';
}

/// Data anak untuk form rujukan (DataAnakRujukan server: identitas, orang tua,
/// alamat, pemeriksaan terakhir), agar bidan dapat mencari anak & mengisi
/// rujukan saat offline. Hanya diisi untuk akun bidan.
@DataClassName('AnakRujukanRow')
class AnakRujukanLokal extends Table {
  TextColumn get anakId => text()();
  TextColumn get dataJson => text().withDefault(const Constant('{}'))();
  IntColumn get disimpan => integer()(); // epoch ms saat diterima dari server

  @override
  Set<Column> get primaryKey => {anakId};

  @override
  String get tableName => 'anak_rujukan_lokal';
}

/// Info sinkron: kunci-nilai (mis. waktu pull terakhir = jam server).
@DataClassName('InfoSinkronRow')
class InfoSinkron extends Table {
  TextColumn get kunci => text()();
  TextColumn get nilai => text()();

  @override
  Set<Column> get primaryKey => {kunci};

  @override
  String get tableName => 'info_sinkron';
}
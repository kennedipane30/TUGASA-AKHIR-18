import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' show Database;
import 'package:uuid/uuid.dart';

import 'kunci_lokal.dart';
import 'tabel_lokal.dart';

export 'tabel_lokal.dart' show StatusLokal, StatusRujukan;

part 'local_database.g.dart';

/// Database lokal PosyanduCare (offline-first).

@DriftDatabase(tables: [
  JadwalLokal,
  AnakLokal,
  PendaftaranLokal,
  PengukuranLokal,
  PemeriksaanLokal,
  RujukanLokal,
  AnakRujukanLokal,
  RiwayatAwalLokal,
  InfoSinkron,
])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase._(super.e);

  /// Untuk pengujian (mis. NativeDatabase.memory()).
  LocalDatabase.untukTes(super.e);

  static LocalDatabase? _instance;

  /// Satu koneksi untuk seluruh aplikasi; dibuka saat pertama dipakai.
  static LocalDatabase get instance => _instance ??= LocalDatabase._(_buka());

  // 1: jadwal, anak, pendaftaran, pengukuran, pemeriksaan, info_sinkron
  // 2: + rujukan_lokal (rujukan bidan offline)
  // 3: + anak_rujukan_lokal (data anak untuk form rujukan offline)
  // 4: + riwayat_awal_lokal (riwayat imunisasi sebelum posyandu, offline)
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(rujukanLokal);
          }
          if (from < 3) {
            await m.createTable(anakRujukanLokal);
          }
          if (from < 4) {
            await m.createTable(riwayatAwalLokal);
          }
        },
      );

  static const _namaFile = 'posyanducare.db';

  static QueryExecutor _buka() {
    return LazyDatabase(() async {
      final dir = await getApplicationSupportDirectory();
      final file = File('${dir.path}/$_namaFile');
      final kunci = await KunciLokal.kunciDatabase();
      return NativeDatabase.createInBackground(
        file,
        setup: (Database raw) {
          // Pastikan build SQLite memakai enkripsi (hooks: sqlite3 source: sqlite3mc).
          if (raw.select('PRAGMA cipher;').isEmpty) {
            throw StateError(
                'SQLite tanpa enkripsi. Periksa "hooks: user_defines: sqlite3: source" di pubspec.yaml');
          }
          raw.execute("PRAGMA cipher = 'sqlcipher';");
          raw.execute('PRAGMA legacy = 4;');
          raw.execute("PRAGMA key = '$kunci';");
          // Kunci salah / file rusak akan gagal di sini, bukan di tengah pemakaian.
          raw.select('SELECT count(*) FROM sqlite_master;');
          raw.execute('PRAGMA foreign_keys = ON;');
          // Aplikasi & sinkron latar belakang (WorkManager) dapat membuka database
          // bersamaan: tunggu kunci tulis, jangan langsung gagal.
          raw.execute('PRAGMA busy_timeout = 5000;');
          raw.select('PRAGMA journal_mode = WAL;');
        },
      );
    });
  }

  // ------------------------------------------------------------------ info sinkron

  static const infoPullTerakhir = 'pull_terakhir'; // waktu_server dari /sync/pull
  static const infoPushTerakhir = 'push_terakhir'; // waktu_server dari /sync/push
  static const infoPosyandu = 'posyandu'; // posyandu pemilik data lokal

  Future<String?> bacaInfo(String kunci) async {
    final r = await (select(infoSinkron)..where((t) => t.kunci.equals(kunci)))
        .getSingleOrNull();
    return r?.nilai;
  }

  Future<void> simpanInfo(String kunci, String nilai) =>
      into(infoSinkron).insertOnConflictUpdate(
          InfoSinkronCompanion.insert(kunci: kunci, nilai: nilai));

  Future<void> hapusInfo(String kunci) =>
      (delete(infoSinkron)..where((t) => t.kunci.equals(kunci))).go();

  // ------------------------------------------------------------------ pengukuran (kader)

  /// Simpan pengukuran di HP lebih dulu (status pending), lalu dikirim worker sinkron.
  /// Aturan version: data baru = 1; mengubah data tersinkron = version + 1;
  /// mengubah data yang masih pending = version tetap (belum pernah diterima server).
  Future<String> simpanPengukuran({
    required String pendaftaranId,
    required String anakId,
    required double bbKg,
    required double tbCm,
    String caraUkur = '',
    double? lingkarKepalaCm,
    double? lilaCm,
    String keluhan = '',
    bool sedangSakit = false,
    bool asiEksklusif = false,
    String catatan = '',
  }) {
    return transaction(() async {
      final lama = await pengukuranUntuk(pendaftaranId);
      final id = lama?.id ?? const Uuid().v4();
      final version = _versiBaru(lama?.version, lama?.statusData, lama?.dataServerJson);
      await into(pengukuranLokal).insertOnConflictUpdate(PengukuranLokalCompanion(
        id: Value(id),
        pendaftaranId: Value(pendaftaranId),
        anakId: Value(anakId),
        bbKg: Value(bbKg),
        tbCm: Value(tbCm),
        caraUkur: Value(caraUkur),
        lingkarKepalaCm: Value(lingkarKepalaCm),
        lilaCm: Value(lilaCm),
        keluhan: Value(keluhan.trim()),
        sedangSakit: Value(sedangSakit),
        asiEksklusif: Value(asiEksklusif),
        catatan: Value(catatan.trim()),
        version: Value(version),
        statusData: const Value(StatusLokal.pending),
        statusServer: const Value(null),
        pesanSync: const Value(null),
        dataServerJson: const Value(null),
        diubahLokal: Value(DateTime.now().millisecondsSinceEpoch),
      ));
      return id;
    });
  }

  /// Pengukuran satu kunjungan (yang pending/gagal didahulukan dari salinan server).
  Future<PengukuranRow?> pengukuranUntuk(String pendaftaranId) async {
    final list = await (select(pengukuranLokal)
          ..where((t) => t.pendaftaranId.equals(pendaftaranId))
          ..orderBy([(t) => OrderingTerm.desc(t.diubahLokal)]))
        .get();
    if (list.isEmpty) return null;
    return list.firstWhere((x) => x.statusData != StatusLokal.tersinkron,
        orElse: () => list.first);
  }

  Stream<PengukuranRow?> pantauPengukuran(String pendaftaranId) =>
      (select(pengukuranLokal)
            ..where((t) => t.pendaftaranId.equals(pendaftaranId))
            ..orderBy([(t) => OrderingTerm.desc(t.diubahLokal)])
            ..limit(1))
          .watchSingleOrNull();

  /// Antrean kirim pengukuran: data lama lebih dulu.
  Future<List<PengukuranRow>> pengukuranPending({int batas = 20}) =>
      (select(pengukuranLokal)
            ..where((t) => t.statusData.equals(StatusLokal.pending))
            ..orderBy([(t) => OrderingTerm.asc(t.diubahLokal)])
            ..limit(batas))
          .get();

  /// Item untuk POST /sync/push.
  Map<String, dynamic> itemPushPengukuran(PengukuranRow r) => {
        'tabel': 'pengukuran',
        'id': r.id,
        'version': r.version,
        'pendaftaran_id': r.pendaftaranId,
        'data': {
          'bb_kg': r.bbKg,
          'tb_cm': r.tbCm,
          if (r.caraUkur.isNotEmpty) 'cara_ukur': r.caraUkur,
          'lingkar_kepala_cm': r.lingkarKepalaCm,
          'lila_cm': r.lilaCm,
          'keluhan': r.keluhan,
          'sedang_sakit': r.sedangSakit,
          'asi_eksklusif': r.asiEksklusif,
          'catatan': r.catatan,
        },
      };

  // ------------------------------------------------------------------ pemeriksaan (bidan)

  /// Simpan pemeriksaan bidan di HP lebih dulu (status pending).
  /// [isi] = body yang sama dengan PUT /bidan/pendaftaran/:id/catatan.
  Future<String> simpanPemeriksaan({
    required String pendaftaranId,
    required Map<String, dynamic> isi,
  }) {
    return transaction(() async {
      final lama = await pemeriksaanUntuk(pendaftaranId);
      final id = lama?.id ?? const Uuid().v4();
      final version = _versiBaru(lama?.version, lama?.statusData, lama?.paketServerJson,
          kunciVersion: const ['catatan', 'version']);
      await into(pemeriksaanLokal).insertOnConflictUpdate(PemeriksaanLokalCompanion(
        id: Value(id),
        pendaftaranId: Value(pendaftaranId),
        isiJson: Value(jsonEncode(isi)),
        version: Value(version),
        statusData: const Value(StatusLokal.pending),
        statusServer: const Value(null),
        pesanSync: const Value(null),
        diubahLokal: Value(DateTime.now().millisecondsSinceEpoch),
      ));
      return id;
    });
  }

  Future<PemeriksaanRow?> pemeriksaanUntuk(String pendaftaranId) async {
    final list = await (select(pemeriksaanLokal)
          ..where((t) => t.pendaftaranId.equals(pendaftaranId))
          ..orderBy([(t) => OrderingTerm.desc(t.diubahLokal)]))
        .get();
    if (list.isEmpty) return null;
    return list.firstWhere((x) => x.statusData != StatusLokal.tersinkron,
        orElse: () => list.first);
  }

  Stream<PemeriksaanRow?> pantauPemeriksaan(String pendaftaranId) =>
      (select(pemeriksaanLokal)
            ..where((t) => t.pendaftaranId.equals(pendaftaranId))
            ..orderBy([(t) => OrderingTerm.desc(t.diubahLokal)])
            ..limit(1))
          .watchSingleOrNull();

  /// Ganti isian (mis. nama foto lokal -> nama file server) tanpa mengubah status.
  Future<void> ubahIsiPemeriksaan(String id, String isiJson) =>
      (update(pemeriksaanLokal)..where((t) => t.id.equals(id)))
          .write(PemeriksaanLokalCompanion(isiJson: Value(isiJson)));

  Future<List<PemeriksaanRow>> pemeriksaanPending({int batas = 20}) =>
      (select(pemeriksaanLokal)
            ..where((t) => t.statusData.equals(StatusLokal.pending))
            ..orderBy([(t) => OrderingTerm.asc(t.diubahLokal)])
            ..limit(batas))
          .get();

  Map<String, dynamic> itemPushPemeriksaan(PemeriksaanRow r) => {
        'tabel': 'pemeriksaan_bidan',
        'id': r.id,
        'version': r.version,
        'pendaftaran_id': r.pendaftaranId,
        'data': jsonDecode(r.isiJson),
      };

  // ------------------------------------------------------------------ rujukan (bidan)

  /// Simpan surat rujukan di HP lebih dulu (status pending). [id] kosong = surat baru.
  /// Nomor surat diberikan server saat sinkron. Surat yang sudah selesai /
  /// dibatalkan tidak dapat diubah (melempar [StateError]).
  Future<String> simpanRujukan({
    String? id,
    required String anakId,
    String namaAnak = '',
    String? tanggal,
    required String keluhan,
    required String diagnosis,
    String tindakan = '',
    required String tujuan,
  }) {
    return transaction(() async {
      final lama = (id == null || id.isEmpty) ? null : await rujukan(id);
      if (lama != null && lama.status != StatusRujukan.dirujuk) {
        throw StateError('Rujukan sudah ${lama.status}, tidak dapat diubah');
      }
      if (lama != null && lama.anakId != anakId) {
        throw StateError('Anak pada rujukan tidak dapat diganti');
      }
      final rid = lama?.id ?? const Uuid().v4();
      final version = _versiBaru(lama?.version, lama?.statusData, lama?.dataServerJson);
      final posyandu = lama?.posyandu ?? await bacaInfo(infoPosyandu) ?? '';
      await into(rujukanLokal).insertOnConflictUpdate(RujukanLokalCompanion(
        id: Value(rid),
        anakId: Value(anakId),
        namaAnak: Value(namaAnak.trim().isNotEmpty ? namaAnak.trim() : (lama?.namaAnak ?? '')),
        nomor: Value(lama?.nomor ?? ''),
        tanggal: Value(lama?.tanggal ?? (tanggal != null && tanggal.isNotEmpty ? tanggal : _hariIni())),
        posyandu: Value(posyandu),
        status: const Value(StatusRujukan.dirujuk),
        keluhan: Value(keluhan.trim()),
        diagnosis: Value(diagnosis.trim()),
        tindakan: Value(tindakan.trim()),
        tujuan: Value(tujuan.trim()),
        detailServerJson: Value(lama?.detailServerJson),
        version: Value(version),
        statusData: const Value(StatusLokal.pending),
        statusServer: const Value(null),
        pesanSync: const Value(null),
        dataServerJson: const Value(null),
        diubahLokal: Value(DateTime.now().millisecondsSinceEpoch),
        updatedAt: Value(lama?.updatedAt ?? ''),
      ));
      return rid;
    });
  }

  Future<RujukanRow?> rujukan(String id) =>
      (select(rujukanLokal)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<RujukanRow?> pantauRujukan(String id) =>
      (select(rujukanLokal)..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Daftar rujukan lokal (terbaru dulu). [status] kosong = semua status;
  /// [cari] mencocokkan nama anak, nomor, diagnosis, atau tujuan.
  Stream<List<RujukanRow>> pantauDaftarRujukan({String? status, String? anakId, String cari = ''}) {
    final q = select(rujukanLokal);
    q.where((t) {
      Expression<bool> e = const Constant(true);
      if (status != null && status.isNotEmpty) e = e & t.status.equals(status);
      if (anakId != null && anakId.isNotEmpty) e = e & t.anakId.equals(anakId);
      final c = cari.trim();
      if (c.isNotEmpty) {
        final pola = '%$c%';
        e = e &
            (t.namaAnak.like(pola) |
                t.nomor.like(pola) |
                t.diagnosis.like(pola) |
                t.tujuan.like(pola));
      }
      return e;
    });
    q.orderBy([
      (t) => OrderingTerm.desc(t.tanggal),
      (t) => OrderingTerm.desc(t.diubahLokal),
    ]);
    return q.watch();
  }

  Future<List<RujukanRow>> rujukanPending({int batas = 20}) =>
      (select(rujukanLokal)
            ..where((t) => t.statusData.equals(StatusLokal.pending))
            ..orderBy([(t) => OrderingTerm.asc(t.diubahLokal)])
            ..limit(batas))
          .get();

  /// Item untuk POST /sync/push (RujukanSyncInput di server).
  Map<String, dynamic> itemPushRujukan(RujukanRow r) => {
        'tabel': 'rujukan',
        'id': r.id,
        'version': r.version,
        'data': {
          'anak_id': r.anakId,
          'tanggal': r.tanggal,
          'keluhan': r.keluhan,
          'diagnosis': r.diagnosis,
          'tindakan': r.tindakan,
          'tujuan': r.tujuan,
        },
      };

  /// Simpan jawaban server (catat balik / batal / buat online) sebagai salinan HP.
  Future<void> simpanRujukanServer(Map<String, dynamic> detail) async {
    if ((detail['id']?.toString() ?? '').isEmpty) return;
    await into(rujukanLokal).insertOnConflictUpdate(_rujukanDariServer(detail));
  }

  /// Hapus salinan rujukan di HP (setelah dihapus di server).
  Future<void> hapusRujukanLokal(String id) =>
      (delete(rujukanLokal)..where((t) => t.id.equals(id))).go();

  /// Detail server (RujukanDetail) sebagai Map; null bila surat belum pernah terkirim.
  static Map<String, dynamic>? detailServer(RujukanRow r) {
    final s = r.detailServerJson == null ? null : jsonDecode(r.detailServerJson!);
    return s is Map ? Map<String, dynamic>.from(s) : null;
  }

  // ------------------------------------------------------------------ riwayat imunisasi awal (bidan)

  /// Kunci salinan kartu imunisasi anak di info_sinkron.
  static String kunciKartuImunisasi(String anakId) => 'kartu_imunisasi:$anakId';

  /// Simpan riwayat imunisasi sebelum posyandu di HP (status pending).
  /// [isi] = {status, items, mandiri} (body POST /bidan/imunisasi/anak/:id/riwayat-awal).
  /// Riwayat yang sudah diterima server tidak dapat dicatat ulang ([StateError]).
  Future<String> simpanRiwayatAwal({required String anakId, required Map<String, dynamic> isi}) {
    return transaction(() async {
      final lama = await riwayatAwalUntuk(anakId);
      if (lama != null && lama.statusData == StatusLokal.tersinkron) {
        throw StateError('Riwayat imunisasi anak ini sudah dicatat.');
      }
      final id = lama?.id ?? const Uuid().v4();
      await into(riwayatAwalLokal).insertOnConflictUpdate(RiwayatAwalLokalCompanion(
        id: Value(id),
        anakId: Value(anakId),
        isiJson: Value(jsonEncode(isi)),
        statusData: const Value(StatusLokal.pending),
        statusServer: const Value(null),
        pesanSync: const Value(null),
        dataServerJson: const Value(null),
        diubahLokal: Value(DateTime.now().millisecondsSinceEpoch),
      ));
      return id;
    });
  }

  /// Ganti isian (mis. nama foto lokal -> nama file server) tanpa mengubah status.
  Future<void> ubahIsiRiwayatAwal(String id, String isiJson) =>
      (update(riwayatAwalLokal)..where((t) => t.id.equals(id)))
          .write(RiwayatAwalLokalCompanion(isiJson: Value(isiJson)));

  Future<RiwayatAwalRow?> riwayatAwalUntuk(String anakId) =>
      (select(riwayatAwalLokal)
            ..where((t) => t.anakId.equals(anakId))
            ..orderBy([(t) => OrderingTerm.desc(t.diubahLokal)])
            ..limit(1))
          .getSingleOrNull();

  Future<RiwayatAwalRow?> riwayatAwal(String id) =>
      (select(riwayatAwalLokal)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<RiwayatAwalRow>> riwayatAwalPending({int batas = 20}) =>
      (select(riwayatAwalLokal)
            ..where((t) => t.statusData.equals(StatusLokal.pending))
            ..orderBy([(t) => OrderingTerm.asc(t.diubahLokal)])
            ..limit(batas))
          .get();

  /// Item untuk POST /sync/push (RiwayatAwalSyncInput di server).
  Map<String, dynamic> itemPushRiwayatAwal(RiwayatAwalRow r) {
    final isi = jsonDecode(r.isiJson);
    return {
      'tabel': 'riwayat_imunisasi_awal',
      'id': r.id,
      'version': 1,
      'data': {
        if (isi is Map) ...Map<String, dynamic>.from(isi),
        'anak_id': r.anakId,
      },
    };
  }

  /// "Pakai data server": buang riwayat HP yang gagal terkirim; kartu server
  /// (bila ada) disimpan sebagai salinan kartu imunisasi.
  Future<void> pakaiDataServerRiwayatAwal(String anakId) {
    return transaction(() async {
      final r = await riwayatAwalUntuk(anakId);
      if (r == null) return;
      if (r.dataServerJson != null) {
        await simpanInfo(kunciKartuImunisasi(anakId), r.dataServerJson!);
      }
      await (delete(riwayatAwalLokal)..where((t) => t.anakId.equals(anakId))).go();
    });
  }

  // ------------------------------------------------------------------ data anak rujukan (offline)

  /// Cari anak aktif untuk rujukan dari data lokal (bentuk JSON sama dengan
  /// GET /bidan/rujukan-anak): nama mengandung [kata] atau NIK sama, maks. 20.
  Future<List<Map<String, dynamic>>> cariAnakRujukanLokal(String kata) async {
    final k = kata.trim().toLowerCase();
    final q = select(anakLokal).join([
      leftOuterJoin(anakRujukanLokal, anakRujukanLokal.anakId.equalsExp(anakLokal.id)),
    ])
      ..where(anakLokal.status.equals('aktif'))
      ..orderBy([OrderingTerm.asc(anakLokal.nama)]);
    final rows = await q.get();
    final out = <Map<String, dynamic>>[];
    for (final r in rows) {
      final a = r.readTable(anakLokal);
      final d = _petaJson(r.readTableOrNull(anakRujukanLokal)?.dataJson);
      final nik = (d['nik'] ?? _petaJson(a.dataJson)['nik'])?.toString() ?? '';
      if (k.isNotEmpty && !a.nama.toLowerCase().contains(k) && nik != kata.trim()) continue;
      final ortu = [d['nama_ibu'], d['nama_ayah'], d['nama_wali']]
          .map((e) => e?.toString().trim() ?? '')
          .firstWhere((e) => e.isNotEmpty, orElse: () => '');
      out.add({
        'anak_id': a.id,
        'nama': a.nama,
        'jenis_kelamin': a.jenisKelamin,
        'usia_teks': usiaTeks(a.tanggalLahir),
        'nama_orang_tua': ortu,
      });
      if (out.length >= 20) break;
    }
    return out;
  }

  /// Data anak untuk form rujukan dari data lokal (bentuk JSON sama dengan
  /// GET /bidan/rujukan-anak/:id). Usia dihitung ulang hari ini; pengukuran kader
  /// di HP yang lebih baru dari data server dipakai sebagai pemeriksaan terakhir.
  /// null bila anak tidak ada di HP.
  Future<Map<String, dynamic>?> dataAnakRujukanLokal(String anakId) async {
    final a = await (select(anakLokal)..where((t) => t.id.equals(anakId))).getSingleOrNull();
    final c = await (select(anakRujukanLokal)..where((t) => t.anakId.equals(anakId)))
        .getSingleOrNull();
    if (a == null && c == null) return null;

    final d = <String, dynamic>{};
    if (c != null) {
      d.addAll(_petaJson(c.dataJson));
    } else if (a != null) {
      final j = _petaJson(a.dataJson);
      d.addAll({
        'nik': j['nik'] ?? '',
        'berat_lahir_kg': j['berat_lahir_kg'],
        'panjang_lahir_cm': j['panjang_lahir_cm'],
      });
    }
    if (a != null) {
      d['nama'] = a.nama;
      d['jenis_kelamin'] = a.jenisKelamin;
      d['tanggal_lahir'] = a.tanggalLahir;
    }
    d['anak_id'] = anakId;
    final lahir = d['tanggal_lahir']?.toString() ?? '';
    d['usia_teks'] = usiaTeks(lahir);

    // Pengukuran di HP yang lebih baru dari pemeriksaan terakhir versi server.
    final ukur = await (select(pengukuranLokal)
          ..where((t) => t.anakId.equals(anakId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.tanggalUkur),
            (t) => OrderingTerm.desc(t.diubahLokal),
          ])
          ..limit(1))
        .getSingleOrNull();
    if (ukur != null) {
      final lama = d['pemeriksaan'] is Map ? d['pemeriksaan'] as Map : null;
      final tglLama = _tanggal(lama?['tanggal_ukur']);
      final tglBaru = ukur.tanggalUkur.isNotEmpty
          ? ukur.tanggalUkur
          : _tanggalDariEpoch(ukur.diubahLokal);
      if (lama == null || tglBaru.compareTo(tglLama) > 0) {
        d['pemeriksaan'] = {
          'tanggal_ukur': tglBaru,
          'usia_ukur': usiaTeks(lahir, pada: tglBaru),
          'bb_kg': ukur.bbKg,
          'tb_cm': ukur.tbCm,
          'lila_cm': ukur.lilaCm,
          'lk_cm': ukur.lingkarKepalaCm,
          // Status gizi & 2T/BGM dihitung server; belum ada untuk data HP.
          'status_bbu': '',
          'status_tbu': '',
          'status_bbtb': '',
          'dua_t': false,
          'bgm': false,
        };
        if (ukur.keluhan.trim().isNotEmpty) d['keluhan_terakhir'] = ukur.keluhan.trim();
      }
    }
    return d;
  }

  /// Cari anak aktif di HP (nama mengandung [kata] atau NIK sama), maks. 30.
  Future<List<AnakRow>> cariAnakLokal(String kata) async {
    final k = kata.trim().toLowerCase();
    final rows = await (select(anakLokal)
          ..where((t) => t.status.equals('aktif'))
          ..orderBy([(t) => OrderingTerm.asc(t.nama)]))
        .get();
    final out = <AnakRow>[];
    for (final a in rows) {
      final nik = _petaJson(a.dataJson)['nik']?.toString() ?? '';
      if (k.isEmpty || a.nama.toLowerCase().contains(k) || nik == kata.trim()) out.add(a);
      if (out.length >= 30) break;
    }
    return out;
  }

  /// Usia seperti server (mis. "1 tahun 3 bulan", "5 bulan 2 hari", "12 hari").
  static String usiaTeks(String tanggalLahir, {String? pada}) {
    final l = DateTime.tryParse(_tanggal(tanggalLahir));
    if (l == null) return '';
    final n = pada == null ? DateTime.now() : (DateTime.tryParse(_tanggal(pada)) ?? DateTime.now());
    final a = DateTime.utc(l.year, l.month, l.day);
    final z = DateTime.utc(n.year, n.month, n.day);
    if (z.isBefore(a)) return '0 hari';
    var bulan = (z.year - a.year) * 12 + z.month - a.month;
    if (_tambahBulan(a, bulan).isAfter(z)) bulan--;
    final hari = z.difference(_tambahBulan(a, bulan)).inDays;
    final tahun = bulan ~/ 12, sisa = bulan % 12;
    if (bulan == 0) return '$hari hari';
    if (tahun == 0 && hari == 0) return '$bulan bulan';
    if (tahun == 0) return '$bulan bulan $hari hari';
    if (sisa == 0) return '$tahun tahun';
    return '$tahun tahun $sisa bulan';
  }

  /// Tambah bulan; tanggal 29-31 dibatasi ke akhir bulan tujuan.
  static DateTime _tambahBulan(DateTime a, int bulan) {
    final total = a.month - 1 + bulan;
    final y = a.year + (total ~/ 12), m = total % 12 + 1;
    final akhir = DateTime.utc(y, m + 1, 0).day;
    return DateTime.utc(y, m, a.day > akhir ? akhir : a.day);
  }

  static String _tanggalDariEpoch(int ms) {
    final n = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  static Map<String, dynamic> _petaJson(String? s) {
    if (s == null || s.isEmpty) return <String, dynamic>{};
    try {
      final v = jsonDecode(s);
      return v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  // ------------------------------------------------------------------ hasil push

  /// Terapkan jawaban POST /sync/push per data.
  ///   tersinkron              -> tandai tersinkron, simpan data server
  ///   konflik/dikunci/ditolak -> tandai gagal (tidak dikirim ulang otomatis)
  ///   error                   -> tetap pending (dikirim ulang nanti)
  Future<void> terapkanHasilPush(List<dynamic> hasil) {
    return transaction(() async {
      for (final h in hasil.whereType<Map>()) {
        final tabel = h['tabel']?.toString() ?? '';
        final id = h['id']?.toString() ?? '';
        final status = h['status']?.toString() ?? '';
        final pesan = h['pesan']?.toString();
        final data = h['data'];
        final version = _keInt(h['version']);
        if (id.isEmpty || status == 'error') continue;

        if (tabel == 'pengukuran') {
          if (status == StatusLokal.tersinkron) {
            await (update(pengukuranLokal)..where((t) => t.id.equals(id))).write(
              PengukuranLokalCompanion(
                statusData: const Value(StatusLokal.tersinkron),
                statusServer: const Value(null),
                pesanSync: const Value(null),
                dataServerJson: const Value(null),
                version: version == null ? const Value.absent() : Value(version),
                tanggalUkur: data is Map
                    ? Value(_tanggal(data['tanggal_ukur']))
                    : const Value.absent(),
                peringatanValidasi: data is Map
                    ? Value(data['peringatan_validasi']?.toString() ?? '')
                    : const Value.absent(),
                updatedAt: data is Map
                    ? Value(data['updated_at']?.toString() ?? '')
                    : const Value.absent(),
              ),
            );
          } else {
            await (update(pengukuranLokal)..where((t) => t.id.equals(id))).write(
              PengukuranLokalCompanion(
                statusData: const Value(StatusLokal.gagal),
                statusServer: Value(status),
                pesanSync: Value(pesan),
                dataServerJson: Value(data == null ? null : jsonEncode(data)),
              ),
            );
          }
        } else if (tabel == 'pemeriksaan_bidan') {
          if (status == StatusLokal.tersinkron) {
            await (update(pemeriksaanLokal)..where((t) => t.id.equals(id))).write(
              PemeriksaanLokalCompanion(
                statusData: const Value(StatusLokal.tersinkron),
                statusServer: const Value(null),
                pesanSync: const Value(null),
                version: version == null ? const Value.absent() : Value(version),
                paketServerJson:
                    data == null ? const Value.absent() : Value(jsonEncode(data)),
              ),
            );
          } else {
            await (update(pemeriksaanLokal)..where((t) => t.id.equals(id))).write(
              PemeriksaanLokalCompanion(
                statusData: const Value(StatusLokal.gagal),
                statusServer: Value(status),
                pesanSync: Value(pesan),
                paketServerJson:
                    data == null ? const Value.absent() : Value(jsonEncode(data)),
              ),
            );
          }
        } else if (tabel == 'riwayat_imunisasi_awal') {
          final r = await riwayatAwal(id);
          final kartu = data is Map ? jsonEncode(data) : null;
          if (status == StatusLokal.tersinkron) {
            await (update(riwayatAwalLokal)..where((t) => t.id.equals(id))).write(
              RiwayatAwalLokalCompanion(
                statusData: const Value(StatusLokal.tersinkron),
                statusServer: const Value(null),
                pesanSync: const Value(null),
                dataServerJson: Value(kartu),
              ),
            );
          } else {
            await (update(riwayatAwalLokal)..where((t) => t.id.equals(id))).write(
              RiwayatAwalLokalCompanion(
                statusData: const Value(StatusLokal.gagal),
                statusServer: Value(status),
                pesanSync: Value(pesan),
                dataServerJson: Value(kartu),
              ),
            );
          }
          // Kartu imunisasi terbaru dari server menjadi salinan di HP.
          if (r != null && kartu != null && status == StatusLokal.tersinkron) {
            await simpanInfo(kunciKartuImunisasi(r.anakId), kartu);
          }
        } else if (tabel == 'rujukan') {
          if (status == StatusLokal.tersinkron && data is Map) {
            await into(rujukanLokal).insertOnConflictUpdate(
                _rujukanDariServer(Map<String, dynamic>.from(data)));
          } else if (status == StatusLokal.tersinkron) {
            await (update(rujukanLokal)..where((t) => t.id.equals(id))).write(
              RujukanLokalCompanion(
                statusData: const Value(StatusLokal.tersinkron),
                statusServer: const Value(null),
                pesanSync: const Value(null),
                dataServerJson: const Value(null),
                version: version == null ? const Value.absent() : Value(version),
              ),
            );
          } else {
            await (update(rujukanLokal)..where((t) => t.id.equals(id))).write(
              RujukanLokalCompanion(
                statusData: const Value(StatusLokal.gagal),
                statusServer: Value(status),
                pesanSync: Value(pesan),
                dataServerJson: Value(data == null ? null : jsonEncode(data)),
              ),
            );
          }
        }
      }
    });
  }

  // ------------------------------------------------------------------ data gagal

  /// "Pakai data server": buang perubahan HP, pakai isi server (status tersinkron).
  Future<void> pakaiDataServerPengukuran(String id) {
    return transaction(() async {
      final r = await (select(pengukuranLokal)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (r == null) return;
      final s = r.dataServerJson == null ? null : jsonDecode(r.dataServerJson!);
      if (s is! Map) {
        // Server tidak punya data (mis. ditolak): hapus catatan HP ini.
        await (delete(pengukuranLokal)..where((t) => t.id.equals(id))).go();
        return;
      }
      await (delete(pengukuranLokal)..where((t) => t.id.equals(id))).go();
      await into(pengukuranLokal)
          .insertOnConflictUpdate(_pengukuranDariServer(Map<String, dynamic>.from(s)));
    });
  }

  Future<void> pakaiDataServerPemeriksaan(String id) {
    return transaction(() async {
      final r = await (select(pemeriksaanLokal)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (r == null) return;
      final paket = r.paketServerJson == null ? null : jsonDecode(r.paketServerJson!);
      await (delete(pemeriksaanLokal)..where((t) => t.id.equals(id))).go();
      if (paket is Map) {
        final c = _pemeriksaanDariServer(Map<String, dynamic>.from(paket));
        if (c != null) await into(pemeriksaanLokal).insertOnConflictUpdate(c);
      }
    });
  }

  /// "Pakai data server" untuk rujukan: buang perubahan HP. Bila server tidak
  /// punya surat ini (ditolak), salinan HP dihapus.
  Future<void> pakaiDataServerRujukan(String id) {
    return transaction(() async {
      final r = await rujukan(id);
      if (r == null) return;
      final s = r.dataServerJson == null ? null : jsonDecode(r.dataServerJson!);
      await (delete(rujukanLokal)..where((t) => t.id.equals(id))).go();
      if (s is Map) {
        await into(rujukanLokal)
            .insertOnConflictUpdate(_rujukanDariServer(Map<String, dynamic>.from(s)));
      }
    });
  }

  // ------------------------------------------------------------------ ringkasan antrean

  /// Jumlah data belum terkirim dan waktu data tertua (untuk peringatan di beranda).
  Stream<RingkasanAntrean> pantauAntrean() {
    return customSelect(
      'SELECT '
      '(SELECT COUNT(*) FROM pengukuran_lokal WHERE status_data = ?1) + '
      '(SELECT COUNT(*) FROM pemeriksaan_lokal WHERE status_data = ?1) + '
      '(SELECT COUNT(*) FROM rujukan_lokal WHERE status_data = ?1) + '
      '(SELECT COUNT(*) FROM riwayat_awal_lokal WHERE status_data = ?1) AS pending, '
      '(SELECT COUNT(*) FROM pengukuran_lokal WHERE status_data = ?2) + '
      '(SELECT COUNT(*) FROM pemeriksaan_lokal WHERE status_data = ?2) + '
      '(SELECT COUNT(*) FROM rujukan_lokal WHERE status_data = ?2) + '
      '(SELECT COUNT(*) FROM riwayat_awal_lokal WHERE status_data = ?2) AS gagal, '
      '(SELECT MIN(d) FROM ('
      'SELECT diubah_lokal AS d FROM pengukuran_lokal WHERE status_data = ?1 '
      'UNION ALL SELECT diubah_lokal AS d FROM pemeriksaan_lokal WHERE status_data = ?1 '
      'UNION ALL SELECT diubah_lokal AS d FROM rujukan_lokal WHERE status_data = ?1 '
      'UNION ALL SELECT diubah_lokal AS d FROM riwayat_awal_lokal WHERE status_data = ?1'
      ')) AS tertua, '
      // Jumlah hari (sesi) berbeda yang datanya belum terkirim.
      '(SELECT COUNT(DISTINCT h) FROM ('
      "SELECT date(diubah_lokal / 1000, 'unixepoch', 'localtime') AS h FROM pengukuran_lokal WHERE status_data = ?1 "
      "UNION ALL SELECT date(diubah_lokal / 1000, 'unixepoch', 'localtime') AS h FROM pemeriksaan_lokal WHERE status_data = ?1 "
      "UNION ALL SELECT date(diubah_lokal / 1000, 'unixepoch', 'localtime') AS h FROM rujukan_lokal WHERE status_data = ?1 "
      "UNION ALL SELECT date(diubah_lokal / 1000, 'unixepoch', 'localtime') AS h FROM riwayat_awal_lokal WHERE status_data = ?1"
      ')) AS sesi',
      variables: [
        Variable.withString(StatusLokal.pending),
        Variable.withString(StatusLokal.gagal),
      ],
      readsFrom: {pengukuranLokal, pemeriksaanLokal, rujukanLokal, riwayatAwalLokal},
    ).watchSingle().map((r) {
      final tertua = r.readNullable<int>('tertua');
      return RingkasanAntrean(
        pending: r.read<int>('pending'),
        gagal: r.read<int>('gagal'),
        tertua: tertua == null ? null : DateTime.fromMillisecondsSinceEpoch(tertua),
        sesi: r.read<int>('sesi'),
      );
    });
  }

  Future<int> jumlahPending() async {
    final r = await pantauAntrean().first;
    return r.pending;
  }

  /// Jumlah data belum terkirim milik satu peran: kader (pengukuran) atau
  /// bidan (riwayat imunisasi awal, pemeriksaan, rujukan).
  Future<int> jumlahPendingPeran(String peran) async {
    final tabel = switch (peran) {
      'kader' => ['pengukuran_lokal'],
      'bidan' => ['riwayat_awal_lokal', 'pemeriksaan_lokal', 'rujukan_lokal'],
      _ => <String>[],
    };
    var n = 0;
    for (final t in tabel) {
      final r = await customSelect(
        'SELECT COUNT(*) AS n FROM $t WHERE status_data = ?',
        variables: [Variable.withString(StatusLokal.pending)],
      ).getSingle();
      n += r.read<int>('n');
    }
    return n;
  }

  // ------------------------------------------------------------------ hasil pull

  /// Terapkan isi GET /sync/pull. Data yang masih pending/gagal di HP tidak ditimpa.
  Future<void> terapkanPull(Map<String, dynamic> d) {
    return transaction(() async {
      if (d['awal'] == true) {
        // Sinkron pertama: salinan server lama dibuang (data HP yang belum terkirim tetap).
        await delete(jadwalLokal).go();
        await delete(anakLokal).go();
        await delete(pendaftaranLokal).go();
        await (delete(pengukuranLokal)
              ..where((t) => t.statusData.equals(StatusLokal.tersinkron)))
            .go();
        await (delete(pemeriksaanLokal)
              ..where((t) => t.statusData.equals(StatusLokal.tersinkron)))
            .go();
        await (delete(rujukanLokal)
              ..where((t) => t.statusData.equals(StatusLokal.tersinkron)))
            .go();
        await delete(anakRujukanLokal).go();
        await (delete(riwayatAwalLokal)
              ..where((t) => t.statusData.equals(StatusLokal.tersinkron)))
            .go();
      }

      await batch((b) {
        for (final j in _daftarMap(d['jadwal'])) {
          b.insert(jadwalLokal, _jadwalDariServer(j), mode: InsertMode.insertOrReplace);
        }
        for (final a in _daftarMap(d['anak'])) {
          b.insert(anakLokal, _anakDariServer(a), mode: InsertMode.insertOrReplace);
        }
        for (final p in _daftarMap(d['pendaftaran'])) {
          b.insert(pendaftaranLokal, _pendaftaranDariServer(p),
              mode: InsertMode.insertOrReplace);
        }
        final sekarang = DateTime.now().millisecondsSinceEpoch;
        for (final a in _daftarMap(d['anak_rujukan'])) {
          final id = a['anak_id']?.toString() ?? '';
          if (id.isEmpty) continue;
          b.insert(
              anakRujukanLokal,
              AnakRujukanLokalCompanion.insert(
                  anakId: id, dataJson: Value(jsonEncode(a)), disimpan: sekarang),
              mode: InsertMode.insertOrReplace);
        }
      });

      final belumTerkirimUkur = await _pendaftaranBelumTerkirim(pengukuranLokal);
      for (final m in _daftarMap(d['pengukuran'])) {
        if (belumTerkirimUkur.contains(m['pendaftaran_id']?.toString())) continue;
        await (delete(pengukuranLokal)
              ..where((t) =>
                  t.pendaftaranId.equals(m['pendaftaran_id']?.toString() ?? '') &
                  t.statusData.equals(StatusLokal.tersinkron)))
            .go();
        await into(pengukuranLokal).insertOnConflictUpdate(_pengukuranDariServer(m));
      }

      final belumTerkirimPeriksa = await _pendaftaranBelumTerkirim(pemeriksaanLokal);
      for (final p in _daftarMap(d['pemeriksaan_bidan'])) {
        final c = _pemeriksaanDariServer(p);
        if (c == null) continue;
        final pid = c.pendaftaranId.value;
        if (belumTerkirimPeriksa.contains(pid)) continue;
        await (delete(pemeriksaanLokal)
              ..where((t) =>
                  t.pendaftaranId.equals(pid) &
                  t.statusData.equals(StatusLokal.tersinkron)))
            .go();
        await into(pemeriksaanLokal).insertOnConflictUpdate(c);
      }

      final rujukanBelumTerkirim = await _rujukanBelumTerkirim();
      for (final r in _daftarMap(d['rujukan'])) {
        final id = r['id']?.toString() ?? '';
        if (id.isEmpty || rujukanBelumTerkirim.contains(id)) continue;
        await into(rujukanLokal).insertOnConflictUpdate(_rujukanDariServer(r));
      }

      for (final x in _daftarMap(d['dihapus'])) {
        final id = x['id']?.toString() ?? '';
        switch (x['tabel']) {
          case 'jadwal_posyandu':
            await (delete(jadwalLokal)..where((t) => t.id.equals(id))).go();
          case 'anak':
            await (delete(anakLokal)..where((t) => t.id.equals(id))).go();
            await (delete(anakRujukanLokal)..where((t) => t.anakId.equals(id))).go();
          case 'pendaftaran':
            await (delete(pendaftaranLokal)..where((t) => t.id.equals(id))).go();
          case 'pengukuran':
            await (delete(pengukuranLokal)
                  ..where((t) =>
                      t.id.equals(id) & t.statusData.equals(StatusLokal.tersinkron)))
                .go();
          case 'pemeriksaan_bidan':
            await (delete(pemeriksaanLokal)
                  ..where((t) =>
                      t.id.equals(id) & t.statusData.equals(StatusLokal.tersinkron)))
                .go();
          case 'rujukan':
            await (delete(rujukanLokal)
                  ..where((t) =>
                      t.id.equals(id) & t.statusData.equals(StatusLokal.tersinkron)))
                .go();
        }
      }

      final waktu = d['waktu_server']?.toString();
      if (waktu != null && waktu.isNotEmpty) {
        await simpanInfo(infoPullTerakhir, waktu);
      }
    });
  }

  Future<Set<String>> _pendaftaranBelumTerkirim(TableInfo tabel) async {
    final rows = await customSelect(
      'SELECT pendaftaran_id FROM ${tabel.actualTableName} WHERE status_data <> ?',
      variables: [Variable.withString(StatusLokal.tersinkron)],
      readsFrom: {tabel},
    ).get();
    return rows.map((r) => r.read<String>('pendaftaran_id')).toSet();
  }

  Future<Set<String>> _rujukanBelumTerkirim() async {
    final rows = await (selectOnly(rujukanLokal)
          ..addColumns([rujukanLokal.id])
          ..where(rujukanLokal.statusData.equals(StatusLokal.tersinkron).not()))
        .get();
    return rows.map((r) => r.read(rujukanLokal.id)!).toSet();
  }

  // ------------------------------------------------------------------ antrean anak (offline)

  /// Anak yang sudah check-in pada satu jadwal, urut nomor antrean (dibaca dari lokal).
  Future<List<AntreanLokalItem>> antreanJadwal(String jadwalId) async {
    final q = select(pendaftaranLokal).join([
      innerJoin(anakLokal, anakLokal.id.equalsExp(pendaftaranLokal.anakId)),
    ])
      ..where(pendaftaranLokal.jadwalId.equals(jadwalId) &
          pendaftaranLokal.statusKehadiran.equals('sudah_checkin'))
      ..orderBy([
        OrderingTerm.asc(pendaftaranLokal.waktuCheckin),
        OrderingTerm.asc(pendaftaranLokal.nomorAntrean),
      ]);
    final rows = await q.get();
    final out = <AntreanLokalItem>[];
    for (final r in rows) {
      final p = r.readTable(pendaftaranLokal);
      out.add(AntreanLokalItem(
        pendaftaran: p,
        anak: r.readTable(anakLokal),
        pengukuran: await pengukuranUntuk(p.id),
        pemeriksaan: await pemeriksaanUntuk(p.id),
      ));
    }
    return out;
  }

  Future<JadwalRow?> jadwal(String id) =>
      (select(jadwalLokal)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Jadwal aktif terdekat (hari ini atau sesudahnya) dari salinan lokal,
  /// dipakai saat server tidak dapat dihubungi.
  Future<JadwalRow?> jadwalAktifTerdekat() {
    final n = DateTime.now();
    final hariIni = '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
    return (select(jadwalLokal)
          ..where((t) => t.status.equals('terjadwal') & t.tanggal.isBiggerOrEqualValue(hariIni))
          ..orderBy([(t) => OrderingTerm.asc(t.tanggal), (t) => OrderingTerm.asc(t.jamMulai)])
          ..limit(1))
        .getSingleOrNull();
  }

  // ------------------------------------------------------------------ logout / ganti akun

  /// Hapus salinan data server dan info sinkron. Data yang belum terkirim
  /// (pending/gagal) TIDAK dihapus; cek [jumlahPending] sebelum logout.
  Future<void> hapusSalinanServer() {
    return transaction(() async {
      await delete(jadwalLokal).go();
      await delete(anakLokal).go();
      await delete(pendaftaranLokal).go();
      await (delete(pengukuranLokal)
            ..where((t) => t.statusData.equals(StatusLokal.tersinkron)))
          .go();
      await (delete(pemeriksaanLokal)
            ..where((t) => t.statusData.equals(StatusLokal.tersinkron)))
          .go();
      await (delete(rujukanLokal)
            ..where((t) => t.statusData.equals(StatusLokal.tersinkron)))
          .go();
      await delete(anakRujukanLokal).go();
      await (delete(riwayatAwalLokal)
            ..where((t) => t.statusData.equals(StatusLokal.tersinkron)))
          .go();
      // Salinan halaman lihat data (cache:/cache_waktu:, disimpan per akun) dan
      // kartu imunisasi anak tidak ikut dihapus saat HP dipakai akun lain.
      await (delete(infoSinkron)
            ..where((t) =>
                t.kunci.like('cache:%').not() &
                t.kunci.like('cache_waktu:%').not() &
                t.kunci.like('kartu_imunisasi:%').not() &
                t.kunci.equals('jadwal_imunisasi_master').not()))
          .go();
    });
  }

  // ------------------------------------------------------------------ konversi JSON server

  JadwalLokalCompanion _jadwalDariServer(Map<String, dynamic> j) => JadwalLokalCompanion(
        id: Value(j['id'].toString()),
        posyandu: Value(j['posyandu']?.toString() ?? ''),
        tanggal: Value(_tanggal(j['tanggal'])),
        jamMulai: Value(j['jam_mulai']?.toString() ?? ''),
        jamSelesai: Value(j['jam_selesai']?.toString()),
        lokasi: Value(j['lokasi']?.toString() ?? ''),
        status: Value(j['status']?.toString() ?? 'terjadwal'),
        version: Value(_keInt(j['version']) ?? 1),
        updatedAt: Value(j['updated_at']?.toString() ?? ''),
      );

  AnakLokalCompanion _anakDariServer(Map<String, dynamic> a) => AnakLokalCompanion(
        id: Value(a['id'].toString()),
        keluargaId: Value(a['keluarga_id']?.toString() ?? ''),
        nama: Value(a['nama']?.toString() ?? ''),
        jenisKelamin: Value(a['jenis_kelamin']?.toString() ?? ''),
        tanggalLahir: Value(_tanggal(a['tanggal_lahir'])),
        status: Value(a['status']?.toString() ?? 'aktif'),
        statusRiwayatImunisasi:
            Value(a['status_riwayat_imunisasi']?.toString() ?? 'belum_ditanya'),
        dataJson: Value(jsonEncode(a)),
        version: Value(_keInt(a['version']) ?? 1),
        updatedAt: Value(a['updated_at']?.toString() ?? ''),
      );

  PendaftaranLokalCompanion _pendaftaranDariServer(Map<String, dynamic> p) =>
      PendaftaranLokalCompanion(
        id: Value(p['id'].toString()),
        jadwalId: Value(p['jadwal_id']?.toString() ?? ''),
        anakId: Value(p['anak_id']?.toString() ?? ''),
        statusKehadiran: Value(p['status_kehadiran']?.toString() ?? 'terdaftar'),
        sumber: Value(p['sumber']?.toString() ?? 'mandiri'),
        nomorAntrean: Value(_keInt(p['nomor_antrean'])),
        waktuCheckin: Value(p['waktu_checkin']?.toString()),
        version: Value(_keInt(p['version']) ?? 1),
        updatedAt: Value(p['updated_at']?.toString() ?? ''),
      );

  PengukuranLokalCompanion _pengukuranDariServer(Map<String, dynamic> m) =>
      PengukuranLokalCompanion(
        id: Value(m['id'].toString()),
        pendaftaranId: Value(m['pendaftaran_id']?.toString() ?? ''),
        anakId: Value(m['anak_id']?.toString() ?? ''),
        tanggalUkur: Value(_tanggal(m['tanggal_ukur'])),
        bbKg: Value(_keDouble(m['bb_kg']) ?? 0),
        tbCm: Value(_keDouble(m['tb_cm']) ?? 0),
        caraUkur: Value(m['cara_ukur']?.toString() ?? ''),
        lingkarKepalaCm: Value(_keDouble(m['lingkar_kepala_cm'])),
        lilaCm: Value(_keDouble(m['lila_cm'])),
        keluhan: Value(m['keluhan']?.toString() ?? ''),
        sedangSakit: Value(m['sedang_sakit'] == true),
        asiEksklusif: Value(m['asi_eksklusif'] == true),
        catatan: Value(m['catatan']?.toString() ?? ''),
        peringatanValidasi: Value(m['peringatan_validasi']?.toString() ?? ''),
        version: Value(_keInt(m['version']) ?? 1),
        statusData: const Value(StatusLokal.tersinkron),
        statusServer: const Value(null),
        pesanSync: const Value(null),
        dataServerJson: const Value(null),
        diubahLokal: Value(_epochMs(m['updated_at'])),
        updatedAt: Value(m['updated_at']?.toString() ?? ''),
      );

  /// Paket pemeriksaan server: {pendaftaran_id, catatan{...}, imunisasi[], suplemen[], kpsp}.
  PemeriksaanLokalCompanion? _pemeriksaanDariServer(Map<String, dynamic> paket) {
    final c = paket['catatan'];
    if (c is! Map || c['id'] == null) return null;
    final pid = paket['pendaftaran_id']?.toString() ?? c['pendaftaran_id']?.toString() ?? '';
    return PemeriksaanLokalCompanion(
      id: Value(c['id'].toString()),
      pendaftaranId: Value(pid),
      isiJson: const Value('{}'),
      paketServerJson: Value(jsonEncode(paket)),
      version: Value(_keInt(c['version']) ?? 1),
      statusData: const Value(StatusLokal.tersinkron),
      statusServer: const Value(null),
      pesanSync: const Value(null),
      diubahLokal: Value(_epochMs(c['updated_at'])),
      updatedAt: Value(c['updated_at']?.toString() ?? ''),
    );
  }

  /// RujukanDetail server -> baris lokal (status tersinkron).
  RujukanLokalCompanion _rujukanDariServer(Map<String, dynamic> r) {
    final anak = r['data_anak'];
    final anakId = r['anak_id']?.toString() ??
        (anak is Map ? anak['anak_id']?.toString() : null) ??
        '';
    return RujukanLokalCompanion(
      id: Value(r['id'].toString()),
      anakId: Value(anakId),
      namaAnak: Value(anak is Map ? (anak['nama']?.toString() ?? '') : ''),
      nomor: Value(r['nomor']?.toString() ?? ''),
      tanggal: Value(_tanggal(r['tanggal'])),
      posyandu: Value(r['posyandu']?.toString() ?? ''),
      status: Value(r['status']?.toString() ?? StatusRujukan.dirujuk),
      keluhan: Value(r['keluhan']?.toString() ?? ''),
      diagnosis: Value(r['diagnosis']?.toString() ?? ''),
      tindakan: Value(r['tindakan']?.toString() ?? ''),
      tujuan: Value(r['tujuan']?.toString() ?? ''),
      detailServerJson: Value(jsonEncode(r)),
      version: Value(_keInt(r['version']) ?? 1),
      statusData: const Value(StatusLokal.tersinkron),
      statusServer: const Value(null),
      pesanSync: const Value(null),
      dataServerJson: const Value(null),
      diubahLokal: Value(_epochMs(r['updated_at'])),
      updatedAt: Value(r['updated_at']?.toString() ?? ''),
    );
  }

  // ------------------------------------------------------------------ bantuan

  static String _hariIni() {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  /// Version untuk perubahan HP berikutnya.
  static int _versiBaru(int? lama, String? status, String? dataServerJson,
      {List<String> kunciVersion = const ['version']}) {
    if (lama == null) return 1;
    if (status == StatusLokal.tersinkron) return lama + 1;
    if (status == StatusLokal.gagal && dataServerJson != null) {
      // "Ubah lagi" setelah konflik: lanjut dari version server terbaru.
      dynamic v = jsonDecode(dataServerJson);
      for (final k in kunciVersion) {
        v = v is Map ? v[k] : null;
      }
      final vs = _keInt(v);
      if (vs != null) return vs + 1;
    }
    return lama; // masih pending: belum pernah diterima server
  }

  static List<Map<String, dynamic>> _daftarMap(dynamic v) => v is List
      ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
      : const [];

  static String _tanggal(dynamic v) {
    final s = v?.toString() ?? '';
    return s.length >= 10 ? s.substring(0, 10) : s;
  }

  static int? _keInt(dynamic v) =>
      v is int ? v : (v is num ? v.toInt() : int.tryParse(v?.toString() ?? ''));

  static double? _keDouble(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');

  static int _epochMs(dynamic v) =>
      DateTime.tryParse(v?.toString() ?? '')?.millisecondsSinceEpoch ??
      DateTime.now().millisecondsSinceEpoch;
}

/// Ringkasan antrean kirim untuk beranda (peringatan kuning/merah).
class RingkasanAntrean {
  final int pending;
  final int gagal;
  final DateTime? tertua;

  /// Jumlah hari posyandu berbeda yang datanya belum terkirim:
  /// 1 = peringatan kuning, 2 atau lebih = peringatan merah.
  final int sesi;

  const RingkasanAntrean({
    required this.pending,
    required this.gagal,
    this.tertua,
    this.sesi = 0,
  });
}

/// Satu anak dalam antrean pendataan (dibaca dari database lokal).
class AntreanLokalItem {
  final PendaftaranRow pendaftaran;
  final AnakRow anak;
  final PengukuranRow? pengukuran;
  final PemeriksaanRow? pemeriksaan;
  const AntreanLokalItem({
    required this.pendaftaran,
    required this.anak,
    this.pengukuran,
    this.pemeriksaan,
  });
}
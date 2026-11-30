import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' show Database;
import 'package:uuid/uuid.dart';

import 'kunci_lokal.dart';
import 'tabel_lokal.dart';

export 'tabel_lokal.dart' show StatusLokal;

part 'local_database.g.dart';

/// Database lokal PosyanduCare (offline-first).

@DriftDatabase(tables: [
  JadwalLokal,
  AnakLokal,
  PendaftaranLokal,
  PengukuranLokal,
  PemeriksaanLokal,
  InfoSinkron,
])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase._(super.e);

  /// Untuk pengujian (mis. NativeDatabase.memory()).
  LocalDatabase.untukTes(super.e);

  static LocalDatabase? _instance;

  /// Satu koneksi untuk seluruh aplikasi; dibuka saat pertama dipakai.
  static LocalDatabase get instance => _instance ??= LocalDatabase._(_buka());

  @override
  int get schemaVersion => 1;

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

  // ------------------------------------------------------------------ ringkasan antrean

  /// Jumlah data belum terkirim dan waktu data tertua (untuk peringatan di beranda).
  Stream<RingkasanAntrean> pantauAntrean() {
    return customSelect(
      'SELECT '
      '(SELECT COUNT(*) FROM pengukuran_lokal WHERE status_data = ?1) + '
      '(SELECT COUNT(*) FROM pemeriksaan_lokal WHERE status_data = ?1) AS pending, '
      '(SELECT COUNT(*) FROM pengukuran_lokal WHERE status_data = ?2) + '
      '(SELECT COUNT(*) FROM pemeriksaan_lokal WHERE status_data = ?2) AS gagal, '
      '(SELECT MIN(d) FROM ('
      'SELECT diubah_lokal AS d FROM pengukuran_lokal WHERE status_data = ?1 '
      'UNION ALL SELECT diubah_lokal AS d FROM pemeriksaan_lokal WHERE status_data = ?1'
      ')) AS tertua, '
      // Jumlah hari (sesi) berbeda yang datanya belum terkirim.
      '(SELECT COUNT(DISTINCT h) FROM ('
      "SELECT date(diubah_lokal / 1000, 'unixepoch', 'localtime') AS h FROM pengukuran_lokal WHERE status_data = ?1 "
      "UNION ALL SELECT date(diubah_lokal / 1000, 'unixepoch', 'localtime') AS h FROM pemeriksaan_lokal WHERE status_data = ?1"
      ')) AS sesi',
      variables: [
        Variable.withString(StatusLokal.pending),
        Variable.withString(StatusLokal.gagal),
      ],
      readsFrom: {pengukuranLokal, pemeriksaanLokal},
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

      for (final x in _daftarMap(d['dihapus'])) {
        final id = x['id']?.toString() ?? '';
        switch (x['tabel']) {
          case 'jadwal_posyandu':
            await (delete(jadwalLokal)..where((t) => t.id.equals(id))).go();
          case 'anak':
            await (delete(anakLokal)..where((t) => t.id.equals(id))).go();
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
      await delete(infoSinkron).go();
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

  // ------------------------------------------------------------------ bantuan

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
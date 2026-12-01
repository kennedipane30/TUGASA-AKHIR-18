// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $JadwalLokalTable extends JadwalLokal
    with TableInfo<$JadwalLokalTable, JadwalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JadwalLokalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _posyanduMeta = const VerificationMeta(
    'posyandu',
  );
  @override
  late final GeneratedColumn<String> posyandu = GeneratedColumn<String>(
    'posyandu',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jamMulaiMeta = const VerificationMeta(
    'jamMulai',
  );
  @override
  late final GeneratedColumn<String> jamMulai = GeneratedColumn<String>(
    'jam_mulai',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _jamSelesaiMeta = const VerificationMeta(
    'jamSelesai',
  );
  @override
  late final GeneratedColumn<String> jamSelesai = GeneratedColumn<String>(
    'jam_selesai',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lokasiMeta = const VerificationMeta('lokasi');
  @override
  late final GeneratedColumn<String> lokasi = GeneratedColumn<String>(
    'lokasi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('terjadwal'),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    posyandu,
    tanggal,
    jamMulai,
    jamSelesai,
    lokasi,
    status,
    version,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jadwal_lokal';
  @override
  VerificationContext validateIntegrity(
    Insertable<JadwalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('posyandu')) {
      context.handle(
        _posyanduMeta,
        posyandu.isAcceptableOrUnknown(data['posyandu']!, _posyanduMeta),
      );
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('jam_mulai')) {
      context.handle(
        _jamMulaiMeta,
        jamMulai.isAcceptableOrUnknown(data['jam_mulai']!, _jamMulaiMeta),
      );
    }
    if (data.containsKey('jam_selesai')) {
      context.handle(
        _jamSelesaiMeta,
        jamSelesai.isAcceptableOrUnknown(data['jam_selesai']!, _jamSelesaiMeta),
      );
    }
    if (data.containsKey('lokasi')) {
      context.handle(
        _lokasiMeta,
        lokasi.isAcceptableOrUnknown(data['lokasi']!, _lokasiMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JadwalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JadwalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      posyandu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posyandu'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal'],
      )!,
      jamMulai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jam_mulai'],
      )!,
      jamSelesai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jam_selesai'],
      ),
      lokasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lokasi'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $JadwalLokalTable createAlias(String alias) {
    return $JadwalLokalTable(attachedDatabase, alias);
  }
}

class JadwalRow extends DataClass implements Insertable<JadwalRow> {
  final String id;
  final String posyandu;
  final String tanggal;
  final String jamMulai;
  final String? jamSelesai;
  final String lokasi;
  final String status;
  final int version;
  final String updatedAt;
  const JadwalRow({
    required this.id,
    required this.posyandu,
    required this.tanggal,
    required this.jamMulai,
    this.jamSelesai,
    required this.lokasi,
    required this.status,
    required this.version,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['posyandu'] = Variable<String>(posyandu);
    map['tanggal'] = Variable<String>(tanggal);
    map['jam_mulai'] = Variable<String>(jamMulai);
    if (!nullToAbsent || jamSelesai != null) {
      map['jam_selesai'] = Variable<String>(jamSelesai);
    }
    map['lokasi'] = Variable<String>(lokasi);
    map['status'] = Variable<String>(status);
    map['version'] = Variable<int>(version);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  JadwalLokalCompanion toCompanion(bool nullToAbsent) {
    return JadwalLokalCompanion(
      id: Value(id),
      posyandu: Value(posyandu),
      tanggal: Value(tanggal),
      jamMulai: Value(jamMulai),
      jamSelesai: jamSelesai == null && nullToAbsent
          ? const Value.absent()
          : Value(jamSelesai),
      lokasi: Value(lokasi),
      status: Value(status),
      version: Value(version),
      updatedAt: Value(updatedAt),
    );
  }

  factory JadwalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JadwalRow(
      id: serializer.fromJson<String>(json['id']),
      posyandu: serializer.fromJson<String>(json['posyandu']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      jamMulai: serializer.fromJson<String>(json['jamMulai']),
      jamSelesai: serializer.fromJson<String?>(json['jamSelesai']),
      lokasi: serializer.fromJson<String>(json['lokasi']),
      status: serializer.fromJson<String>(json['status']),
      version: serializer.fromJson<int>(json['version']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'posyandu': serializer.toJson<String>(posyandu),
      'tanggal': serializer.toJson<String>(tanggal),
      'jamMulai': serializer.toJson<String>(jamMulai),
      'jamSelesai': serializer.toJson<String?>(jamSelesai),
      'lokasi': serializer.toJson<String>(lokasi),
      'status': serializer.toJson<String>(status),
      'version': serializer.toJson<int>(version),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  JadwalRow copyWith({
    String? id,
    String? posyandu,
    String? tanggal,
    String? jamMulai,
    Value<String?> jamSelesai = const Value.absent(),
    String? lokasi,
    String? status,
    int? version,
    String? updatedAt,
  }) => JadwalRow(
    id: id ?? this.id,
    posyandu: posyandu ?? this.posyandu,
    tanggal: tanggal ?? this.tanggal,
    jamMulai: jamMulai ?? this.jamMulai,
    jamSelesai: jamSelesai.present ? jamSelesai.value : this.jamSelesai,
    lokasi: lokasi ?? this.lokasi,
    status: status ?? this.status,
    version: version ?? this.version,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  JadwalRow copyWithCompanion(JadwalLokalCompanion data) {
    return JadwalRow(
      id: data.id.present ? data.id.value : this.id,
      posyandu: data.posyandu.present ? data.posyandu.value : this.posyandu,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      jamMulai: data.jamMulai.present ? data.jamMulai.value : this.jamMulai,
      jamSelesai: data.jamSelesai.present
          ? data.jamSelesai.value
          : this.jamSelesai,
      lokasi: data.lokasi.present ? data.lokasi.value : this.lokasi,
      status: data.status.present ? data.status.value : this.status,
      version: data.version.present ? data.version.value : this.version,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JadwalRow(')
          ..write('id: $id, ')
          ..write('posyandu: $posyandu, ')
          ..write('tanggal: $tanggal, ')
          ..write('jamMulai: $jamMulai, ')
          ..write('jamSelesai: $jamSelesai, ')
          ..write('lokasi: $lokasi, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    posyandu,
    tanggal,
    jamMulai,
    jamSelesai,
    lokasi,
    status,
    version,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JadwalRow &&
          other.id == this.id &&
          other.posyandu == this.posyandu &&
          other.tanggal == this.tanggal &&
          other.jamMulai == this.jamMulai &&
          other.jamSelesai == this.jamSelesai &&
          other.lokasi == this.lokasi &&
          other.status == this.status &&
          other.version == this.version &&
          other.updatedAt == this.updatedAt);
}

class JadwalLokalCompanion extends UpdateCompanion<JadwalRow> {
  final Value<String> id;
  final Value<String> posyandu;
  final Value<String> tanggal;
  final Value<String> jamMulai;
  final Value<String?> jamSelesai;
  final Value<String> lokasi;
  final Value<String> status;
  final Value<int> version;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const JadwalLokalCompanion({
    this.id = const Value.absent(),
    this.posyandu = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.jamMulai = const Value.absent(),
    this.jamSelesai = const Value.absent(),
    this.lokasi = const Value.absent(),
    this.status = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JadwalLokalCompanion.insert({
    required String id,
    this.posyandu = const Value.absent(),
    required String tanggal,
    this.jamMulai = const Value.absent(),
    this.jamSelesai = const Value.absent(),
    this.lokasi = const Value.absent(),
    this.status = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tanggal = Value(tanggal);
  static Insertable<JadwalRow> custom({
    Expression<String>? id,
    Expression<String>? posyandu,
    Expression<String>? tanggal,
    Expression<String>? jamMulai,
    Expression<String>? jamSelesai,
    Expression<String>? lokasi,
    Expression<String>? status,
    Expression<int>? version,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (posyandu != null) 'posyandu': posyandu,
      if (tanggal != null) 'tanggal': tanggal,
      if (jamMulai != null) 'jam_mulai': jamMulai,
      if (jamSelesai != null) 'jam_selesai': jamSelesai,
      if (lokasi != null) 'lokasi': lokasi,
      if (status != null) 'status': status,
      if (version != null) 'version': version,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JadwalLokalCompanion copyWith({
    Value<String>? id,
    Value<String>? posyandu,
    Value<String>? tanggal,
    Value<String>? jamMulai,
    Value<String?>? jamSelesai,
    Value<String>? lokasi,
    Value<String>? status,
    Value<int>? version,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return JadwalLokalCompanion(
      id: id ?? this.id,
      posyandu: posyandu ?? this.posyandu,
      tanggal: tanggal ?? this.tanggal,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      lokasi: lokasi ?? this.lokasi,
      status: status ?? this.status,
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (posyandu.present) {
      map['posyandu'] = Variable<String>(posyandu.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<String>(tanggal.value);
    }
    if (jamMulai.present) {
      map['jam_mulai'] = Variable<String>(jamMulai.value);
    }
    if (jamSelesai.present) {
      map['jam_selesai'] = Variable<String>(jamSelesai.value);
    }
    if (lokasi.present) {
      map['lokasi'] = Variable<String>(lokasi.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JadwalLokalCompanion(')
          ..write('id: $id, ')
          ..write('posyandu: $posyandu, ')
          ..write('tanggal: $tanggal, ')
          ..write('jamMulai: $jamMulai, ')
          ..write('jamSelesai: $jamSelesai, ')
          ..write('lokasi: $lokasi, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnakLokalTable extends AnakLokal
    with TableInfo<$AnakLokalTable, AnakRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnakLokalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keluargaIdMeta = const VerificationMeta(
    'keluargaId',
  );
  @override
  late final GeneratedColumn<String> keluargaId = GeneratedColumn<String>(
    'keluarga_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jenisKelaminMeta = const VerificationMeta(
    'jenisKelamin',
  );
  @override
  late final GeneratedColumn<String> jenisKelamin = GeneratedColumn<String>(
    'jenis_kelamin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tanggalLahirMeta = const VerificationMeta(
    'tanggalLahir',
  );
  @override
  late final GeneratedColumn<String> tanggalLahir = GeneratedColumn<String>(
    'tanggal_lahir',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('aktif'),
  );
  static const VerificationMeta _statusRiwayatImunisasiMeta =
      const VerificationMeta('statusRiwayatImunisasi');
  @override
  late final GeneratedColumn<String> statusRiwayatImunisasi =
      GeneratedColumn<String>(
        'status_riwayat_imunisasi',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('belum_ditanya'),
      );
  static const VerificationMeta _dataJsonMeta = const VerificationMeta(
    'dataJson',
  );
  @override
  late final GeneratedColumn<String> dataJson = GeneratedColumn<String>(
    'data_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    keluargaId,
    nama,
    jenisKelamin,
    tanggalLahir,
    status,
    statusRiwayatImunisasi,
    dataJson,
    version,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anak_lokal';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnakRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('keluarga_id')) {
      context.handle(
        _keluargaIdMeta,
        keluargaId.isAcceptableOrUnknown(data['keluarga_id']!, _keluargaIdMeta),
      );
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('jenis_kelamin')) {
      context.handle(
        _jenisKelaminMeta,
        jenisKelamin.isAcceptableOrUnknown(
          data['jenis_kelamin']!,
          _jenisKelaminMeta,
        ),
      );
    }
    if (data.containsKey('tanggal_lahir')) {
      context.handle(
        _tanggalLahirMeta,
        tanggalLahir.isAcceptableOrUnknown(
          data['tanggal_lahir']!,
          _tanggalLahirMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tanggalLahirMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('status_riwayat_imunisasi')) {
      context.handle(
        _statusRiwayatImunisasiMeta,
        statusRiwayatImunisasi.isAcceptableOrUnknown(
          data['status_riwayat_imunisasi']!,
          _statusRiwayatImunisasiMeta,
        ),
      );
    }
    if (data.containsKey('data_json')) {
      context.handle(
        _dataJsonMeta,
        dataJson.isAcceptableOrUnknown(data['data_json']!, _dataJsonMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnakRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnakRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      keluargaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keluarga_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      jenisKelamin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis_kelamin'],
      )!,
      tanggalLahir: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal_lahir'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      statusRiwayatImunisasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_riwayat_imunisasi'],
      )!,
      dataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_json'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AnakLokalTable createAlias(String alias) {
    return $AnakLokalTable(attachedDatabase, alias);
  }
}

class AnakRow extends DataClass implements Insertable<AnakRow> {
  final String id;
  final String keluargaId;
  final String nama;
  final String jenisKelamin;
  final String tanggalLahir;
  final String status;
  final String statusRiwayatImunisasi;
  final String dataJson;
  final int version;
  final String updatedAt;
  const AnakRow({
    required this.id,
    required this.keluargaId,
    required this.nama,
    required this.jenisKelamin,
    required this.tanggalLahir,
    required this.status,
    required this.statusRiwayatImunisasi,
    required this.dataJson,
    required this.version,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['keluarga_id'] = Variable<String>(keluargaId);
    map['nama'] = Variable<String>(nama);
    map['jenis_kelamin'] = Variable<String>(jenisKelamin);
    map['tanggal_lahir'] = Variable<String>(tanggalLahir);
    map['status'] = Variable<String>(status);
    map['status_riwayat_imunisasi'] = Variable<String>(statusRiwayatImunisasi);
    map['data_json'] = Variable<String>(dataJson);
    map['version'] = Variable<int>(version);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  AnakLokalCompanion toCompanion(bool nullToAbsent) {
    return AnakLokalCompanion(
      id: Value(id),
      keluargaId: Value(keluargaId),
      nama: Value(nama),
      jenisKelamin: Value(jenisKelamin),
      tanggalLahir: Value(tanggalLahir),
      status: Value(status),
      statusRiwayatImunisasi: Value(statusRiwayatImunisasi),
      dataJson: Value(dataJson),
      version: Value(version),
      updatedAt: Value(updatedAt),
    );
  }

  factory AnakRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnakRow(
      id: serializer.fromJson<String>(json['id']),
      keluargaId: serializer.fromJson<String>(json['keluargaId']),
      nama: serializer.fromJson<String>(json['nama']),
      jenisKelamin: serializer.fromJson<String>(json['jenisKelamin']),
      tanggalLahir: serializer.fromJson<String>(json['tanggalLahir']),
      status: serializer.fromJson<String>(json['status']),
      statusRiwayatImunisasi: serializer.fromJson<String>(
        json['statusRiwayatImunisasi'],
      ),
      dataJson: serializer.fromJson<String>(json['dataJson']),
      version: serializer.fromJson<int>(json['version']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'keluargaId': serializer.toJson<String>(keluargaId),
      'nama': serializer.toJson<String>(nama),
      'jenisKelamin': serializer.toJson<String>(jenisKelamin),
      'tanggalLahir': serializer.toJson<String>(tanggalLahir),
      'status': serializer.toJson<String>(status),
      'statusRiwayatImunisasi': serializer.toJson<String>(
        statusRiwayatImunisasi,
      ),
      'dataJson': serializer.toJson<String>(dataJson),
      'version': serializer.toJson<int>(version),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  AnakRow copyWith({
    String? id,
    String? keluargaId,
    String? nama,
    String? jenisKelamin,
    String? tanggalLahir,
    String? status,
    String? statusRiwayatImunisasi,
    String? dataJson,
    int? version,
    String? updatedAt,
  }) => AnakRow(
    id: id ?? this.id,
    keluargaId: keluargaId ?? this.keluargaId,
    nama: nama ?? this.nama,
    jenisKelamin: jenisKelamin ?? this.jenisKelamin,
    tanggalLahir: tanggalLahir ?? this.tanggalLahir,
    status: status ?? this.status,
    statusRiwayatImunisasi:
        statusRiwayatImunisasi ?? this.statusRiwayatImunisasi,
    dataJson: dataJson ?? this.dataJson,
    version: version ?? this.version,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AnakRow copyWithCompanion(AnakLokalCompanion data) {
    return AnakRow(
      id: data.id.present ? data.id.value : this.id,
      keluargaId: data.keluargaId.present
          ? data.keluargaId.value
          : this.keluargaId,
      nama: data.nama.present ? data.nama.value : this.nama,
      jenisKelamin: data.jenisKelamin.present
          ? data.jenisKelamin.value
          : this.jenisKelamin,
      tanggalLahir: data.tanggalLahir.present
          ? data.tanggalLahir.value
          : this.tanggalLahir,
      status: data.status.present ? data.status.value : this.status,
      statusRiwayatImunisasi: data.statusRiwayatImunisasi.present
          ? data.statusRiwayatImunisasi.value
          : this.statusRiwayatImunisasi,
      dataJson: data.dataJson.present ? data.dataJson.value : this.dataJson,
      version: data.version.present ? data.version.value : this.version,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnakRow(')
          ..write('id: $id, ')
          ..write('keluargaId: $keluargaId, ')
          ..write('nama: $nama, ')
          ..write('jenisKelamin: $jenisKelamin, ')
          ..write('tanggalLahir: $tanggalLahir, ')
          ..write('status: $status, ')
          ..write('statusRiwayatImunisasi: $statusRiwayatImunisasi, ')
          ..write('dataJson: $dataJson, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    keluargaId,
    nama,
    jenisKelamin,
    tanggalLahir,
    status,
    statusRiwayatImunisasi,
    dataJson,
    version,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnakRow &&
          other.id == this.id &&
          other.keluargaId == this.keluargaId &&
          other.nama == this.nama &&
          other.jenisKelamin == this.jenisKelamin &&
          other.tanggalLahir == this.tanggalLahir &&
          other.status == this.status &&
          other.statusRiwayatImunisasi == this.statusRiwayatImunisasi &&
          other.dataJson == this.dataJson &&
          other.version == this.version &&
          other.updatedAt == this.updatedAt);
}

class AnakLokalCompanion extends UpdateCompanion<AnakRow> {
  final Value<String> id;
  final Value<String> keluargaId;
  final Value<String> nama;
  final Value<String> jenisKelamin;
  final Value<String> tanggalLahir;
  final Value<String> status;
  final Value<String> statusRiwayatImunisasi;
  final Value<String> dataJson;
  final Value<int> version;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const AnakLokalCompanion({
    this.id = const Value.absent(),
    this.keluargaId = const Value.absent(),
    this.nama = const Value.absent(),
    this.jenisKelamin = const Value.absent(),
    this.tanggalLahir = const Value.absent(),
    this.status = const Value.absent(),
    this.statusRiwayatImunisasi = const Value.absent(),
    this.dataJson = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnakLokalCompanion.insert({
    required String id,
    this.keluargaId = const Value.absent(),
    required String nama,
    this.jenisKelamin = const Value.absent(),
    required String tanggalLahir,
    this.status = const Value.absent(),
    this.statusRiwayatImunisasi = const Value.absent(),
    this.dataJson = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nama = Value(nama),
       tanggalLahir = Value(tanggalLahir);
  static Insertable<AnakRow> custom({
    Expression<String>? id,
    Expression<String>? keluargaId,
    Expression<String>? nama,
    Expression<String>? jenisKelamin,
    Expression<String>? tanggalLahir,
    Expression<String>? status,
    Expression<String>? statusRiwayatImunisasi,
    Expression<String>? dataJson,
    Expression<int>? version,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (keluargaId != null) 'keluarga_id': keluargaId,
      if (nama != null) 'nama': nama,
      if (jenisKelamin != null) 'jenis_kelamin': jenisKelamin,
      if (tanggalLahir != null) 'tanggal_lahir': tanggalLahir,
      if (status != null) 'status': status,
      if (statusRiwayatImunisasi != null)
        'status_riwayat_imunisasi': statusRiwayatImunisasi,
      if (dataJson != null) 'data_json': dataJson,
      if (version != null) 'version': version,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnakLokalCompanion copyWith({
    Value<String>? id,
    Value<String>? keluargaId,
    Value<String>? nama,
    Value<String>? jenisKelamin,
    Value<String>? tanggalLahir,
    Value<String>? status,
    Value<String>? statusRiwayatImunisasi,
    Value<String>? dataJson,
    Value<int>? version,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return AnakLokalCompanion(
      id: id ?? this.id,
      keluargaId: keluargaId ?? this.keluargaId,
      nama: nama ?? this.nama,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      status: status ?? this.status,
      statusRiwayatImunisasi:
          statusRiwayatImunisasi ?? this.statusRiwayatImunisasi,
      dataJson: dataJson ?? this.dataJson,
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (keluargaId.present) {
      map['keluarga_id'] = Variable<String>(keluargaId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (jenisKelamin.present) {
      map['jenis_kelamin'] = Variable<String>(jenisKelamin.value);
    }
    if (tanggalLahir.present) {
      map['tanggal_lahir'] = Variable<String>(tanggalLahir.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (statusRiwayatImunisasi.present) {
      map['status_riwayat_imunisasi'] = Variable<String>(
        statusRiwayatImunisasi.value,
      );
    }
    if (dataJson.present) {
      map['data_json'] = Variable<String>(dataJson.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnakLokalCompanion(')
          ..write('id: $id, ')
          ..write('keluargaId: $keluargaId, ')
          ..write('nama: $nama, ')
          ..write('jenisKelamin: $jenisKelamin, ')
          ..write('tanggalLahir: $tanggalLahir, ')
          ..write('status: $status, ')
          ..write('statusRiwayatImunisasi: $statusRiwayatImunisasi, ')
          ..write('dataJson: $dataJson, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendaftaranLokalTable extends PendaftaranLokal
    with TableInfo<$PendaftaranLokalTable, PendaftaranRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendaftaranLokalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jadwalIdMeta = const VerificationMeta(
    'jadwalId',
  );
  @override
  late final GeneratedColumn<String> jadwalId = GeneratedColumn<String>(
    'jadwal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anakIdMeta = const VerificationMeta('anakId');
  @override
  late final GeneratedColumn<String> anakId = GeneratedColumn<String>(
    'anak_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusKehadiranMeta = const VerificationMeta(
    'statusKehadiran',
  );
  @override
  late final GeneratedColumn<String> statusKehadiran = GeneratedColumn<String>(
    'status_kehadiran',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('terdaftar'),
  );
  static const VerificationMeta _sumberMeta = const VerificationMeta('sumber');
  @override
  late final GeneratedColumn<String> sumber = GeneratedColumn<String>(
    'sumber',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mandiri'),
  );
  static const VerificationMeta _nomorAntreanMeta = const VerificationMeta(
    'nomorAntrean',
  );
  @override
  late final GeneratedColumn<int> nomorAntrean = GeneratedColumn<int>(
    'nomor_antrean',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waktuCheckinMeta = const VerificationMeta(
    'waktuCheckin',
  );
  @override
  late final GeneratedColumn<String> waktuCheckin = GeneratedColumn<String>(
    'waktu_checkin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    jadwalId,
    anakId,
    statusKehadiran,
    sumber,
    nomorAntrean,
    waktuCheckin,
    version,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pendaftaran_lokal';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendaftaranRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('jadwal_id')) {
      context.handle(
        _jadwalIdMeta,
        jadwalId.isAcceptableOrUnknown(data['jadwal_id']!, _jadwalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_jadwalIdMeta);
    }
    if (data.containsKey('anak_id')) {
      context.handle(
        _anakIdMeta,
        anakId.isAcceptableOrUnknown(data['anak_id']!, _anakIdMeta),
      );
    } else if (isInserting) {
      context.missing(_anakIdMeta);
    }
    if (data.containsKey('status_kehadiran')) {
      context.handle(
        _statusKehadiranMeta,
        statusKehadiran.isAcceptableOrUnknown(
          data['status_kehadiran']!,
          _statusKehadiranMeta,
        ),
      );
    }
    if (data.containsKey('sumber')) {
      context.handle(
        _sumberMeta,
        sumber.isAcceptableOrUnknown(data['sumber']!, _sumberMeta),
      );
    }
    if (data.containsKey('nomor_antrean')) {
      context.handle(
        _nomorAntreanMeta,
        nomorAntrean.isAcceptableOrUnknown(
          data['nomor_antrean']!,
          _nomorAntreanMeta,
        ),
      );
    }
    if (data.containsKey('waktu_checkin')) {
      context.handle(
        _waktuCheckinMeta,
        waktuCheckin.isAcceptableOrUnknown(
          data['waktu_checkin']!,
          _waktuCheckinMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendaftaranRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendaftaranRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      jadwalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jadwal_id'],
      )!,
      anakId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anak_id'],
      )!,
      statusKehadiran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_kehadiran'],
      )!,
      sumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sumber'],
      )!,
      nomorAntrean: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nomor_antrean'],
      ),
      waktuCheckin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}waktu_checkin'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PendaftaranLokalTable createAlias(String alias) {
    return $PendaftaranLokalTable(attachedDatabase, alias);
  }
}

class PendaftaranRow extends DataClass implements Insertable<PendaftaranRow> {
  final String id;
  final String jadwalId;
  final String anakId;
  final String statusKehadiran;
  final String sumber;
  final int? nomorAntrean;
  final String? waktuCheckin;
  final int version;
  final String updatedAt;
  const PendaftaranRow({
    required this.id,
    required this.jadwalId,
    required this.anakId,
    required this.statusKehadiran,
    required this.sumber,
    this.nomorAntrean,
    this.waktuCheckin,
    required this.version,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['jadwal_id'] = Variable<String>(jadwalId);
    map['anak_id'] = Variable<String>(anakId);
    map['status_kehadiran'] = Variable<String>(statusKehadiran);
    map['sumber'] = Variable<String>(sumber);
    if (!nullToAbsent || nomorAntrean != null) {
      map['nomor_antrean'] = Variable<int>(nomorAntrean);
    }
    if (!nullToAbsent || waktuCheckin != null) {
      map['waktu_checkin'] = Variable<String>(waktuCheckin);
    }
    map['version'] = Variable<int>(version);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  PendaftaranLokalCompanion toCompanion(bool nullToAbsent) {
    return PendaftaranLokalCompanion(
      id: Value(id),
      jadwalId: Value(jadwalId),
      anakId: Value(anakId),
      statusKehadiran: Value(statusKehadiran),
      sumber: Value(sumber),
      nomorAntrean: nomorAntrean == null && nullToAbsent
          ? const Value.absent()
          : Value(nomorAntrean),
      waktuCheckin: waktuCheckin == null && nullToAbsent
          ? const Value.absent()
          : Value(waktuCheckin),
      version: Value(version),
      updatedAt: Value(updatedAt),
    );
  }

  factory PendaftaranRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendaftaranRow(
      id: serializer.fromJson<String>(json['id']),
      jadwalId: serializer.fromJson<String>(json['jadwalId']),
      anakId: serializer.fromJson<String>(json['anakId']),
      statusKehadiran: serializer.fromJson<String>(json['statusKehadiran']),
      sumber: serializer.fromJson<String>(json['sumber']),
      nomorAntrean: serializer.fromJson<int?>(json['nomorAntrean']),
      waktuCheckin: serializer.fromJson<String?>(json['waktuCheckin']),
      version: serializer.fromJson<int>(json['version']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'jadwalId': serializer.toJson<String>(jadwalId),
      'anakId': serializer.toJson<String>(anakId),
      'statusKehadiran': serializer.toJson<String>(statusKehadiran),
      'sumber': serializer.toJson<String>(sumber),
      'nomorAntrean': serializer.toJson<int?>(nomorAntrean),
      'waktuCheckin': serializer.toJson<String?>(waktuCheckin),
      'version': serializer.toJson<int>(version),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  PendaftaranRow copyWith({
    String? id,
    String? jadwalId,
    String? anakId,
    String? statusKehadiran,
    String? sumber,
    Value<int?> nomorAntrean = const Value.absent(),
    Value<String?> waktuCheckin = const Value.absent(),
    int? version,
    String? updatedAt,
  }) => PendaftaranRow(
    id: id ?? this.id,
    jadwalId: jadwalId ?? this.jadwalId,
    anakId: anakId ?? this.anakId,
    statusKehadiran: statusKehadiran ?? this.statusKehadiran,
    sumber: sumber ?? this.sumber,
    nomorAntrean: nomorAntrean.present ? nomorAntrean.value : this.nomorAntrean,
    waktuCheckin: waktuCheckin.present ? waktuCheckin.value : this.waktuCheckin,
    version: version ?? this.version,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PendaftaranRow copyWithCompanion(PendaftaranLokalCompanion data) {
    return PendaftaranRow(
      id: data.id.present ? data.id.value : this.id,
      jadwalId: data.jadwalId.present ? data.jadwalId.value : this.jadwalId,
      anakId: data.anakId.present ? data.anakId.value : this.anakId,
      statusKehadiran: data.statusKehadiran.present
          ? data.statusKehadiran.value
          : this.statusKehadiran,
      sumber: data.sumber.present ? data.sumber.value : this.sumber,
      nomorAntrean: data.nomorAntrean.present
          ? data.nomorAntrean.value
          : this.nomorAntrean,
      waktuCheckin: data.waktuCheckin.present
          ? data.waktuCheckin.value
          : this.waktuCheckin,
      version: data.version.present ? data.version.value : this.version,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendaftaranRow(')
          ..write('id: $id, ')
          ..write('jadwalId: $jadwalId, ')
          ..write('anakId: $anakId, ')
          ..write('statusKehadiran: $statusKehadiran, ')
          ..write('sumber: $sumber, ')
          ..write('nomorAntrean: $nomorAntrean, ')
          ..write('waktuCheckin: $waktuCheckin, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    jadwalId,
    anakId,
    statusKehadiran,
    sumber,
    nomorAntrean,
    waktuCheckin,
    version,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendaftaranRow &&
          other.id == this.id &&
          other.jadwalId == this.jadwalId &&
          other.anakId == this.anakId &&
          other.statusKehadiran == this.statusKehadiran &&
          other.sumber == this.sumber &&
          other.nomorAntrean == this.nomorAntrean &&
          other.waktuCheckin == this.waktuCheckin &&
          other.version == this.version &&
          other.updatedAt == this.updatedAt);
}

class PendaftaranLokalCompanion extends UpdateCompanion<PendaftaranRow> {
  final Value<String> id;
  final Value<String> jadwalId;
  final Value<String> anakId;
  final Value<String> statusKehadiran;
  final Value<String> sumber;
  final Value<int?> nomorAntrean;
  final Value<String?> waktuCheckin;
  final Value<int> version;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const PendaftaranLokalCompanion({
    this.id = const Value.absent(),
    this.jadwalId = const Value.absent(),
    this.anakId = const Value.absent(),
    this.statusKehadiran = const Value.absent(),
    this.sumber = const Value.absent(),
    this.nomorAntrean = const Value.absent(),
    this.waktuCheckin = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendaftaranLokalCompanion.insert({
    required String id,
    required String jadwalId,
    required String anakId,
    this.statusKehadiran = const Value.absent(),
    this.sumber = const Value.absent(),
    this.nomorAntrean = const Value.absent(),
    this.waktuCheckin = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       jadwalId = Value(jadwalId),
       anakId = Value(anakId);
  static Insertable<PendaftaranRow> custom({
    Expression<String>? id,
    Expression<String>? jadwalId,
    Expression<String>? anakId,
    Expression<String>? statusKehadiran,
    Expression<String>? sumber,
    Expression<int>? nomorAntrean,
    Expression<String>? waktuCheckin,
    Expression<int>? version,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jadwalId != null) 'jadwal_id': jadwalId,
      if (anakId != null) 'anak_id': anakId,
      if (statusKehadiran != null) 'status_kehadiran': statusKehadiran,
      if (sumber != null) 'sumber': sumber,
      if (nomorAntrean != null) 'nomor_antrean': nomorAntrean,
      if (waktuCheckin != null) 'waktu_checkin': waktuCheckin,
      if (version != null) 'version': version,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendaftaranLokalCompanion copyWith({
    Value<String>? id,
    Value<String>? jadwalId,
    Value<String>? anakId,
    Value<String>? statusKehadiran,
    Value<String>? sumber,
    Value<int?>? nomorAntrean,
    Value<String?>? waktuCheckin,
    Value<int>? version,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return PendaftaranLokalCompanion(
      id: id ?? this.id,
      jadwalId: jadwalId ?? this.jadwalId,
      anakId: anakId ?? this.anakId,
      statusKehadiran: statusKehadiran ?? this.statusKehadiran,
      sumber: sumber ?? this.sumber,
      nomorAntrean: nomorAntrean ?? this.nomorAntrean,
      waktuCheckin: waktuCheckin ?? this.waktuCheckin,
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (jadwalId.present) {
      map['jadwal_id'] = Variable<String>(jadwalId.value);
    }
    if (anakId.present) {
      map['anak_id'] = Variable<String>(anakId.value);
    }
    if (statusKehadiran.present) {
      map['status_kehadiran'] = Variable<String>(statusKehadiran.value);
    }
    if (sumber.present) {
      map['sumber'] = Variable<String>(sumber.value);
    }
    if (nomorAntrean.present) {
      map['nomor_antrean'] = Variable<int>(nomorAntrean.value);
    }
    if (waktuCheckin.present) {
      map['waktu_checkin'] = Variable<String>(waktuCheckin.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendaftaranLokalCompanion(')
          ..write('id: $id, ')
          ..write('jadwalId: $jadwalId, ')
          ..write('anakId: $anakId, ')
          ..write('statusKehadiran: $statusKehadiran, ')
          ..write('sumber: $sumber, ')
          ..write('nomorAntrean: $nomorAntrean, ')
          ..write('waktuCheckin: $waktuCheckin, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PengukuranLokalTable extends PengukuranLokal
    with TableInfo<$PengukuranLokalTable, PengukuranRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PengukuranLokalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendaftaranIdMeta = const VerificationMeta(
    'pendaftaranId',
  );
  @override
  late final GeneratedColumn<String> pendaftaranId = GeneratedColumn<String>(
    'pendaftaran_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anakIdMeta = const VerificationMeta('anakId');
  @override
  late final GeneratedColumn<String> anakId = GeneratedColumn<String>(
    'anak_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalUkurMeta = const VerificationMeta(
    'tanggalUkur',
  );
  @override
  late final GeneratedColumn<String> tanggalUkur = GeneratedColumn<String>(
    'tanggal_ukur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bbKgMeta = const VerificationMeta('bbKg');
  @override
  late final GeneratedColumn<double> bbKg = GeneratedColumn<double>(
    'bb_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tbCmMeta = const VerificationMeta('tbCm');
  @override
  late final GeneratedColumn<double> tbCm = GeneratedColumn<double>(
    'tb_cm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caraUkurMeta = const VerificationMeta(
    'caraUkur',
  );
  @override
  late final GeneratedColumn<String> caraUkur = GeneratedColumn<String>(
    'cara_ukur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lingkarKepalaCmMeta = const VerificationMeta(
    'lingkarKepalaCm',
  );
  @override
  late final GeneratedColumn<double> lingkarKepalaCm = GeneratedColumn<double>(
    'lingkar_kepala_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lilaCmMeta = const VerificationMeta('lilaCm');
  @override
  late final GeneratedColumn<double> lilaCm = GeneratedColumn<double>(
    'lila_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keluhanMeta = const VerificationMeta(
    'keluhan',
  );
  @override
  late final GeneratedColumn<String> keluhan = GeneratedColumn<String>(
    'keluhan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sedangSakitMeta = const VerificationMeta(
    'sedangSakit',
  );
  @override
  late final GeneratedColumn<bool> sedangSakit = GeneratedColumn<bool>(
    'sedang_sakit',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sedang_sakit" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _asiEksklusifMeta = const VerificationMeta(
    'asiEksklusif',
  );
  @override
  late final GeneratedColumn<bool> asiEksklusif = GeneratedColumn<bool>(
    'asi_eksklusif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("asi_eksklusif" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _peringatanValidasiMeta =
      const VerificationMeta('peringatanValidasi');
  @override
  late final GeneratedColumn<String> peringatanValidasi =
      GeneratedColumn<String>(
        'peringatan_validasi',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _statusDataMeta = const VerificationMeta(
    'statusData',
  );
  @override
  late final GeneratedColumn<String> statusData = GeneratedColumn<String>(
    'status_data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(StatusLokal.pending),
  );
  static const VerificationMeta _statusServerMeta = const VerificationMeta(
    'statusServer',
  );
  @override
  late final GeneratedColumn<String> statusServer = GeneratedColumn<String>(
    'status_server',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pesanSyncMeta = const VerificationMeta(
    'pesanSync',
  );
  @override
  late final GeneratedColumn<String> pesanSync = GeneratedColumn<String>(
    'pesan_sync',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataServerJsonMeta = const VerificationMeta(
    'dataServerJson',
  );
  @override
  late final GeneratedColumn<String> dataServerJson = GeneratedColumn<String>(
    'data_server_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diubahLokalMeta = const VerificationMeta(
    'diubahLokal',
  );
  @override
  late final GeneratedColumn<int> diubahLokal = GeneratedColumn<int>(
    'diubah_lokal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pendaftaranId,
    anakId,
    tanggalUkur,
    bbKg,
    tbCm,
    caraUkur,
    lingkarKepalaCm,
    lilaCm,
    keluhan,
    sedangSakit,
    asiEksklusif,
    catatan,
    peringatanValidasi,
    version,
    statusData,
    statusServer,
    pesanSync,
    dataServerJson,
    diubahLokal,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pengukuran_lokal';
  @override
  VerificationContext validateIntegrity(
    Insertable<PengukuranRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pendaftaran_id')) {
      context.handle(
        _pendaftaranIdMeta,
        pendaftaranId.isAcceptableOrUnknown(
          data['pendaftaran_id']!,
          _pendaftaranIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pendaftaranIdMeta);
    }
    if (data.containsKey('anak_id')) {
      context.handle(
        _anakIdMeta,
        anakId.isAcceptableOrUnknown(data['anak_id']!, _anakIdMeta),
      );
    } else if (isInserting) {
      context.missing(_anakIdMeta);
    }
    if (data.containsKey('tanggal_ukur')) {
      context.handle(
        _tanggalUkurMeta,
        tanggalUkur.isAcceptableOrUnknown(
          data['tanggal_ukur']!,
          _tanggalUkurMeta,
        ),
      );
    }
    if (data.containsKey('bb_kg')) {
      context.handle(
        _bbKgMeta,
        bbKg.isAcceptableOrUnknown(data['bb_kg']!, _bbKgMeta),
      );
    } else if (isInserting) {
      context.missing(_bbKgMeta);
    }
    if (data.containsKey('tb_cm')) {
      context.handle(
        _tbCmMeta,
        tbCm.isAcceptableOrUnknown(data['tb_cm']!, _tbCmMeta),
      );
    } else if (isInserting) {
      context.missing(_tbCmMeta);
    }
    if (data.containsKey('cara_ukur')) {
      context.handle(
        _caraUkurMeta,
        caraUkur.isAcceptableOrUnknown(data['cara_ukur']!, _caraUkurMeta),
      );
    }
    if (data.containsKey('lingkar_kepala_cm')) {
      context.handle(
        _lingkarKepalaCmMeta,
        lingkarKepalaCm.isAcceptableOrUnknown(
          data['lingkar_kepala_cm']!,
          _lingkarKepalaCmMeta,
        ),
      );
    }
    if (data.containsKey('lila_cm')) {
      context.handle(
        _lilaCmMeta,
        lilaCm.isAcceptableOrUnknown(data['lila_cm']!, _lilaCmMeta),
      );
    }
    if (data.containsKey('keluhan')) {
      context.handle(
        _keluhanMeta,
        keluhan.isAcceptableOrUnknown(data['keluhan']!, _keluhanMeta),
      );
    }
    if (data.containsKey('sedang_sakit')) {
      context.handle(
        _sedangSakitMeta,
        sedangSakit.isAcceptableOrUnknown(
          data['sedang_sakit']!,
          _sedangSakitMeta,
        ),
      );
    }
    if (data.containsKey('asi_eksklusif')) {
      context.handle(
        _asiEksklusifMeta,
        asiEksklusif.isAcceptableOrUnknown(
          data['asi_eksklusif']!,
          _asiEksklusifMeta,
        ),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('peringatan_validasi')) {
      context.handle(
        _peringatanValidasiMeta,
        peringatanValidasi.isAcceptableOrUnknown(
          data['peringatan_validasi']!,
          _peringatanValidasiMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('status_data')) {
      context.handle(
        _statusDataMeta,
        statusData.isAcceptableOrUnknown(data['status_data']!, _statusDataMeta),
      );
    }
    if (data.containsKey('status_server')) {
      context.handle(
        _statusServerMeta,
        statusServer.isAcceptableOrUnknown(
          data['status_server']!,
          _statusServerMeta,
        ),
      );
    }
    if (data.containsKey('pesan_sync')) {
      context.handle(
        _pesanSyncMeta,
        pesanSync.isAcceptableOrUnknown(data['pesan_sync']!, _pesanSyncMeta),
      );
    }
    if (data.containsKey('data_server_json')) {
      context.handle(
        _dataServerJsonMeta,
        dataServerJson.isAcceptableOrUnknown(
          data['data_server_json']!,
          _dataServerJsonMeta,
        ),
      );
    }
    if (data.containsKey('diubah_lokal')) {
      context.handle(
        _diubahLokalMeta,
        diubahLokal.isAcceptableOrUnknown(
          data['diubah_lokal']!,
          _diubahLokalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diubahLokalMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PengukuranRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PengukuranRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      pendaftaranId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pendaftaran_id'],
      )!,
      anakId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anak_id'],
      )!,
      tanggalUkur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal_ukur'],
      )!,
      bbKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bb_kg'],
      )!,
      tbCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tb_cm'],
      )!,
      caraUkur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cara_ukur'],
      )!,
      lingkarKepalaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lingkar_kepala_cm'],
      ),
      lilaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lila_cm'],
      ),
      keluhan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keluhan'],
      )!,
      sedangSakit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sedang_sakit'],
      )!,
      asiEksklusif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}asi_eksklusif'],
      )!,
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      )!,
      peringatanValidasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peringatan_validasi'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      statusData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_data'],
      )!,
      statusServer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_server'],
      ),
      pesanSync: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pesan_sync'],
      ),
      dataServerJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_server_json'],
      ),
      diubahLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diubah_lokal'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PengukuranLokalTable createAlias(String alias) {
    return $PengukuranLokalTable(attachedDatabase, alias);
  }
}

class PengukuranRow extends DataClass implements Insertable<PengukuranRow> {
  final String id;
  final String pendaftaranId;
  final String anakId;
  final String tanggalUkur;
  final double bbKg;
  final double tbCm;
  final String caraUkur;
  final double? lingkarKepalaCm;
  final double? lilaCm;
  final String keluhan;
  final bool sedangSakit;
  final bool asiEksklusif;
  final String catatan;
  final String peringatanValidasi;
  final int version;
  final String statusData;
  final String? statusServer;
  final String? pesanSync;
  final String? dataServerJson;
  final int diubahLokal;
  final String updatedAt;
  const PengukuranRow({
    required this.id,
    required this.pendaftaranId,
    required this.anakId,
    required this.tanggalUkur,
    required this.bbKg,
    required this.tbCm,
    required this.caraUkur,
    this.lingkarKepalaCm,
    this.lilaCm,
    required this.keluhan,
    required this.sedangSakit,
    required this.asiEksklusif,
    required this.catatan,
    required this.peringatanValidasi,
    required this.version,
    required this.statusData,
    this.statusServer,
    this.pesanSync,
    this.dataServerJson,
    required this.diubahLokal,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pendaftaran_id'] = Variable<String>(pendaftaranId);
    map['anak_id'] = Variable<String>(anakId);
    map['tanggal_ukur'] = Variable<String>(tanggalUkur);
    map['bb_kg'] = Variable<double>(bbKg);
    map['tb_cm'] = Variable<double>(tbCm);
    map['cara_ukur'] = Variable<String>(caraUkur);
    if (!nullToAbsent || lingkarKepalaCm != null) {
      map['lingkar_kepala_cm'] = Variable<double>(lingkarKepalaCm);
    }
    if (!nullToAbsent || lilaCm != null) {
      map['lila_cm'] = Variable<double>(lilaCm);
    }
    map['keluhan'] = Variable<String>(keluhan);
    map['sedang_sakit'] = Variable<bool>(sedangSakit);
    map['asi_eksklusif'] = Variable<bool>(asiEksklusif);
    map['catatan'] = Variable<String>(catatan);
    map['peringatan_validasi'] = Variable<String>(peringatanValidasi);
    map['version'] = Variable<int>(version);
    map['status_data'] = Variable<String>(statusData);
    if (!nullToAbsent || statusServer != null) {
      map['status_server'] = Variable<String>(statusServer);
    }
    if (!nullToAbsent || pesanSync != null) {
      map['pesan_sync'] = Variable<String>(pesanSync);
    }
    if (!nullToAbsent || dataServerJson != null) {
      map['data_server_json'] = Variable<String>(dataServerJson);
    }
    map['diubah_lokal'] = Variable<int>(diubahLokal);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  PengukuranLokalCompanion toCompanion(bool nullToAbsent) {
    return PengukuranLokalCompanion(
      id: Value(id),
      pendaftaranId: Value(pendaftaranId),
      anakId: Value(anakId),
      tanggalUkur: Value(tanggalUkur),
      bbKg: Value(bbKg),
      tbCm: Value(tbCm),
      caraUkur: Value(caraUkur),
      lingkarKepalaCm: lingkarKepalaCm == null && nullToAbsent
          ? const Value.absent()
          : Value(lingkarKepalaCm),
      lilaCm: lilaCm == null && nullToAbsent
          ? const Value.absent()
          : Value(lilaCm),
      keluhan: Value(keluhan),
      sedangSakit: Value(sedangSakit),
      asiEksklusif: Value(asiEksklusif),
      catatan: Value(catatan),
      peringatanValidasi: Value(peringatanValidasi),
      version: Value(version),
      statusData: Value(statusData),
      statusServer: statusServer == null && nullToAbsent
          ? const Value.absent()
          : Value(statusServer),
      pesanSync: pesanSync == null && nullToAbsent
          ? const Value.absent()
          : Value(pesanSync),
      dataServerJson: dataServerJson == null && nullToAbsent
          ? const Value.absent()
          : Value(dataServerJson),
      diubahLokal: Value(diubahLokal),
      updatedAt: Value(updatedAt),
    );
  }

  factory PengukuranRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PengukuranRow(
      id: serializer.fromJson<String>(json['id']),
      pendaftaranId: serializer.fromJson<String>(json['pendaftaranId']),
      anakId: serializer.fromJson<String>(json['anakId']),
      tanggalUkur: serializer.fromJson<String>(json['tanggalUkur']),
      bbKg: serializer.fromJson<double>(json['bbKg']),
      tbCm: serializer.fromJson<double>(json['tbCm']),
      caraUkur: serializer.fromJson<String>(json['caraUkur']),
      lingkarKepalaCm: serializer.fromJson<double?>(json['lingkarKepalaCm']),
      lilaCm: serializer.fromJson<double?>(json['lilaCm']),
      keluhan: serializer.fromJson<String>(json['keluhan']),
      sedangSakit: serializer.fromJson<bool>(json['sedangSakit']),
      asiEksklusif: serializer.fromJson<bool>(json['asiEksklusif']),
      catatan: serializer.fromJson<String>(json['catatan']),
      peringatanValidasi: serializer.fromJson<String>(
        json['peringatanValidasi'],
      ),
      version: serializer.fromJson<int>(json['version']),
      statusData: serializer.fromJson<String>(json['statusData']),
      statusServer: serializer.fromJson<String?>(json['statusServer']),
      pesanSync: serializer.fromJson<String?>(json['pesanSync']),
      dataServerJson: serializer.fromJson<String?>(json['dataServerJson']),
      diubahLokal: serializer.fromJson<int>(json['diubahLokal']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'pendaftaranId': serializer.toJson<String>(pendaftaranId),
      'anakId': serializer.toJson<String>(anakId),
      'tanggalUkur': serializer.toJson<String>(tanggalUkur),
      'bbKg': serializer.toJson<double>(bbKg),
      'tbCm': serializer.toJson<double>(tbCm),
      'caraUkur': serializer.toJson<String>(caraUkur),
      'lingkarKepalaCm': serializer.toJson<double?>(lingkarKepalaCm),
      'lilaCm': serializer.toJson<double?>(lilaCm),
      'keluhan': serializer.toJson<String>(keluhan),
      'sedangSakit': serializer.toJson<bool>(sedangSakit),
      'asiEksklusif': serializer.toJson<bool>(asiEksklusif),
      'catatan': serializer.toJson<String>(catatan),
      'peringatanValidasi': serializer.toJson<String>(peringatanValidasi),
      'version': serializer.toJson<int>(version),
      'statusData': serializer.toJson<String>(statusData),
      'statusServer': serializer.toJson<String?>(statusServer),
      'pesanSync': serializer.toJson<String?>(pesanSync),
      'dataServerJson': serializer.toJson<String?>(dataServerJson),
      'diubahLokal': serializer.toJson<int>(diubahLokal),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  PengukuranRow copyWith({
    String? id,
    String? pendaftaranId,
    String? anakId,
    String? tanggalUkur,
    double? bbKg,
    double? tbCm,
    String? caraUkur,
    Value<double?> lingkarKepalaCm = const Value.absent(),
    Value<double?> lilaCm = const Value.absent(),
    String? keluhan,
    bool? sedangSakit,
    bool? asiEksklusif,
    String? catatan,
    String? peringatanValidasi,
    int? version,
    String? statusData,
    Value<String?> statusServer = const Value.absent(),
    Value<String?> pesanSync = const Value.absent(),
    Value<String?> dataServerJson = const Value.absent(),
    int? diubahLokal,
    String? updatedAt,
  }) => PengukuranRow(
    id: id ?? this.id,
    pendaftaranId: pendaftaranId ?? this.pendaftaranId,
    anakId: anakId ?? this.anakId,
    tanggalUkur: tanggalUkur ?? this.tanggalUkur,
    bbKg: bbKg ?? this.bbKg,
    tbCm: tbCm ?? this.tbCm,
    caraUkur: caraUkur ?? this.caraUkur,
    lingkarKepalaCm: lingkarKepalaCm.present
        ? lingkarKepalaCm.value
        : this.lingkarKepalaCm,
    lilaCm: lilaCm.present ? lilaCm.value : this.lilaCm,
    keluhan: keluhan ?? this.keluhan,
    sedangSakit: sedangSakit ?? this.sedangSakit,
    asiEksklusif: asiEksklusif ?? this.asiEksklusif,
    catatan: catatan ?? this.catatan,
    peringatanValidasi: peringatanValidasi ?? this.peringatanValidasi,
    version: version ?? this.version,
    statusData: statusData ?? this.statusData,
    statusServer: statusServer.present ? statusServer.value : this.statusServer,
    pesanSync: pesanSync.present ? pesanSync.value : this.pesanSync,
    dataServerJson: dataServerJson.present
        ? dataServerJson.value
        : this.dataServerJson,
    diubahLokal: diubahLokal ?? this.diubahLokal,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PengukuranRow copyWithCompanion(PengukuranLokalCompanion data) {
    return PengukuranRow(
      id: data.id.present ? data.id.value : this.id,
      pendaftaranId: data.pendaftaranId.present
          ? data.pendaftaranId.value
          : this.pendaftaranId,
      anakId: data.anakId.present ? data.anakId.value : this.anakId,
      tanggalUkur: data.tanggalUkur.present
          ? data.tanggalUkur.value
          : this.tanggalUkur,
      bbKg: data.bbKg.present ? data.bbKg.value : this.bbKg,
      tbCm: data.tbCm.present ? data.tbCm.value : this.tbCm,
      caraUkur: data.caraUkur.present ? data.caraUkur.value : this.caraUkur,
      lingkarKepalaCm: data.lingkarKepalaCm.present
          ? data.lingkarKepalaCm.value
          : this.lingkarKepalaCm,
      lilaCm: data.lilaCm.present ? data.lilaCm.value : this.lilaCm,
      keluhan: data.keluhan.present ? data.keluhan.value : this.keluhan,
      sedangSakit: data.sedangSakit.present
          ? data.sedangSakit.value
          : this.sedangSakit,
      asiEksklusif: data.asiEksklusif.present
          ? data.asiEksklusif.value
          : this.asiEksklusif,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      peringatanValidasi: data.peringatanValidasi.present
          ? data.peringatanValidasi.value
          : this.peringatanValidasi,
      version: data.version.present ? data.version.value : this.version,
      statusData: data.statusData.present
          ? data.statusData.value
          : this.statusData,
      statusServer: data.statusServer.present
          ? data.statusServer.value
          : this.statusServer,
      pesanSync: data.pesanSync.present ? data.pesanSync.value : this.pesanSync,
      dataServerJson: data.dataServerJson.present
          ? data.dataServerJson.value
          : this.dataServerJson,
      diubahLokal: data.diubahLokal.present
          ? data.diubahLokal.value
          : this.diubahLokal,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PengukuranRow(')
          ..write('id: $id, ')
          ..write('pendaftaranId: $pendaftaranId, ')
          ..write('anakId: $anakId, ')
          ..write('tanggalUkur: $tanggalUkur, ')
          ..write('bbKg: $bbKg, ')
          ..write('tbCm: $tbCm, ')
          ..write('caraUkur: $caraUkur, ')
          ..write('lingkarKepalaCm: $lingkarKepalaCm, ')
          ..write('lilaCm: $lilaCm, ')
          ..write('keluhan: $keluhan, ')
          ..write('sedangSakit: $sedangSakit, ')
          ..write('asiEksklusif: $asiEksklusif, ')
          ..write('catatan: $catatan, ')
          ..write('peringatanValidasi: $peringatanValidasi, ')
          ..write('version: $version, ')
          ..write('statusData: $statusData, ')
          ..write('statusServer: $statusServer, ')
          ..write('pesanSync: $pesanSync, ')
          ..write('dataServerJson: $dataServerJson, ')
          ..write('diubahLokal: $diubahLokal, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    pendaftaranId,
    anakId,
    tanggalUkur,
    bbKg,
    tbCm,
    caraUkur,
    lingkarKepalaCm,
    lilaCm,
    keluhan,
    sedangSakit,
    asiEksklusif,
    catatan,
    peringatanValidasi,
    version,
    statusData,
    statusServer,
    pesanSync,
    dataServerJson,
    diubahLokal,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PengukuranRow &&
          other.id == this.id &&
          other.pendaftaranId == this.pendaftaranId &&
          other.anakId == this.anakId &&
          other.tanggalUkur == this.tanggalUkur &&
          other.bbKg == this.bbKg &&
          other.tbCm == this.tbCm &&
          other.caraUkur == this.caraUkur &&
          other.lingkarKepalaCm == this.lingkarKepalaCm &&
          other.lilaCm == this.lilaCm &&
          other.keluhan == this.keluhan &&
          other.sedangSakit == this.sedangSakit &&
          other.asiEksklusif == this.asiEksklusif &&
          other.catatan == this.catatan &&
          other.peringatanValidasi == this.peringatanValidasi &&
          other.version == this.version &&
          other.statusData == this.statusData &&
          other.statusServer == this.statusServer &&
          other.pesanSync == this.pesanSync &&
          other.dataServerJson == this.dataServerJson &&
          other.diubahLokal == this.diubahLokal &&
          other.updatedAt == this.updatedAt);
}

class PengukuranLokalCompanion extends UpdateCompanion<PengukuranRow> {
  final Value<String> id;
  final Value<String> pendaftaranId;
  final Value<String> anakId;
  final Value<String> tanggalUkur;
  final Value<double> bbKg;
  final Value<double> tbCm;
  final Value<String> caraUkur;
  final Value<double?> lingkarKepalaCm;
  final Value<double?> lilaCm;
  final Value<String> keluhan;
  final Value<bool> sedangSakit;
  final Value<bool> asiEksklusif;
  final Value<String> catatan;
  final Value<String> peringatanValidasi;
  final Value<int> version;
  final Value<String> statusData;
  final Value<String?> statusServer;
  final Value<String?> pesanSync;
  final Value<String?> dataServerJson;
  final Value<int> diubahLokal;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const PengukuranLokalCompanion({
    this.id = const Value.absent(),
    this.pendaftaranId = const Value.absent(),
    this.anakId = const Value.absent(),
    this.tanggalUkur = const Value.absent(),
    this.bbKg = const Value.absent(),
    this.tbCm = const Value.absent(),
    this.caraUkur = const Value.absent(),
    this.lingkarKepalaCm = const Value.absent(),
    this.lilaCm = const Value.absent(),
    this.keluhan = const Value.absent(),
    this.sedangSakit = const Value.absent(),
    this.asiEksklusif = const Value.absent(),
    this.catatan = const Value.absent(),
    this.peringatanValidasi = const Value.absent(),
    this.version = const Value.absent(),
    this.statusData = const Value.absent(),
    this.statusServer = const Value.absent(),
    this.pesanSync = const Value.absent(),
    this.dataServerJson = const Value.absent(),
    this.diubahLokal = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PengukuranLokalCompanion.insert({
    required String id,
    required String pendaftaranId,
    required String anakId,
    this.tanggalUkur = const Value.absent(),
    required double bbKg,
    required double tbCm,
    this.caraUkur = const Value.absent(),
    this.lingkarKepalaCm = const Value.absent(),
    this.lilaCm = const Value.absent(),
    this.keluhan = const Value.absent(),
    this.sedangSakit = const Value.absent(),
    this.asiEksklusif = const Value.absent(),
    this.catatan = const Value.absent(),
    this.peringatanValidasi = const Value.absent(),
    this.version = const Value.absent(),
    this.statusData = const Value.absent(),
    this.statusServer = const Value.absent(),
    this.pesanSync = const Value.absent(),
    this.dataServerJson = const Value.absent(),
    required int diubahLokal,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       pendaftaranId = Value(pendaftaranId),
       anakId = Value(anakId),
       bbKg = Value(bbKg),
       tbCm = Value(tbCm),
       diubahLokal = Value(diubahLokal);
  static Insertable<PengukuranRow> custom({
    Expression<String>? id,
    Expression<String>? pendaftaranId,
    Expression<String>? anakId,
    Expression<String>? tanggalUkur,
    Expression<double>? bbKg,
    Expression<double>? tbCm,
    Expression<String>? caraUkur,
    Expression<double>? lingkarKepalaCm,
    Expression<double>? lilaCm,
    Expression<String>? keluhan,
    Expression<bool>? sedangSakit,
    Expression<bool>? asiEksklusif,
    Expression<String>? catatan,
    Expression<String>? peringatanValidasi,
    Expression<int>? version,
    Expression<String>? statusData,
    Expression<String>? statusServer,
    Expression<String>? pesanSync,
    Expression<String>? dataServerJson,
    Expression<int>? diubahLokal,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pendaftaranId != null) 'pendaftaran_id': pendaftaranId,
      if (anakId != null) 'anak_id': anakId,
      if (tanggalUkur != null) 'tanggal_ukur': tanggalUkur,
      if (bbKg != null) 'bb_kg': bbKg,
      if (tbCm != null) 'tb_cm': tbCm,
      if (caraUkur != null) 'cara_ukur': caraUkur,
      if (lingkarKepalaCm != null) 'lingkar_kepala_cm': lingkarKepalaCm,
      if (lilaCm != null) 'lila_cm': lilaCm,
      if (keluhan != null) 'keluhan': keluhan,
      if (sedangSakit != null) 'sedang_sakit': sedangSakit,
      if (asiEksklusif != null) 'asi_eksklusif': asiEksklusif,
      if (catatan != null) 'catatan': catatan,
      if (peringatanValidasi != null) 'peringatan_validasi': peringatanValidasi,
      if (version != null) 'version': version,
      if (statusData != null) 'status_data': statusData,
      if (statusServer != null) 'status_server': statusServer,
      if (pesanSync != null) 'pesan_sync': pesanSync,
      if (dataServerJson != null) 'data_server_json': dataServerJson,
      if (diubahLokal != null) 'diubah_lokal': diubahLokal,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PengukuranLokalCompanion copyWith({
    Value<String>? id,
    Value<String>? pendaftaranId,
    Value<String>? anakId,
    Value<String>? tanggalUkur,
    Value<double>? bbKg,
    Value<double>? tbCm,
    Value<String>? caraUkur,
    Value<double?>? lingkarKepalaCm,
    Value<double?>? lilaCm,
    Value<String>? keluhan,
    Value<bool>? sedangSakit,
    Value<bool>? asiEksklusif,
    Value<String>? catatan,
    Value<String>? peringatanValidasi,
    Value<int>? version,
    Value<String>? statusData,
    Value<String?>? statusServer,
    Value<String?>? pesanSync,
    Value<String?>? dataServerJson,
    Value<int>? diubahLokal,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return PengukuranLokalCompanion(
      id: id ?? this.id,
      pendaftaranId: pendaftaranId ?? this.pendaftaranId,
      anakId: anakId ?? this.anakId,
      tanggalUkur: tanggalUkur ?? this.tanggalUkur,
      bbKg: bbKg ?? this.bbKg,
      tbCm: tbCm ?? this.tbCm,
      caraUkur: caraUkur ?? this.caraUkur,
      lingkarKepalaCm: lingkarKepalaCm ?? this.lingkarKepalaCm,
      lilaCm: lilaCm ?? this.lilaCm,
      keluhan: keluhan ?? this.keluhan,
      sedangSakit: sedangSakit ?? this.sedangSakit,
      asiEksklusif: asiEksklusif ?? this.asiEksklusif,
      catatan: catatan ?? this.catatan,
      peringatanValidasi: peringatanValidasi ?? this.peringatanValidasi,
      version: version ?? this.version,
      statusData: statusData ?? this.statusData,
      statusServer: statusServer ?? this.statusServer,
      pesanSync: pesanSync ?? this.pesanSync,
      dataServerJson: dataServerJson ?? this.dataServerJson,
      diubahLokal: diubahLokal ?? this.diubahLokal,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (pendaftaranId.present) {
      map['pendaftaran_id'] = Variable<String>(pendaftaranId.value);
    }
    if (anakId.present) {
      map['anak_id'] = Variable<String>(anakId.value);
    }
    if (tanggalUkur.present) {
      map['tanggal_ukur'] = Variable<String>(tanggalUkur.value);
    }
    if (bbKg.present) {
      map['bb_kg'] = Variable<double>(bbKg.value);
    }
    if (tbCm.present) {
      map['tb_cm'] = Variable<double>(tbCm.value);
    }
    if (caraUkur.present) {
      map['cara_ukur'] = Variable<String>(caraUkur.value);
    }
    if (lingkarKepalaCm.present) {
      map['lingkar_kepala_cm'] = Variable<double>(lingkarKepalaCm.value);
    }
    if (lilaCm.present) {
      map['lila_cm'] = Variable<double>(lilaCm.value);
    }
    if (keluhan.present) {
      map['keluhan'] = Variable<String>(keluhan.value);
    }
    if (sedangSakit.present) {
      map['sedang_sakit'] = Variable<bool>(sedangSakit.value);
    }
    if (asiEksklusif.present) {
      map['asi_eksklusif'] = Variable<bool>(asiEksklusif.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (peringatanValidasi.present) {
      map['peringatan_validasi'] = Variable<String>(peringatanValidasi.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (statusData.present) {
      map['status_data'] = Variable<String>(statusData.value);
    }
    if (statusServer.present) {
      map['status_server'] = Variable<String>(statusServer.value);
    }
    if (pesanSync.present) {
      map['pesan_sync'] = Variable<String>(pesanSync.value);
    }
    if (dataServerJson.present) {
      map['data_server_json'] = Variable<String>(dataServerJson.value);
    }
    if (diubahLokal.present) {
      map['diubah_lokal'] = Variable<int>(diubahLokal.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PengukuranLokalCompanion(')
          ..write('id: $id, ')
          ..write('pendaftaranId: $pendaftaranId, ')
          ..write('anakId: $anakId, ')
          ..write('tanggalUkur: $tanggalUkur, ')
          ..write('bbKg: $bbKg, ')
          ..write('tbCm: $tbCm, ')
          ..write('caraUkur: $caraUkur, ')
          ..write('lingkarKepalaCm: $lingkarKepalaCm, ')
          ..write('lilaCm: $lilaCm, ')
          ..write('keluhan: $keluhan, ')
          ..write('sedangSakit: $sedangSakit, ')
          ..write('asiEksklusif: $asiEksklusif, ')
          ..write('catatan: $catatan, ')
          ..write('peringatanValidasi: $peringatanValidasi, ')
          ..write('version: $version, ')
          ..write('statusData: $statusData, ')
          ..write('statusServer: $statusServer, ')
          ..write('pesanSync: $pesanSync, ')
          ..write('dataServerJson: $dataServerJson, ')
          ..write('diubahLokal: $diubahLokal, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PemeriksaanLokalTable extends PemeriksaanLokal
    with TableInfo<$PemeriksaanLokalTable, PemeriksaanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PemeriksaanLokalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendaftaranIdMeta = const VerificationMeta(
    'pendaftaranId',
  );
  @override
  late final GeneratedColumn<String> pendaftaranId = GeneratedColumn<String>(
    'pendaftaran_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isiJsonMeta = const VerificationMeta(
    'isiJson',
  );
  @override
  late final GeneratedColumn<String> isiJson = GeneratedColumn<String>(
    'isi_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _paketServerJsonMeta = const VerificationMeta(
    'paketServerJson',
  );
  @override
  late final GeneratedColumn<String> paketServerJson = GeneratedColumn<String>(
    'paket_server_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _statusDataMeta = const VerificationMeta(
    'statusData',
  );
  @override
  late final GeneratedColumn<String> statusData = GeneratedColumn<String>(
    'status_data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(StatusLokal.pending),
  );
  static const VerificationMeta _statusServerMeta = const VerificationMeta(
    'statusServer',
  );
  @override
  late final GeneratedColumn<String> statusServer = GeneratedColumn<String>(
    'status_server',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pesanSyncMeta = const VerificationMeta(
    'pesanSync',
  );
  @override
  late final GeneratedColumn<String> pesanSync = GeneratedColumn<String>(
    'pesan_sync',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diubahLokalMeta = const VerificationMeta(
    'diubahLokal',
  );
  @override
  late final GeneratedColumn<int> diubahLokal = GeneratedColumn<int>(
    'diubah_lokal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pendaftaranId,
    isiJson,
    paketServerJson,
    version,
    statusData,
    statusServer,
    pesanSync,
    diubahLokal,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pemeriksaan_lokal';
  @override
  VerificationContext validateIntegrity(
    Insertable<PemeriksaanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pendaftaran_id')) {
      context.handle(
        _pendaftaranIdMeta,
        pendaftaranId.isAcceptableOrUnknown(
          data['pendaftaran_id']!,
          _pendaftaranIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pendaftaranIdMeta);
    }
    if (data.containsKey('isi_json')) {
      context.handle(
        _isiJsonMeta,
        isiJson.isAcceptableOrUnknown(data['isi_json']!, _isiJsonMeta),
      );
    }
    if (data.containsKey('paket_server_json')) {
      context.handle(
        _paketServerJsonMeta,
        paketServerJson.isAcceptableOrUnknown(
          data['paket_server_json']!,
          _paketServerJsonMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('status_data')) {
      context.handle(
        _statusDataMeta,
        statusData.isAcceptableOrUnknown(data['status_data']!, _statusDataMeta),
      );
    }
    if (data.containsKey('status_server')) {
      context.handle(
        _statusServerMeta,
        statusServer.isAcceptableOrUnknown(
          data['status_server']!,
          _statusServerMeta,
        ),
      );
    }
    if (data.containsKey('pesan_sync')) {
      context.handle(
        _pesanSyncMeta,
        pesanSync.isAcceptableOrUnknown(data['pesan_sync']!, _pesanSyncMeta),
      );
    }
    if (data.containsKey('diubah_lokal')) {
      context.handle(
        _diubahLokalMeta,
        diubahLokal.isAcceptableOrUnknown(
          data['diubah_lokal']!,
          _diubahLokalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diubahLokalMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PemeriksaanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PemeriksaanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      pendaftaranId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pendaftaran_id'],
      )!,
      isiJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}isi_json'],
      )!,
      paketServerJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paket_server_json'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      statusData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_data'],
      )!,
      statusServer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_server'],
      ),
      pesanSync: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pesan_sync'],
      ),
      diubahLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diubah_lokal'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PemeriksaanLokalTable createAlias(String alias) {
    return $PemeriksaanLokalTable(attachedDatabase, alias);
  }
}

class PemeriksaanRow extends DataClass implements Insertable<PemeriksaanRow> {
  final String id;
  final String pendaftaranId;
  final String isiJson;
  final String? paketServerJson;
  final int version;
  final String statusData;
  final String? statusServer;
  final String? pesanSync;
  final int diubahLokal;
  final String updatedAt;
  const PemeriksaanRow({
    required this.id,
    required this.pendaftaranId,
    required this.isiJson,
    this.paketServerJson,
    required this.version,
    required this.statusData,
    this.statusServer,
    this.pesanSync,
    required this.diubahLokal,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pendaftaran_id'] = Variable<String>(pendaftaranId);
    map['isi_json'] = Variable<String>(isiJson);
    if (!nullToAbsent || paketServerJson != null) {
      map['paket_server_json'] = Variable<String>(paketServerJson);
    }
    map['version'] = Variable<int>(version);
    map['status_data'] = Variable<String>(statusData);
    if (!nullToAbsent || statusServer != null) {
      map['status_server'] = Variable<String>(statusServer);
    }
    if (!nullToAbsent || pesanSync != null) {
      map['pesan_sync'] = Variable<String>(pesanSync);
    }
    map['diubah_lokal'] = Variable<int>(diubahLokal);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  PemeriksaanLokalCompanion toCompanion(bool nullToAbsent) {
    return PemeriksaanLokalCompanion(
      id: Value(id),
      pendaftaranId: Value(pendaftaranId),
      isiJson: Value(isiJson),
      paketServerJson: paketServerJson == null && nullToAbsent
          ? const Value.absent()
          : Value(paketServerJson),
      version: Value(version),
      statusData: Value(statusData),
      statusServer: statusServer == null && nullToAbsent
          ? const Value.absent()
          : Value(statusServer),
      pesanSync: pesanSync == null && nullToAbsent
          ? const Value.absent()
          : Value(pesanSync),
      diubahLokal: Value(diubahLokal),
      updatedAt: Value(updatedAt),
    );
  }

  factory PemeriksaanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PemeriksaanRow(
      id: serializer.fromJson<String>(json['id']),
      pendaftaranId: serializer.fromJson<String>(json['pendaftaranId']),
      isiJson: serializer.fromJson<String>(json['isiJson']),
      paketServerJson: serializer.fromJson<String?>(json['paketServerJson']),
      version: serializer.fromJson<int>(json['version']),
      statusData: serializer.fromJson<String>(json['statusData']),
      statusServer: serializer.fromJson<String?>(json['statusServer']),
      pesanSync: serializer.fromJson<String?>(json['pesanSync']),
      diubahLokal: serializer.fromJson<int>(json['diubahLokal']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'pendaftaranId': serializer.toJson<String>(pendaftaranId),
      'isiJson': serializer.toJson<String>(isiJson),
      'paketServerJson': serializer.toJson<String?>(paketServerJson),
      'version': serializer.toJson<int>(version),
      'statusData': serializer.toJson<String>(statusData),
      'statusServer': serializer.toJson<String?>(statusServer),
      'pesanSync': serializer.toJson<String?>(pesanSync),
      'diubahLokal': serializer.toJson<int>(diubahLokal),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  PemeriksaanRow copyWith({
    String? id,
    String? pendaftaranId,
    String? isiJson,
    Value<String?> paketServerJson = const Value.absent(),
    int? version,
    String? statusData,
    Value<String?> statusServer = const Value.absent(),
    Value<String?> pesanSync = const Value.absent(),
    int? diubahLokal,
    String? updatedAt,
  }) => PemeriksaanRow(
    id: id ?? this.id,
    pendaftaranId: pendaftaranId ?? this.pendaftaranId,
    isiJson: isiJson ?? this.isiJson,
    paketServerJson: paketServerJson.present
        ? paketServerJson.value
        : this.paketServerJson,
    version: version ?? this.version,
    statusData: statusData ?? this.statusData,
    statusServer: statusServer.present ? statusServer.value : this.statusServer,
    pesanSync: pesanSync.present ? pesanSync.value : this.pesanSync,
    diubahLokal: diubahLokal ?? this.diubahLokal,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PemeriksaanRow copyWithCompanion(PemeriksaanLokalCompanion data) {
    return PemeriksaanRow(
      id: data.id.present ? data.id.value : this.id,
      pendaftaranId: data.pendaftaranId.present
          ? data.pendaftaranId.value
          : this.pendaftaranId,
      isiJson: data.isiJson.present ? data.isiJson.value : this.isiJson,
      paketServerJson: data.paketServerJson.present
          ? data.paketServerJson.value
          : this.paketServerJson,
      version: data.version.present ? data.version.value : this.version,
      statusData: data.statusData.present
          ? data.statusData.value
          : this.statusData,
      statusServer: data.statusServer.present
          ? data.statusServer.value
          : this.statusServer,
      pesanSync: data.pesanSync.present ? data.pesanSync.value : this.pesanSync,
      diubahLokal: data.diubahLokal.present
          ? data.diubahLokal.value
          : this.diubahLokal,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PemeriksaanRow(')
          ..write('id: $id, ')
          ..write('pendaftaranId: $pendaftaranId, ')
          ..write('isiJson: $isiJson, ')
          ..write('paketServerJson: $paketServerJson, ')
          ..write('version: $version, ')
          ..write('statusData: $statusData, ')
          ..write('statusServer: $statusServer, ')
          ..write('pesanSync: $pesanSync, ')
          ..write('diubahLokal: $diubahLokal, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pendaftaranId,
    isiJson,
    paketServerJson,
    version,
    statusData,
    statusServer,
    pesanSync,
    diubahLokal,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PemeriksaanRow &&
          other.id == this.id &&
          other.pendaftaranId == this.pendaftaranId &&
          other.isiJson == this.isiJson &&
          other.paketServerJson == this.paketServerJson &&
          other.version == this.version &&
          other.statusData == this.statusData &&
          other.statusServer == this.statusServer &&
          other.pesanSync == this.pesanSync &&
          other.diubahLokal == this.diubahLokal &&
          other.updatedAt == this.updatedAt);
}

class PemeriksaanLokalCompanion extends UpdateCompanion<PemeriksaanRow> {
  final Value<String> id;
  final Value<String> pendaftaranId;
  final Value<String> isiJson;
  final Value<String?> paketServerJson;
  final Value<int> version;
  final Value<String> statusData;
  final Value<String?> statusServer;
  final Value<String?> pesanSync;
  final Value<int> diubahLokal;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const PemeriksaanLokalCompanion({
    this.id = const Value.absent(),
    this.pendaftaranId = const Value.absent(),
    this.isiJson = const Value.absent(),
    this.paketServerJson = const Value.absent(),
    this.version = const Value.absent(),
    this.statusData = const Value.absent(),
    this.statusServer = const Value.absent(),
    this.pesanSync = const Value.absent(),
    this.diubahLokal = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PemeriksaanLokalCompanion.insert({
    required String id,
    required String pendaftaranId,
    this.isiJson = const Value.absent(),
    this.paketServerJson = const Value.absent(),
    this.version = const Value.absent(),
    this.statusData = const Value.absent(),
    this.statusServer = const Value.absent(),
    this.pesanSync = const Value.absent(),
    required int diubahLokal,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       pendaftaranId = Value(pendaftaranId),
       diubahLokal = Value(diubahLokal);
  static Insertable<PemeriksaanRow> custom({
    Expression<String>? id,
    Expression<String>? pendaftaranId,
    Expression<String>? isiJson,
    Expression<String>? paketServerJson,
    Expression<int>? version,
    Expression<String>? statusData,
    Expression<String>? statusServer,
    Expression<String>? pesanSync,
    Expression<int>? diubahLokal,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pendaftaranId != null) 'pendaftaran_id': pendaftaranId,
      if (isiJson != null) 'isi_json': isiJson,
      if (paketServerJson != null) 'paket_server_json': paketServerJson,
      if (version != null) 'version': version,
      if (statusData != null) 'status_data': statusData,
      if (statusServer != null) 'status_server': statusServer,
      if (pesanSync != null) 'pesan_sync': pesanSync,
      if (diubahLokal != null) 'diubah_lokal': diubahLokal,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PemeriksaanLokalCompanion copyWith({
    Value<String>? id,
    Value<String>? pendaftaranId,
    Value<String>? isiJson,
    Value<String?>? paketServerJson,
    Value<int>? version,
    Value<String>? statusData,
    Value<String?>? statusServer,
    Value<String?>? pesanSync,
    Value<int>? diubahLokal,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return PemeriksaanLokalCompanion(
      id: id ?? this.id,
      pendaftaranId: pendaftaranId ?? this.pendaftaranId,
      isiJson: isiJson ?? this.isiJson,
      paketServerJson: paketServerJson ?? this.paketServerJson,
      version: version ?? this.version,
      statusData: statusData ?? this.statusData,
      statusServer: statusServer ?? this.statusServer,
      pesanSync: pesanSync ?? this.pesanSync,
      diubahLokal: diubahLokal ?? this.diubahLokal,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (pendaftaranId.present) {
      map['pendaftaran_id'] = Variable<String>(pendaftaranId.value);
    }
    if (isiJson.present) {
      map['isi_json'] = Variable<String>(isiJson.value);
    }
    if (paketServerJson.present) {
      map['paket_server_json'] = Variable<String>(paketServerJson.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (statusData.present) {
      map['status_data'] = Variable<String>(statusData.value);
    }
    if (statusServer.present) {
      map['status_server'] = Variable<String>(statusServer.value);
    }
    if (pesanSync.present) {
      map['pesan_sync'] = Variable<String>(pesanSync.value);
    }
    if (diubahLokal.present) {
      map['diubah_lokal'] = Variable<int>(diubahLokal.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PemeriksaanLokalCompanion(')
          ..write('id: $id, ')
          ..write('pendaftaranId: $pendaftaranId, ')
          ..write('isiJson: $isiJson, ')
          ..write('paketServerJson: $paketServerJson, ')
          ..write('version: $version, ')
          ..write('statusData: $statusData, ')
          ..write('statusServer: $statusServer, ')
          ..write('pesanSync: $pesanSync, ')
          ..write('diubahLokal: $diubahLokal, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RujukanLokalTable extends RujukanLokal
    with TableInfo<$RujukanLokalTable, RujukanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RujukanLokalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anakIdMeta = const VerificationMeta('anakId');
  @override
  late final GeneratedColumn<String> anakId = GeneratedColumn<String>(
    'anak_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaAnakMeta = const VerificationMeta(
    'namaAnak',
  );
  @override
  late final GeneratedColumn<String> namaAnak = GeneratedColumn<String>(
    'nama_anak',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _nomorMeta = const VerificationMeta('nomor');
  @override
  late final GeneratedColumn<String> nomor = GeneratedColumn<String>(
    'nomor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _posyanduMeta = const VerificationMeta(
    'posyandu',
  );
  @override
  late final GeneratedColumn<String> posyandu = GeneratedColumn<String>(
    'posyandu',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(StatusRujukan.dirujuk),
  );
  static const VerificationMeta _keluhanMeta = const VerificationMeta(
    'keluhan',
  );
  @override
  late final GeneratedColumn<String> keluhan = GeneratedColumn<String>(
    'keluhan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _diagnosisMeta = const VerificationMeta(
    'diagnosis',
  );
  @override
  late final GeneratedColumn<String> diagnosis = GeneratedColumn<String>(
    'diagnosis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tindakanMeta = const VerificationMeta(
    'tindakan',
  );
  @override
  late final GeneratedColumn<String> tindakan = GeneratedColumn<String>(
    'tindakan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tujuanMeta = const VerificationMeta('tujuan');
  @override
  late final GeneratedColumn<String> tujuan = GeneratedColumn<String>(
    'tujuan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _detailServerJsonMeta = const VerificationMeta(
    'detailServerJson',
  );
  @override
  late final GeneratedColumn<String> detailServerJson = GeneratedColumn<String>(
    'detail_server_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _statusDataMeta = const VerificationMeta(
    'statusData',
  );
  @override
  late final GeneratedColumn<String> statusData = GeneratedColumn<String>(
    'status_data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(StatusLokal.pending),
  );
  static const VerificationMeta _statusServerMeta = const VerificationMeta(
    'statusServer',
  );
  @override
  late final GeneratedColumn<String> statusServer = GeneratedColumn<String>(
    'status_server',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pesanSyncMeta = const VerificationMeta(
    'pesanSync',
  );
  @override
  late final GeneratedColumn<String> pesanSync = GeneratedColumn<String>(
    'pesan_sync',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataServerJsonMeta = const VerificationMeta(
    'dataServerJson',
  );
  @override
  late final GeneratedColumn<String> dataServerJson = GeneratedColumn<String>(
    'data_server_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diubahLokalMeta = const VerificationMeta(
    'diubahLokal',
  );
  @override
  late final GeneratedColumn<int> diubahLokal = GeneratedColumn<int>(
    'diubah_lokal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    anakId,
    namaAnak,
    nomor,
    tanggal,
    posyandu,
    status,
    keluhan,
    diagnosis,
    tindakan,
    tujuan,
    detailServerJson,
    version,
    statusData,
    statusServer,
    pesanSync,
    dataServerJson,
    diubahLokal,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rujukan_lokal';
  @override
  VerificationContext validateIntegrity(
    Insertable<RujukanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('anak_id')) {
      context.handle(
        _anakIdMeta,
        anakId.isAcceptableOrUnknown(data['anak_id']!, _anakIdMeta),
      );
    } else if (isInserting) {
      context.missing(_anakIdMeta);
    }
    if (data.containsKey('nama_anak')) {
      context.handle(
        _namaAnakMeta,
        namaAnak.isAcceptableOrUnknown(data['nama_anak']!, _namaAnakMeta),
      );
    }
    if (data.containsKey('nomor')) {
      context.handle(
        _nomorMeta,
        nomor.isAcceptableOrUnknown(data['nomor']!, _nomorMeta),
      );
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('posyandu')) {
      context.handle(
        _posyanduMeta,
        posyandu.isAcceptableOrUnknown(data['posyandu']!, _posyanduMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('keluhan')) {
      context.handle(
        _keluhanMeta,
        keluhan.isAcceptableOrUnknown(data['keluhan']!, _keluhanMeta),
      );
    }
    if (data.containsKey('diagnosis')) {
      context.handle(
        _diagnosisMeta,
        diagnosis.isAcceptableOrUnknown(data['diagnosis']!, _diagnosisMeta),
      );
    }
    if (data.containsKey('tindakan')) {
      context.handle(
        _tindakanMeta,
        tindakan.isAcceptableOrUnknown(data['tindakan']!, _tindakanMeta),
      );
    }
    if (data.containsKey('tujuan')) {
      context.handle(
        _tujuanMeta,
        tujuan.isAcceptableOrUnknown(data['tujuan']!, _tujuanMeta),
      );
    }
    if (data.containsKey('detail_server_json')) {
      context.handle(
        _detailServerJsonMeta,
        detailServerJson.isAcceptableOrUnknown(
          data['detail_server_json']!,
          _detailServerJsonMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('status_data')) {
      context.handle(
        _statusDataMeta,
        statusData.isAcceptableOrUnknown(data['status_data']!, _statusDataMeta),
      );
    }
    if (data.containsKey('status_server')) {
      context.handle(
        _statusServerMeta,
        statusServer.isAcceptableOrUnknown(
          data['status_server']!,
          _statusServerMeta,
        ),
      );
    }
    if (data.containsKey('pesan_sync')) {
      context.handle(
        _pesanSyncMeta,
        pesanSync.isAcceptableOrUnknown(data['pesan_sync']!, _pesanSyncMeta),
      );
    }
    if (data.containsKey('data_server_json')) {
      context.handle(
        _dataServerJsonMeta,
        dataServerJson.isAcceptableOrUnknown(
          data['data_server_json']!,
          _dataServerJsonMeta,
        ),
      );
    }
    if (data.containsKey('diubah_lokal')) {
      context.handle(
        _diubahLokalMeta,
        diubahLokal.isAcceptableOrUnknown(
          data['diubah_lokal']!,
          _diubahLokalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diubahLokalMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RujukanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RujukanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      anakId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anak_id'],
      )!,
      namaAnak: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_anak'],
      )!,
      nomor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nomor'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal'],
      )!,
      posyandu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posyandu'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      keluhan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keluhan'],
      )!,
      diagnosis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diagnosis'],
      )!,
      tindakan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tindakan'],
      )!,
      tujuan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tujuan'],
      )!,
      detailServerJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail_server_json'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      statusData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_data'],
      )!,
      statusServer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_server'],
      ),
      pesanSync: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pesan_sync'],
      ),
      dataServerJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_server_json'],
      ),
      diubahLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diubah_lokal'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RujukanLokalTable createAlias(String alias) {
    return $RujukanLokalTable(attachedDatabase, alias);
  }
}

class RujukanRow extends DataClass implements Insertable<RujukanRow> {
  final String id;
  final String anakId;
  final String namaAnak;
  final String nomor;
  final String tanggal;
  final String posyandu;
  final String status;
  final String keluhan;
  final String diagnosis;
  final String tindakan;
  final String tujuan;
  final String? detailServerJson;
  final int version;
  final String statusData;
  final String? statusServer;
  final String? pesanSync;
  final String? dataServerJson;
  final int diubahLokal;
  final String updatedAt;
  const RujukanRow({
    required this.id,
    required this.anakId,
    required this.namaAnak,
    required this.nomor,
    required this.tanggal,
    required this.posyandu,
    required this.status,
    required this.keluhan,
    required this.diagnosis,
    required this.tindakan,
    required this.tujuan,
    this.detailServerJson,
    required this.version,
    required this.statusData,
    this.statusServer,
    this.pesanSync,
    this.dataServerJson,
    required this.diubahLokal,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['anak_id'] = Variable<String>(anakId);
    map['nama_anak'] = Variable<String>(namaAnak);
    map['nomor'] = Variable<String>(nomor);
    map['tanggal'] = Variable<String>(tanggal);
    map['posyandu'] = Variable<String>(posyandu);
    map['status'] = Variable<String>(status);
    map['keluhan'] = Variable<String>(keluhan);
    map['diagnosis'] = Variable<String>(diagnosis);
    map['tindakan'] = Variable<String>(tindakan);
    map['tujuan'] = Variable<String>(tujuan);
    if (!nullToAbsent || detailServerJson != null) {
      map['detail_server_json'] = Variable<String>(detailServerJson);
    }
    map['version'] = Variable<int>(version);
    map['status_data'] = Variable<String>(statusData);
    if (!nullToAbsent || statusServer != null) {
      map['status_server'] = Variable<String>(statusServer);
    }
    if (!nullToAbsent || pesanSync != null) {
      map['pesan_sync'] = Variable<String>(pesanSync);
    }
    if (!nullToAbsent || dataServerJson != null) {
      map['data_server_json'] = Variable<String>(dataServerJson);
    }
    map['diubah_lokal'] = Variable<int>(diubahLokal);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  RujukanLokalCompanion toCompanion(bool nullToAbsent) {
    return RujukanLokalCompanion(
      id: Value(id),
      anakId: Value(anakId),
      namaAnak: Value(namaAnak),
      nomor: Value(nomor),
      tanggal: Value(tanggal),
      posyandu: Value(posyandu),
      status: Value(status),
      keluhan: Value(keluhan),
      diagnosis: Value(diagnosis),
      tindakan: Value(tindakan),
      tujuan: Value(tujuan),
      detailServerJson: detailServerJson == null && nullToAbsent
          ? const Value.absent()
          : Value(detailServerJson),
      version: Value(version),
      statusData: Value(statusData),
      statusServer: statusServer == null && nullToAbsent
          ? const Value.absent()
          : Value(statusServer),
      pesanSync: pesanSync == null && nullToAbsent
          ? const Value.absent()
          : Value(pesanSync),
      dataServerJson: dataServerJson == null && nullToAbsent
          ? const Value.absent()
          : Value(dataServerJson),
      diubahLokal: Value(diubahLokal),
      updatedAt: Value(updatedAt),
    );
  }

  factory RujukanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RujukanRow(
      id: serializer.fromJson<String>(json['id']),
      anakId: serializer.fromJson<String>(json['anakId']),
      namaAnak: serializer.fromJson<String>(json['namaAnak']),
      nomor: serializer.fromJson<String>(json['nomor']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      posyandu: serializer.fromJson<String>(json['posyandu']),
      status: serializer.fromJson<String>(json['status']),
      keluhan: serializer.fromJson<String>(json['keluhan']),
      diagnosis: serializer.fromJson<String>(json['diagnosis']),
      tindakan: serializer.fromJson<String>(json['tindakan']),
      tujuan: serializer.fromJson<String>(json['tujuan']),
      detailServerJson: serializer.fromJson<String?>(json['detailServerJson']),
      version: serializer.fromJson<int>(json['version']),
      statusData: serializer.fromJson<String>(json['statusData']),
      statusServer: serializer.fromJson<String?>(json['statusServer']),
      pesanSync: serializer.fromJson<String?>(json['pesanSync']),
      dataServerJson: serializer.fromJson<String?>(json['dataServerJson']),
      diubahLokal: serializer.fromJson<int>(json['diubahLokal']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'anakId': serializer.toJson<String>(anakId),
      'namaAnak': serializer.toJson<String>(namaAnak),
      'nomor': serializer.toJson<String>(nomor),
      'tanggal': serializer.toJson<String>(tanggal),
      'posyandu': serializer.toJson<String>(posyandu),
      'status': serializer.toJson<String>(status),
      'keluhan': serializer.toJson<String>(keluhan),
      'diagnosis': serializer.toJson<String>(diagnosis),
      'tindakan': serializer.toJson<String>(tindakan),
      'tujuan': serializer.toJson<String>(tujuan),
      'detailServerJson': serializer.toJson<String?>(detailServerJson),
      'version': serializer.toJson<int>(version),
      'statusData': serializer.toJson<String>(statusData),
      'statusServer': serializer.toJson<String?>(statusServer),
      'pesanSync': serializer.toJson<String?>(pesanSync),
      'dataServerJson': serializer.toJson<String?>(dataServerJson),
      'diubahLokal': serializer.toJson<int>(diubahLokal),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  RujukanRow copyWith({
    String? id,
    String? anakId,
    String? namaAnak,
    String? nomor,
    String? tanggal,
    String? posyandu,
    String? status,
    String? keluhan,
    String? diagnosis,
    String? tindakan,
    String? tujuan,
    Value<String?> detailServerJson = const Value.absent(),
    int? version,
    String? statusData,
    Value<String?> statusServer = const Value.absent(),
    Value<String?> pesanSync = const Value.absent(),
    Value<String?> dataServerJson = const Value.absent(),
    int? diubahLokal,
    String? updatedAt,
  }) => RujukanRow(
    id: id ?? this.id,
    anakId: anakId ?? this.anakId,
    namaAnak: namaAnak ?? this.namaAnak,
    nomor: nomor ?? this.nomor,
    tanggal: tanggal ?? this.tanggal,
    posyandu: posyandu ?? this.posyandu,
    status: status ?? this.status,
    keluhan: keluhan ?? this.keluhan,
    diagnosis: diagnosis ?? this.diagnosis,
    tindakan: tindakan ?? this.tindakan,
    tujuan: tujuan ?? this.tujuan,
    detailServerJson: detailServerJson.present
        ? detailServerJson.value
        : this.detailServerJson,
    version: version ?? this.version,
    statusData: statusData ?? this.statusData,
    statusServer: statusServer.present ? statusServer.value : this.statusServer,
    pesanSync: pesanSync.present ? pesanSync.value : this.pesanSync,
    dataServerJson: dataServerJson.present
        ? dataServerJson.value
        : this.dataServerJson,
    diubahLokal: diubahLokal ?? this.diubahLokal,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RujukanRow copyWithCompanion(RujukanLokalCompanion data) {
    return RujukanRow(
      id: data.id.present ? data.id.value : this.id,
      anakId: data.anakId.present ? data.anakId.value : this.anakId,
      namaAnak: data.namaAnak.present ? data.namaAnak.value : this.namaAnak,
      nomor: data.nomor.present ? data.nomor.value : this.nomor,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      posyandu: data.posyandu.present ? data.posyandu.value : this.posyandu,
      status: data.status.present ? data.status.value : this.status,
      keluhan: data.keluhan.present ? data.keluhan.value : this.keluhan,
      diagnosis: data.diagnosis.present ? data.diagnosis.value : this.diagnosis,
      tindakan: data.tindakan.present ? data.tindakan.value : this.tindakan,
      tujuan: data.tujuan.present ? data.tujuan.value : this.tujuan,
      detailServerJson: data.detailServerJson.present
          ? data.detailServerJson.value
          : this.detailServerJson,
      version: data.version.present ? data.version.value : this.version,
      statusData: data.statusData.present
          ? data.statusData.value
          : this.statusData,
      statusServer: data.statusServer.present
          ? data.statusServer.value
          : this.statusServer,
      pesanSync: data.pesanSync.present ? data.pesanSync.value : this.pesanSync,
      dataServerJson: data.dataServerJson.present
          ? data.dataServerJson.value
          : this.dataServerJson,
      diubahLokal: data.diubahLokal.present
          ? data.diubahLokal.value
          : this.diubahLokal,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RujukanRow(')
          ..write('id: $id, ')
          ..write('anakId: $anakId, ')
          ..write('namaAnak: $namaAnak, ')
          ..write('nomor: $nomor, ')
          ..write('tanggal: $tanggal, ')
          ..write('posyandu: $posyandu, ')
          ..write('status: $status, ')
          ..write('keluhan: $keluhan, ')
          ..write('diagnosis: $diagnosis, ')
          ..write('tindakan: $tindakan, ')
          ..write('tujuan: $tujuan, ')
          ..write('detailServerJson: $detailServerJson, ')
          ..write('version: $version, ')
          ..write('statusData: $statusData, ')
          ..write('statusServer: $statusServer, ')
          ..write('pesanSync: $pesanSync, ')
          ..write('dataServerJson: $dataServerJson, ')
          ..write('diubahLokal: $diubahLokal, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    anakId,
    namaAnak,
    nomor,
    tanggal,
    posyandu,
    status,
    keluhan,
    diagnosis,
    tindakan,
    tujuan,
    detailServerJson,
    version,
    statusData,
    statusServer,
    pesanSync,
    dataServerJson,
    diubahLokal,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RujukanRow &&
          other.id == this.id &&
          other.anakId == this.anakId &&
          other.namaAnak == this.namaAnak &&
          other.nomor == this.nomor &&
          other.tanggal == this.tanggal &&
          other.posyandu == this.posyandu &&
          other.status == this.status &&
          other.keluhan == this.keluhan &&
          other.diagnosis == this.diagnosis &&
          other.tindakan == this.tindakan &&
          other.tujuan == this.tujuan &&
          other.detailServerJson == this.detailServerJson &&
          other.version == this.version &&
          other.statusData == this.statusData &&
          other.statusServer == this.statusServer &&
          other.pesanSync == this.pesanSync &&
          other.dataServerJson == this.dataServerJson &&
          other.diubahLokal == this.diubahLokal &&
          other.updatedAt == this.updatedAt);
}

class RujukanLokalCompanion extends UpdateCompanion<RujukanRow> {
  final Value<String> id;
  final Value<String> anakId;
  final Value<String> namaAnak;
  final Value<String> nomor;
  final Value<String> tanggal;
  final Value<String> posyandu;
  final Value<String> status;
  final Value<String> keluhan;
  final Value<String> diagnosis;
  final Value<String> tindakan;
  final Value<String> tujuan;
  final Value<String?> detailServerJson;
  final Value<int> version;
  final Value<String> statusData;
  final Value<String?> statusServer;
  final Value<String?> pesanSync;
  final Value<String?> dataServerJson;
  final Value<int> diubahLokal;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const RujukanLokalCompanion({
    this.id = const Value.absent(),
    this.anakId = const Value.absent(),
    this.namaAnak = const Value.absent(),
    this.nomor = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.posyandu = const Value.absent(),
    this.status = const Value.absent(),
    this.keluhan = const Value.absent(),
    this.diagnosis = const Value.absent(),
    this.tindakan = const Value.absent(),
    this.tujuan = const Value.absent(),
    this.detailServerJson = const Value.absent(),
    this.version = const Value.absent(),
    this.statusData = const Value.absent(),
    this.statusServer = const Value.absent(),
    this.pesanSync = const Value.absent(),
    this.dataServerJson = const Value.absent(),
    this.diubahLokal = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RujukanLokalCompanion.insert({
    required String id,
    required String anakId,
    this.namaAnak = const Value.absent(),
    this.nomor = const Value.absent(),
    required String tanggal,
    this.posyandu = const Value.absent(),
    this.status = const Value.absent(),
    this.keluhan = const Value.absent(),
    this.diagnosis = const Value.absent(),
    this.tindakan = const Value.absent(),
    this.tujuan = const Value.absent(),
    this.detailServerJson = const Value.absent(),
    this.version = const Value.absent(),
    this.statusData = const Value.absent(),
    this.statusServer = const Value.absent(),
    this.pesanSync = const Value.absent(),
    this.dataServerJson = const Value.absent(),
    required int diubahLokal,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       anakId = Value(anakId),
       tanggal = Value(tanggal),
       diubahLokal = Value(diubahLokal);
  static Insertable<RujukanRow> custom({
    Expression<String>? id,
    Expression<String>? anakId,
    Expression<String>? namaAnak,
    Expression<String>? nomor,
    Expression<String>? tanggal,
    Expression<String>? posyandu,
    Expression<String>? status,
    Expression<String>? keluhan,
    Expression<String>? diagnosis,
    Expression<String>? tindakan,
    Expression<String>? tujuan,
    Expression<String>? detailServerJson,
    Expression<int>? version,
    Expression<String>? statusData,
    Expression<String>? statusServer,
    Expression<String>? pesanSync,
    Expression<String>? dataServerJson,
    Expression<int>? diubahLokal,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (anakId != null) 'anak_id': anakId,
      if (namaAnak != null) 'nama_anak': namaAnak,
      if (nomor != null) 'nomor': nomor,
      if (tanggal != null) 'tanggal': tanggal,
      if (posyandu != null) 'posyandu': posyandu,
      if (status != null) 'status': status,
      if (keluhan != null) 'keluhan': keluhan,
      if (diagnosis != null) 'diagnosis': diagnosis,
      if (tindakan != null) 'tindakan': tindakan,
      if (tujuan != null) 'tujuan': tujuan,
      if (detailServerJson != null) 'detail_server_json': detailServerJson,
      if (version != null) 'version': version,
      if (statusData != null) 'status_data': statusData,
      if (statusServer != null) 'status_server': statusServer,
      if (pesanSync != null) 'pesan_sync': pesanSync,
      if (dataServerJson != null) 'data_server_json': dataServerJson,
      if (diubahLokal != null) 'diubah_lokal': diubahLokal,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RujukanLokalCompanion copyWith({
    Value<String>? id,
    Value<String>? anakId,
    Value<String>? namaAnak,
    Value<String>? nomor,
    Value<String>? tanggal,
    Value<String>? posyandu,
    Value<String>? status,
    Value<String>? keluhan,
    Value<String>? diagnosis,
    Value<String>? tindakan,
    Value<String>? tujuan,
    Value<String?>? detailServerJson,
    Value<int>? version,
    Value<String>? statusData,
    Value<String?>? statusServer,
    Value<String?>? pesanSync,
    Value<String?>? dataServerJson,
    Value<int>? diubahLokal,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return RujukanLokalCompanion(
      id: id ?? this.id,
      anakId: anakId ?? this.anakId,
      namaAnak: namaAnak ?? this.namaAnak,
      nomor: nomor ?? this.nomor,
      tanggal: tanggal ?? this.tanggal,
      posyandu: posyandu ?? this.posyandu,
      status: status ?? this.status,
      keluhan: keluhan ?? this.keluhan,
      diagnosis: diagnosis ?? this.diagnosis,
      tindakan: tindakan ?? this.tindakan,
      tujuan: tujuan ?? this.tujuan,
      detailServerJson: detailServerJson ?? this.detailServerJson,
      version: version ?? this.version,
      statusData: statusData ?? this.statusData,
      statusServer: statusServer ?? this.statusServer,
      pesanSync: pesanSync ?? this.pesanSync,
      dataServerJson: dataServerJson ?? this.dataServerJson,
      diubahLokal: diubahLokal ?? this.diubahLokal,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (anakId.present) {
      map['anak_id'] = Variable<String>(anakId.value);
    }
    if (namaAnak.present) {
      map['nama_anak'] = Variable<String>(namaAnak.value);
    }
    if (nomor.present) {
      map['nomor'] = Variable<String>(nomor.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<String>(tanggal.value);
    }
    if (posyandu.present) {
      map['posyandu'] = Variable<String>(posyandu.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (keluhan.present) {
      map['keluhan'] = Variable<String>(keluhan.value);
    }
    if (diagnosis.present) {
      map['diagnosis'] = Variable<String>(diagnosis.value);
    }
    if (tindakan.present) {
      map['tindakan'] = Variable<String>(tindakan.value);
    }
    if (tujuan.present) {
      map['tujuan'] = Variable<String>(tujuan.value);
    }
    if (detailServerJson.present) {
      map['detail_server_json'] = Variable<String>(detailServerJson.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (statusData.present) {
      map['status_data'] = Variable<String>(statusData.value);
    }
    if (statusServer.present) {
      map['status_server'] = Variable<String>(statusServer.value);
    }
    if (pesanSync.present) {
      map['pesan_sync'] = Variable<String>(pesanSync.value);
    }
    if (dataServerJson.present) {
      map['data_server_json'] = Variable<String>(dataServerJson.value);
    }
    if (diubahLokal.present) {
      map['diubah_lokal'] = Variable<int>(diubahLokal.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RujukanLokalCompanion(')
          ..write('id: $id, ')
          ..write('anakId: $anakId, ')
          ..write('namaAnak: $namaAnak, ')
          ..write('nomor: $nomor, ')
          ..write('tanggal: $tanggal, ')
          ..write('posyandu: $posyandu, ')
          ..write('status: $status, ')
          ..write('keluhan: $keluhan, ')
          ..write('diagnosis: $diagnosis, ')
          ..write('tindakan: $tindakan, ')
          ..write('tujuan: $tujuan, ')
          ..write('detailServerJson: $detailServerJson, ')
          ..write('version: $version, ')
          ..write('statusData: $statusData, ')
          ..write('statusServer: $statusServer, ')
          ..write('pesanSync: $pesanSync, ')
          ..write('dataServerJson: $dataServerJson, ')
          ..write('diubahLokal: $diubahLokal, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnakRujukanLokalTable extends AnakRujukanLokal
    with TableInfo<$AnakRujukanLokalTable, AnakRujukanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnakRujukanLokalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anakIdMeta = const VerificationMeta('anakId');
  @override
  late final GeneratedColumn<String> anakId = GeneratedColumn<String>(
    'anak_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataJsonMeta = const VerificationMeta(
    'dataJson',
  );
  @override
  late final GeneratedColumn<String> dataJson = GeneratedColumn<String>(
    'data_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _disimpanMeta = const VerificationMeta(
    'disimpan',
  );
  @override
  late final GeneratedColumn<int> disimpan = GeneratedColumn<int>(
    'disimpan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [anakId, dataJson, disimpan];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anak_rujukan_lokal';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnakRujukanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anak_id')) {
      context.handle(
        _anakIdMeta,
        anakId.isAcceptableOrUnknown(data['anak_id']!, _anakIdMeta),
      );
    } else if (isInserting) {
      context.missing(_anakIdMeta);
    }
    if (data.containsKey('data_json')) {
      context.handle(
        _dataJsonMeta,
        dataJson.isAcceptableOrUnknown(data['data_json']!, _dataJsonMeta),
      );
    }
    if (data.containsKey('disimpan')) {
      context.handle(
        _disimpanMeta,
        disimpan.isAcceptableOrUnknown(data['disimpan']!, _disimpanMeta),
      );
    } else if (isInserting) {
      context.missing(_disimpanMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anakId};
  @override
  AnakRujukanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnakRujukanRow(
      anakId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anak_id'],
      )!,
      dataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_json'],
      )!,
      disimpan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}disimpan'],
      )!,
    );
  }

  @override
  $AnakRujukanLokalTable createAlias(String alias) {
    return $AnakRujukanLokalTable(attachedDatabase, alias);
  }
}

class AnakRujukanRow extends DataClass implements Insertable<AnakRujukanRow> {
  final String anakId;
  final String dataJson;
  final int disimpan;
  const AnakRujukanRow({
    required this.anakId,
    required this.dataJson,
    required this.disimpan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anak_id'] = Variable<String>(anakId);
    map['data_json'] = Variable<String>(dataJson);
    map['disimpan'] = Variable<int>(disimpan);
    return map;
  }

  AnakRujukanLokalCompanion toCompanion(bool nullToAbsent) {
    return AnakRujukanLokalCompanion(
      anakId: Value(anakId),
      dataJson: Value(dataJson),
      disimpan: Value(disimpan),
    );
  }

  factory AnakRujukanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnakRujukanRow(
      anakId: serializer.fromJson<String>(json['anakId']),
      dataJson: serializer.fromJson<String>(json['dataJson']),
      disimpan: serializer.fromJson<int>(json['disimpan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anakId': serializer.toJson<String>(anakId),
      'dataJson': serializer.toJson<String>(dataJson),
      'disimpan': serializer.toJson<int>(disimpan),
    };
  }

  AnakRujukanRow copyWith({String? anakId, String? dataJson, int? disimpan}) =>
      AnakRujukanRow(
        anakId: anakId ?? this.anakId,
        dataJson: dataJson ?? this.dataJson,
        disimpan: disimpan ?? this.disimpan,
      );
  AnakRujukanRow copyWithCompanion(AnakRujukanLokalCompanion data) {
    return AnakRujukanRow(
      anakId: data.anakId.present ? data.anakId.value : this.anakId,
      dataJson: data.dataJson.present ? data.dataJson.value : this.dataJson,
      disimpan: data.disimpan.present ? data.disimpan.value : this.disimpan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnakRujukanRow(')
          ..write('anakId: $anakId, ')
          ..write('dataJson: $dataJson, ')
          ..write('disimpan: $disimpan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(anakId, dataJson, disimpan);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnakRujukanRow &&
          other.anakId == this.anakId &&
          other.dataJson == this.dataJson &&
          other.disimpan == this.disimpan);
}

class AnakRujukanLokalCompanion extends UpdateCompanion<AnakRujukanRow> {
  final Value<String> anakId;
  final Value<String> dataJson;
  final Value<int> disimpan;
  final Value<int> rowid;
  const AnakRujukanLokalCompanion({
    this.anakId = const Value.absent(),
    this.dataJson = const Value.absent(),
    this.disimpan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnakRujukanLokalCompanion.insert({
    required String anakId,
    this.dataJson = const Value.absent(),
    required int disimpan,
    this.rowid = const Value.absent(),
  }) : anakId = Value(anakId),
       disimpan = Value(disimpan);
  static Insertable<AnakRujukanRow> custom({
    Expression<String>? anakId,
    Expression<String>? dataJson,
    Expression<int>? disimpan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (anakId != null) 'anak_id': anakId,
      if (dataJson != null) 'data_json': dataJson,
      if (disimpan != null) 'disimpan': disimpan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnakRujukanLokalCompanion copyWith({
    Value<String>? anakId,
    Value<String>? dataJson,
    Value<int>? disimpan,
    Value<int>? rowid,
  }) {
    return AnakRujukanLokalCompanion(
      anakId: anakId ?? this.anakId,
      dataJson: dataJson ?? this.dataJson,
      disimpan: disimpan ?? this.disimpan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anakId.present) {
      map['anak_id'] = Variable<String>(anakId.value);
    }
    if (dataJson.present) {
      map['data_json'] = Variable<String>(dataJson.value);
    }
    if (disimpan.present) {
      map['disimpan'] = Variable<int>(disimpan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnakRujukanLokalCompanion(')
          ..write('anakId: $anakId, ')
          ..write('dataJson: $dataJson, ')
          ..write('disimpan: $disimpan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RiwayatAwalLokalTable extends RiwayatAwalLokal
    with TableInfo<$RiwayatAwalLokalTable, RiwayatAwalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RiwayatAwalLokalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anakIdMeta = const VerificationMeta('anakId');
  @override
  late final GeneratedColumn<String> anakId = GeneratedColumn<String>(
    'anak_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isiJsonMeta = const VerificationMeta(
    'isiJson',
  );
  @override
  late final GeneratedColumn<String> isiJson = GeneratedColumn<String>(
    'isi_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _statusDataMeta = const VerificationMeta(
    'statusData',
  );
  @override
  late final GeneratedColumn<String> statusData = GeneratedColumn<String>(
    'status_data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(StatusLokal.pending),
  );
  static const VerificationMeta _statusServerMeta = const VerificationMeta(
    'statusServer',
  );
  @override
  late final GeneratedColumn<String> statusServer = GeneratedColumn<String>(
    'status_server',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pesanSyncMeta = const VerificationMeta(
    'pesanSync',
  );
  @override
  late final GeneratedColumn<String> pesanSync = GeneratedColumn<String>(
    'pesan_sync',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataServerJsonMeta = const VerificationMeta(
    'dataServerJson',
  );
  @override
  late final GeneratedColumn<String> dataServerJson = GeneratedColumn<String>(
    'data_server_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diubahLokalMeta = const VerificationMeta(
    'diubahLokal',
  );
  @override
  late final GeneratedColumn<int> diubahLokal = GeneratedColumn<int>(
    'diubah_lokal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    anakId,
    isiJson,
    statusData,
    statusServer,
    pesanSync,
    dataServerJson,
    diubahLokal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'riwayat_awal_lokal';
  @override
  VerificationContext validateIntegrity(
    Insertable<RiwayatAwalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('anak_id')) {
      context.handle(
        _anakIdMeta,
        anakId.isAcceptableOrUnknown(data['anak_id']!, _anakIdMeta),
      );
    } else if (isInserting) {
      context.missing(_anakIdMeta);
    }
    if (data.containsKey('isi_json')) {
      context.handle(
        _isiJsonMeta,
        isiJson.isAcceptableOrUnknown(data['isi_json']!, _isiJsonMeta),
      );
    }
    if (data.containsKey('status_data')) {
      context.handle(
        _statusDataMeta,
        statusData.isAcceptableOrUnknown(data['status_data']!, _statusDataMeta),
      );
    }
    if (data.containsKey('status_server')) {
      context.handle(
        _statusServerMeta,
        statusServer.isAcceptableOrUnknown(
          data['status_server']!,
          _statusServerMeta,
        ),
      );
    }
    if (data.containsKey('pesan_sync')) {
      context.handle(
        _pesanSyncMeta,
        pesanSync.isAcceptableOrUnknown(data['pesan_sync']!, _pesanSyncMeta),
      );
    }
    if (data.containsKey('data_server_json')) {
      context.handle(
        _dataServerJsonMeta,
        dataServerJson.isAcceptableOrUnknown(
          data['data_server_json']!,
          _dataServerJsonMeta,
        ),
      );
    }
    if (data.containsKey('diubah_lokal')) {
      context.handle(
        _diubahLokalMeta,
        diubahLokal.isAcceptableOrUnknown(
          data['diubah_lokal']!,
          _diubahLokalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diubahLokalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RiwayatAwalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RiwayatAwalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      anakId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anak_id'],
      )!,
      isiJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}isi_json'],
      )!,
      statusData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_data'],
      )!,
      statusServer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_server'],
      ),
      pesanSync: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pesan_sync'],
      ),
      dataServerJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_server_json'],
      ),
      diubahLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diubah_lokal'],
      )!,
    );
  }

  @override
  $RiwayatAwalLokalTable createAlias(String alias) {
    return $RiwayatAwalLokalTable(attachedDatabase, alias);
  }
}

class RiwayatAwalRow extends DataClass implements Insertable<RiwayatAwalRow> {
  final String id;
  final String anakId;
  final String isiJson;
  final String statusData;
  final String? statusServer;
  final String? pesanSync;
  final String? dataServerJson;
  final int diubahLokal;
  const RiwayatAwalRow({
    required this.id,
    required this.anakId,
    required this.isiJson,
    required this.statusData,
    this.statusServer,
    this.pesanSync,
    this.dataServerJson,
    required this.diubahLokal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['anak_id'] = Variable<String>(anakId);
    map['isi_json'] = Variable<String>(isiJson);
    map['status_data'] = Variable<String>(statusData);
    if (!nullToAbsent || statusServer != null) {
      map['status_server'] = Variable<String>(statusServer);
    }
    if (!nullToAbsent || pesanSync != null) {
      map['pesan_sync'] = Variable<String>(pesanSync);
    }
    if (!nullToAbsent || dataServerJson != null) {
      map['data_server_json'] = Variable<String>(dataServerJson);
    }
    map['diubah_lokal'] = Variable<int>(diubahLokal);
    return map;
  }

  RiwayatAwalLokalCompanion toCompanion(bool nullToAbsent) {
    return RiwayatAwalLokalCompanion(
      id: Value(id),
      anakId: Value(anakId),
      isiJson: Value(isiJson),
      statusData: Value(statusData),
      statusServer: statusServer == null && nullToAbsent
          ? const Value.absent()
          : Value(statusServer),
      pesanSync: pesanSync == null && nullToAbsent
          ? const Value.absent()
          : Value(pesanSync),
      dataServerJson: dataServerJson == null && nullToAbsent
          ? const Value.absent()
          : Value(dataServerJson),
      diubahLokal: Value(diubahLokal),
    );
  }

  factory RiwayatAwalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RiwayatAwalRow(
      id: serializer.fromJson<String>(json['id']),
      anakId: serializer.fromJson<String>(json['anakId']),
      isiJson: serializer.fromJson<String>(json['isiJson']),
      statusData: serializer.fromJson<String>(json['statusData']),
      statusServer: serializer.fromJson<String?>(json['statusServer']),
      pesanSync: serializer.fromJson<String?>(json['pesanSync']),
      dataServerJson: serializer.fromJson<String?>(json['dataServerJson']),
      diubahLokal: serializer.fromJson<int>(json['diubahLokal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'anakId': serializer.toJson<String>(anakId),
      'isiJson': serializer.toJson<String>(isiJson),
      'statusData': serializer.toJson<String>(statusData),
      'statusServer': serializer.toJson<String?>(statusServer),
      'pesanSync': serializer.toJson<String?>(pesanSync),
      'dataServerJson': serializer.toJson<String?>(dataServerJson),
      'diubahLokal': serializer.toJson<int>(diubahLokal),
    };
  }

  RiwayatAwalRow copyWith({
    String? id,
    String? anakId,
    String? isiJson,
    String? statusData,
    Value<String?> statusServer = const Value.absent(),
    Value<String?> pesanSync = const Value.absent(),
    Value<String?> dataServerJson = const Value.absent(),
    int? diubahLokal,
  }) => RiwayatAwalRow(
    id: id ?? this.id,
    anakId: anakId ?? this.anakId,
    isiJson: isiJson ?? this.isiJson,
    statusData: statusData ?? this.statusData,
    statusServer: statusServer.present ? statusServer.value : this.statusServer,
    pesanSync: pesanSync.present ? pesanSync.value : this.pesanSync,
    dataServerJson: dataServerJson.present
        ? dataServerJson.value
        : this.dataServerJson,
    diubahLokal: diubahLokal ?? this.diubahLokal,
  );
  RiwayatAwalRow copyWithCompanion(RiwayatAwalLokalCompanion data) {
    return RiwayatAwalRow(
      id: data.id.present ? data.id.value : this.id,
      anakId: data.anakId.present ? data.anakId.value : this.anakId,
      isiJson: data.isiJson.present ? data.isiJson.value : this.isiJson,
      statusData: data.statusData.present
          ? data.statusData.value
          : this.statusData,
      statusServer: data.statusServer.present
          ? data.statusServer.value
          : this.statusServer,
      pesanSync: data.pesanSync.present ? data.pesanSync.value : this.pesanSync,
      dataServerJson: data.dataServerJson.present
          ? data.dataServerJson.value
          : this.dataServerJson,
      diubahLokal: data.diubahLokal.present
          ? data.diubahLokal.value
          : this.diubahLokal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RiwayatAwalRow(')
          ..write('id: $id, ')
          ..write('anakId: $anakId, ')
          ..write('isiJson: $isiJson, ')
          ..write('statusData: $statusData, ')
          ..write('statusServer: $statusServer, ')
          ..write('pesanSync: $pesanSync, ')
          ..write('dataServerJson: $dataServerJson, ')
          ..write('diubahLokal: $diubahLokal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    anakId,
    isiJson,
    statusData,
    statusServer,
    pesanSync,
    dataServerJson,
    diubahLokal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RiwayatAwalRow &&
          other.id == this.id &&
          other.anakId == this.anakId &&
          other.isiJson == this.isiJson &&
          other.statusData == this.statusData &&
          other.statusServer == this.statusServer &&
          other.pesanSync == this.pesanSync &&
          other.dataServerJson == this.dataServerJson &&
          other.diubahLokal == this.diubahLokal);
}

class RiwayatAwalLokalCompanion extends UpdateCompanion<RiwayatAwalRow> {
  final Value<String> id;
  final Value<String> anakId;
  final Value<String> isiJson;
  final Value<String> statusData;
  final Value<String?> statusServer;
  final Value<String?> pesanSync;
  final Value<String?> dataServerJson;
  final Value<int> diubahLokal;
  final Value<int> rowid;
  const RiwayatAwalLokalCompanion({
    this.id = const Value.absent(),
    this.anakId = const Value.absent(),
    this.isiJson = const Value.absent(),
    this.statusData = const Value.absent(),
    this.statusServer = const Value.absent(),
    this.pesanSync = const Value.absent(),
    this.dataServerJson = const Value.absent(),
    this.diubahLokal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RiwayatAwalLokalCompanion.insert({
    required String id,
    required String anakId,
    this.isiJson = const Value.absent(),
    this.statusData = const Value.absent(),
    this.statusServer = const Value.absent(),
    this.pesanSync = const Value.absent(),
    this.dataServerJson = const Value.absent(),
    required int diubahLokal,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       anakId = Value(anakId),
       diubahLokal = Value(diubahLokal);
  static Insertable<RiwayatAwalRow> custom({
    Expression<String>? id,
    Expression<String>? anakId,
    Expression<String>? isiJson,
    Expression<String>? statusData,
    Expression<String>? statusServer,
    Expression<String>? pesanSync,
    Expression<String>? dataServerJson,
    Expression<int>? diubahLokal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (anakId != null) 'anak_id': anakId,
      if (isiJson != null) 'isi_json': isiJson,
      if (statusData != null) 'status_data': statusData,
      if (statusServer != null) 'status_server': statusServer,
      if (pesanSync != null) 'pesan_sync': pesanSync,
      if (dataServerJson != null) 'data_server_json': dataServerJson,
      if (diubahLokal != null) 'diubah_lokal': diubahLokal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RiwayatAwalLokalCompanion copyWith({
    Value<String>? id,
    Value<String>? anakId,
    Value<String>? isiJson,
    Value<String>? statusData,
    Value<String?>? statusServer,
    Value<String?>? pesanSync,
    Value<String?>? dataServerJson,
    Value<int>? diubahLokal,
    Value<int>? rowid,
  }) {
    return RiwayatAwalLokalCompanion(
      id: id ?? this.id,
      anakId: anakId ?? this.anakId,
      isiJson: isiJson ?? this.isiJson,
      statusData: statusData ?? this.statusData,
      statusServer: statusServer ?? this.statusServer,
      pesanSync: pesanSync ?? this.pesanSync,
      dataServerJson: dataServerJson ?? this.dataServerJson,
      diubahLokal: diubahLokal ?? this.diubahLokal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (anakId.present) {
      map['anak_id'] = Variable<String>(anakId.value);
    }
    if (isiJson.present) {
      map['isi_json'] = Variable<String>(isiJson.value);
    }
    if (statusData.present) {
      map['status_data'] = Variable<String>(statusData.value);
    }
    if (statusServer.present) {
      map['status_server'] = Variable<String>(statusServer.value);
    }
    if (pesanSync.present) {
      map['pesan_sync'] = Variable<String>(pesanSync.value);
    }
    if (dataServerJson.present) {
      map['data_server_json'] = Variable<String>(dataServerJson.value);
    }
    if (diubahLokal.present) {
      map['diubah_lokal'] = Variable<int>(diubahLokal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RiwayatAwalLokalCompanion(')
          ..write('id: $id, ')
          ..write('anakId: $anakId, ')
          ..write('isiJson: $isiJson, ')
          ..write('statusData: $statusData, ')
          ..write('statusServer: $statusServer, ')
          ..write('pesanSync: $pesanSync, ')
          ..write('dataServerJson: $dataServerJson, ')
          ..write('diubahLokal: $diubahLokal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InfoSinkronTable extends InfoSinkron
    with TableInfo<$InfoSinkronTable, InfoSinkronRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InfoSinkronTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kunciMeta = const VerificationMeta('kunci');
  @override
  late final GeneratedColumn<String> kunci = GeneratedColumn<String>(
    'kunci',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nilaiMeta = const VerificationMeta('nilai');
  @override
  late final GeneratedColumn<String> nilai = GeneratedColumn<String>(
    'nilai',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kunci, nilai];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'info_sinkron';
  @override
  VerificationContext validateIntegrity(
    Insertable<InfoSinkronRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kunci')) {
      context.handle(
        _kunciMeta,
        kunci.isAcceptableOrUnknown(data['kunci']!, _kunciMeta),
      );
    } else if (isInserting) {
      context.missing(_kunciMeta);
    }
    if (data.containsKey('nilai')) {
      context.handle(
        _nilaiMeta,
        nilai.isAcceptableOrUnknown(data['nilai']!, _nilaiMeta),
      );
    } else if (isInserting) {
      context.missing(_nilaiMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kunci};
  @override
  InfoSinkronRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InfoSinkronRow(
      kunci: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kunci'],
      )!,
      nilai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nilai'],
      )!,
    );
  }

  @override
  $InfoSinkronTable createAlias(String alias) {
    return $InfoSinkronTable(attachedDatabase, alias);
  }
}

class InfoSinkronRow extends DataClass implements Insertable<InfoSinkronRow> {
  final String kunci;
  final String nilai;
  const InfoSinkronRow({required this.kunci, required this.nilai});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kunci'] = Variable<String>(kunci);
    map['nilai'] = Variable<String>(nilai);
    return map;
  }

  InfoSinkronCompanion toCompanion(bool nullToAbsent) {
    return InfoSinkronCompanion(kunci: Value(kunci), nilai: Value(nilai));
  }

  factory InfoSinkronRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InfoSinkronRow(
      kunci: serializer.fromJson<String>(json['kunci']),
      nilai: serializer.fromJson<String>(json['nilai']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kunci': serializer.toJson<String>(kunci),
      'nilai': serializer.toJson<String>(nilai),
    };
  }

  InfoSinkronRow copyWith({String? kunci, String? nilai}) =>
      InfoSinkronRow(kunci: kunci ?? this.kunci, nilai: nilai ?? this.nilai);
  InfoSinkronRow copyWithCompanion(InfoSinkronCompanion data) {
    return InfoSinkronRow(
      kunci: data.kunci.present ? data.kunci.value : this.kunci,
      nilai: data.nilai.present ? data.nilai.value : this.nilai,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InfoSinkronRow(')
          ..write('kunci: $kunci, ')
          ..write('nilai: $nilai')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kunci, nilai);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InfoSinkronRow &&
          other.kunci == this.kunci &&
          other.nilai == this.nilai);
}

class InfoSinkronCompanion extends UpdateCompanion<InfoSinkronRow> {
  final Value<String> kunci;
  final Value<String> nilai;
  final Value<int> rowid;
  const InfoSinkronCompanion({
    this.kunci = const Value.absent(),
    this.nilai = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InfoSinkronCompanion.insert({
    required String kunci,
    required String nilai,
    this.rowid = const Value.absent(),
  }) : kunci = Value(kunci),
       nilai = Value(nilai);
  static Insertable<InfoSinkronRow> custom({
    Expression<String>? kunci,
    Expression<String>? nilai,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kunci != null) 'kunci': kunci,
      if (nilai != null) 'nilai': nilai,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InfoSinkronCompanion copyWith({
    Value<String>? kunci,
    Value<String>? nilai,
    Value<int>? rowid,
  }) {
    return InfoSinkronCompanion(
      kunci: kunci ?? this.kunci,
      nilai: nilai ?? this.nilai,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kunci.present) {
      map['kunci'] = Variable<String>(kunci.value);
    }
    if (nilai.present) {
      map['nilai'] = Variable<String>(nilai.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InfoSinkronCompanion(')
          ..write('kunci: $kunci, ')
          ..write('nilai: $nilai, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $JadwalLokalTable jadwalLokal = $JadwalLokalTable(this);
  late final $AnakLokalTable anakLokal = $AnakLokalTable(this);
  late final $PendaftaranLokalTable pendaftaranLokal = $PendaftaranLokalTable(
    this,
  );
  late final $PengukuranLokalTable pengukuranLokal = $PengukuranLokalTable(
    this,
  );
  late final $PemeriksaanLokalTable pemeriksaanLokal = $PemeriksaanLokalTable(
    this,
  );
  late final $RujukanLokalTable rujukanLokal = $RujukanLokalTable(this);
  late final $AnakRujukanLokalTable anakRujukanLokal = $AnakRujukanLokalTable(
    this,
  );
  late final $RiwayatAwalLokalTable riwayatAwalLokal = $RiwayatAwalLokalTable(
    this,
  );
  late final $InfoSinkronTable infoSinkron = $InfoSinkronTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    jadwalLokal,
    anakLokal,
    pendaftaranLokal,
    pengukuranLokal,
    pemeriksaanLokal,
    rujukanLokal,
    anakRujukanLokal,
    riwayatAwalLokal,
    infoSinkron,
  ];
}

typedef $$JadwalLokalTableCreateCompanionBuilder =
    JadwalLokalCompanion Function({
      required String id,
      Value<String> posyandu,
      required String tanggal,
      Value<String> jamMulai,
      Value<String?> jamSelesai,
      Value<String> lokasi,
      Value<String> status,
      Value<int> version,
      Value<String> updatedAt,
      Value<int> rowid,
    });
typedef $$JadwalLokalTableUpdateCompanionBuilder =
    JadwalLokalCompanion Function({
      Value<String> id,
      Value<String> posyandu,
      Value<String> tanggal,
      Value<String> jamMulai,
      Value<String?> jamSelesai,
      Value<String> lokasi,
      Value<String> status,
      Value<int> version,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$JadwalLokalTableFilterComposer
    extends Composer<_$LocalDatabase, $JadwalLokalTable> {
  $$JadwalLokalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posyandu => $composableBuilder(
    column: $table.posyandu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jamMulai => $composableBuilder(
    column: $table.jamMulai,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jamSelesai => $composableBuilder(
    column: $table.jamSelesai,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lokasi => $composableBuilder(
    column: $table.lokasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JadwalLokalTableOrderingComposer
    extends Composer<_$LocalDatabase, $JadwalLokalTable> {
  $$JadwalLokalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posyandu => $composableBuilder(
    column: $table.posyandu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jamMulai => $composableBuilder(
    column: $table.jamMulai,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jamSelesai => $composableBuilder(
    column: $table.jamSelesai,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lokasi => $composableBuilder(
    column: $table.lokasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JadwalLokalTableAnnotationComposer
    extends Composer<_$LocalDatabase, $JadwalLokalTable> {
  $$JadwalLokalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get posyandu =>
      $composableBuilder(column: $table.posyandu, builder: (column) => column);

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get jamMulai =>
      $composableBuilder(column: $table.jamMulai, builder: (column) => column);

  GeneratedColumn<String> get jamSelesai => $composableBuilder(
    column: $table.jamSelesai,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lokasi =>
      $composableBuilder(column: $table.lokasi, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$JadwalLokalTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $JadwalLokalTable,
          JadwalRow,
          $$JadwalLokalTableFilterComposer,
          $$JadwalLokalTableOrderingComposer,
          $$JadwalLokalTableAnnotationComposer,
          $$JadwalLokalTableCreateCompanionBuilder,
          $$JadwalLokalTableUpdateCompanionBuilder,
          (
            JadwalRow,
            BaseReferences<_$LocalDatabase, $JadwalLokalTable, JadwalRow>,
          ),
          JadwalRow,
          PrefetchHooks Function()
        > {
  $$JadwalLokalTableTableManager(_$LocalDatabase db, $JadwalLokalTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JadwalLokalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JadwalLokalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JadwalLokalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> posyandu = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<String> jamMulai = const Value.absent(),
                Value<String?> jamSelesai = const Value.absent(),
                Value<String> lokasi = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JadwalLokalCompanion(
                id: id,
                posyandu: posyandu,
                tanggal: tanggal,
                jamMulai: jamMulai,
                jamSelesai: jamSelesai,
                lokasi: lokasi,
                status: status,
                version: version,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> posyandu = const Value.absent(),
                required String tanggal,
                Value<String> jamMulai = const Value.absent(),
                Value<String?> jamSelesai = const Value.absent(),
                Value<String> lokasi = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JadwalLokalCompanion.insert(
                id: id,
                posyandu: posyandu,
                tanggal: tanggal,
                jamMulai: jamMulai,
                jamSelesai: jamSelesai,
                lokasi: lokasi,
                status: status,
                version: version,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JadwalLokalTable, JadwalRow>(table),
                  BaseReferences<_$LocalDatabase, $JadwalLokalTable, JadwalRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JadwalLokalTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $JadwalLokalTable,
      JadwalRow,
      $$JadwalLokalTableFilterComposer,
      $$JadwalLokalTableOrderingComposer,
      $$JadwalLokalTableAnnotationComposer,
      $$JadwalLokalTableCreateCompanionBuilder,
      $$JadwalLokalTableUpdateCompanionBuilder,
      (
        JadwalRow,
        BaseReferences<_$LocalDatabase, $JadwalLokalTable, JadwalRow>,
      ),
      JadwalRow,
      PrefetchHooks Function()
    >;
typedef $$AnakLokalTableCreateCompanionBuilder =
    AnakLokalCompanion Function({
      required String id,
      Value<String> keluargaId,
      required String nama,
      Value<String> jenisKelamin,
      required String tanggalLahir,
      Value<String> status,
      Value<String> statusRiwayatImunisasi,
      Value<String> dataJson,
      Value<int> version,
      Value<String> updatedAt,
      Value<int> rowid,
    });
typedef $$AnakLokalTableUpdateCompanionBuilder =
    AnakLokalCompanion Function({
      Value<String> id,
      Value<String> keluargaId,
      Value<String> nama,
      Value<String> jenisKelamin,
      Value<String> tanggalLahir,
      Value<String> status,
      Value<String> statusRiwayatImunisasi,
      Value<String> dataJson,
      Value<int> version,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$AnakLokalTableFilterComposer
    extends Composer<_$LocalDatabase, $AnakLokalTable> {
  $$AnakLokalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keluargaId => $composableBuilder(
    column: $table.keluargaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenisKelamin => $composableBuilder(
    column: $table.jenisKelamin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggalLahir => $composableBuilder(
    column: $table.tanggalLahir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusRiwayatImunisasi => $composableBuilder(
    column: $table.statusRiwayatImunisasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnakLokalTableOrderingComposer
    extends Composer<_$LocalDatabase, $AnakLokalTable> {
  $$AnakLokalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keluargaId => $composableBuilder(
    column: $table.keluargaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenisKelamin => $composableBuilder(
    column: $table.jenisKelamin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggalLahir => $composableBuilder(
    column: $table.tanggalLahir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusRiwayatImunisasi => $composableBuilder(
    column: $table.statusRiwayatImunisasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnakLokalTableAnnotationComposer
    extends Composer<_$LocalDatabase, $AnakLokalTable> {
  $$AnakLokalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get keluargaId => $composableBuilder(
    column: $table.keluargaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get jenisKelamin => $composableBuilder(
    column: $table.jenisKelamin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tanggalLahir => $composableBuilder(
    column: $table.tanggalLahir,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get statusRiwayatImunisasi => $composableBuilder(
    column: $table.statusRiwayatImunisasi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dataJson =>
      $composableBuilder(column: $table.dataJson, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AnakLokalTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $AnakLokalTable,
          AnakRow,
          $$AnakLokalTableFilterComposer,
          $$AnakLokalTableOrderingComposer,
          $$AnakLokalTableAnnotationComposer,
          $$AnakLokalTableCreateCompanionBuilder,
          $$AnakLokalTableUpdateCompanionBuilder,
          (AnakRow, BaseReferences<_$LocalDatabase, $AnakLokalTable, AnakRow>),
          AnakRow,
          PrefetchHooks Function()
        > {
  $$AnakLokalTableTableManager(_$LocalDatabase db, $AnakLokalTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnakLokalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnakLokalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnakLokalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> keluargaId = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> jenisKelamin = const Value.absent(),
                Value<String> tanggalLahir = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> statusRiwayatImunisasi = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnakLokalCompanion(
                id: id,
                keluargaId: keluargaId,
                nama: nama,
                jenisKelamin: jenisKelamin,
                tanggalLahir: tanggalLahir,
                status: status,
                statusRiwayatImunisasi: statusRiwayatImunisasi,
                dataJson: dataJson,
                version: version,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> keluargaId = const Value.absent(),
                required String nama,
                Value<String> jenisKelamin = const Value.absent(),
                required String tanggalLahir,
                Value<String> status = const Value.absent(),
                Value<String> statusRiwayatImunisasi = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnakLokalCompanion.insert(
                id: id,
                keluargaId: keluargaId,
                nama: nama,
                jenisKelamin: jenisKelamin,
                tanggalLahir: tanggalLahir,
                status: status,
                statusRiwayatImunisasi: statusRiwayatImunisasi,
                dataJson: dataJson,
                version: version,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnakLokalTable, AnakRow>(table),
                  BaseReferences<_$LocalDatabase, $AnakLokalTable, AnakRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnakLokalTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $AnakLokalTable,
      AnakRow,
      $$AnakLokalTableFilterComposer,
      $$AnakLokalTableOrderingComposer,
      $$AnakLokalTableAnnotationComposer,
      $$AnakLokalTableCreateCompanionBuilder,
      $$AnakLokalTableUpdateCompanionBuilder,
      (AnakRow, BaseReferences<_$LocalDatabase, $AnakLokalTable, AnakRow>),
      AnakRow,
      PrefetchHooks Function()
    >;
typedef $$PendaftaranLokalTableCreateCompanionBuilder =
    PendaftaranLokalCompanion Function({
      required String id,
      required String jadwalId,
      required String anakId,
      Value<String> statusKehadiran,
      Value<String> sumber,
      Value<int?> nomorAntrean,
      Value<String?> waktuCheckin,
      Value<int> version,
      Value<String> updatedAt,
      Value<int> rowid,
    });
typedef $$PendaftaranLokalTableUpdateCompanionBuilder =
    PendaftaranLokalCompanion Function({
      Value<String> id,
      Value<String> jadwalId,
      Value<String> anakId,
      Value<String> statusKehadiran,
      Value<String> sumber,
      Value<int?> nomorAntrean,
      Value<String?> waktuCheckin,
      Value<int> version,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$PendaftaranLokalTableFilterComposer
    extends Composer<_$LocalDatabase, $PendaftaranLokalTable> {
  $$PendaftaranLokalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jadwalId => $composableBuilder(
    column: $table.jadwalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anakId => $composableBuilder(
    column: $table.anakId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusKehadiran => $composableBuilder(
    column: $table.statusKehadiran,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sumber => $composableBuilder(
    column: $table.sumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nomorAntrean => $composableBuilder(
    column: $table.nomorAntrean,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get waktuCheckin => $composableBuilder(
    column: $table.waktuCheckin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendaftaranLokalTableOrderingComposer
    extends Composer<_$LocalDatabase, $PendaftaranLokalTable> {
  $$PendaftaranLokalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jadwalId => $composableBuilder(
    column: $table.jadwalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anakId => $composableBuilder(
    column: $table.anakId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusKehadiran => $composableBuilder(
    column: $table.statusKehadiran,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sumber => $composableBuilder(
    column: $table.sumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nomorAntrean => $composableBuilder(
    column: $table.nomorAntrean,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waktuCheckin => $composableBuilder(
    column: $table.waktuCheckin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendaftaranLokalTableAnnotationComposer
    extends Composer<_$LocalDatabase, $PendaftaranLokalTable> {
  $$PendaftaranLokalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get jadwalId =>
      $composableBuilder(column: $table.jadwalId, builder: (column) => column);

  GeneratedColumn<String> get anakId =>
      $composableBuilder(column: $table.anakId, builder: (column) => column);

  GeneratedColumn<String> get statusKehadiran => $composableBuilder(
    column: $table.statusKehadiran,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sumber =>
      $composableBuilder(column: $table.sumber, builder: (column) => column);

  GeneratedColumn<int> get nomorAntrean => $composableBuilder(
    column: $table.nomorAntrean,
    builder: (column) => column,
  );

  GeneratedColumn<String> get waktuCheckin => $composableBuilder(
    column: $table.waktuCheckin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PendaftaranLokalTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $PendaftaranLokalTable,
          PendaftaranRow,
          $$PendaftaranLokalTableFilterComposer,
          $$PendaftaranLokalTableOrderingComposer,
          $$PendaftaranLokalTableAnnotationComposer,
          $$PendaftaranLokalTableCreateCompanionBuilder,
          $$PendaftaranLokalTableUpdateCompanionBuilder,
          (
            PendaftaranRow,
            BaseReferences<
              _$LocalDatabase,
              $PendaftaranLokalTable,
              PendaftaranRow
            >,
          ),
          PendaftaranRow,
          PrefetchHooks Function()
        > {
  $$PendaftaranLokalTableTableManager(
    _$LocalDatabase db,
    $PendaftaranLokalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendaftaranLokalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendaftaranLokalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendaftaranLokalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> jadwalId = const Value.absent(),
                Value<String> anakId = const Value.absent(),
                Value<String> statusKehadiran = const Value.absent(),
                Value<String> sumber = const Value.absent(),
                Value<int?> nomorAntrean = const Value.absent(),
                Value<String?> waktuCheckin = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendaftaranLokalCompanion(
                id: id,
                jadwalId: jadwalId,
                anakId: anakId,
                statusKehadiran: statusKehadiran,
                sumber: sumber,
                nomorAntrean: nomorAntrean,
                waktuCheckin: waktuCheckin,
                version: version,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String jadwalId,
                required String anakId,
                Value<String> statusKehadiran = const Value.absent(),
                Value<String> sumber = const Value.absent(),
                Value<int?> nomorAntrean = const Value.absent(),
                Value<String?> waktuCheckin = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendaftaranLokalCompanion.insert(
                id: id,
                jadwalId: jadwalId,
                anakId: anakId,
                statusKehadiran: statusKehadiran,
                sumber: sumber,
                nomorAntrean: nomorAntrean,
                waktuCheckin: waktuCheckin,
                version: version,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendaftaranLokalTable, PendaftaranRow>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $PendaftaranLokalTable,
                    PendaftaranRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendaftaranLokalTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $PendaftaranLokalTable,
      PendaftaranRow,
      $$PendaftaranLokalTableFilterComposer,
      $$PendaftaranLokalTableOrderingComposer,
      $$PendaftaranLokalTableAnnotationComposer,
      $$PendaftaranLokalTableCreateCompanionBuilder,
      $$PendaftaranLokalTableUpdateCompanionBuilder,
      (
        PendaftaranRow,
        BaseReferences<_$LocalDatabase, $PendaftaranLokalTable, PendaftaranRow>,
      ),
      PendaftaranRow,
      PrefetchHooks Function()
    >;
typedef $$PengukuranLokalTableCreateCompanionBuilder =
    PengukuranLokalCompanion Function({
      required String id,
      required String pendaftaranId,
      required String anakId,
      Value<String> tanggalUkur,
      required double bbKg,
      required double tbCm,
      Value<String> caraUkur,
      Value<double?> lingkarKepalaCm,
      Value<double?> lilaCm,
      Value<String> keluhan,
      Value<bool> sedangSakit,
      Value<bool> asiEksklusif,
      Value<String> catatan,
      Value<String> peringatanValidasi,
      Value<int> version,
      Value<String> statusData,
      Value<String?> statusServer,
      Value<String?> pesanSync,
      Value<String?> dataServerJson,
      required int diubahLokal,
      Value<String> updatedAt,
      Value<int> rowid,
    });
typedef $$PengukuranLokalTableUpdateCompanionBuilder =
    PengukuranLokalCompanion Function({
      Value<String> id,
      Value<String> pendaftaranId,
      Value<String> anakId,
      Value<String> tanggalUkur,
      Value<double> bbKg,
      Value<double> tbCm,
      Value<String> caraUkur,
      Value<double?> lingkarKepalaCm,
      Value<double?> lilaCm,
      Value<String> keluhan,
      Value<bool> sedangSakit,
      Value<bool> asiEksklusif,
      Value<String> catatan,
      Value<String> peringatanValidasi,
      Value<int> version,
      Value<String> statusData,
      Value<String?> statusServer,
      Value<String?> pesanSync,
      Value<String?> dataServerJson,
      Value<int> diubahLokal,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$PengukuranLokalTableFilterComposer
    extends Composer<_$LocalDatabase, $PengukuranLokalTable> {
  $$PengukuranLokalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pendaftaranId => $composableBuilder(
    column: $table.pendaftaranId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anakId => $composableBuilder(
    column: $table.anakId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggalUkur => $composableBuilder(
    column: $table.tanggalUkur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bbKg => $composableBuilder(
    column: $table.bbKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tbCm => $composableBuilder(
    column: $table.tbCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caraUkur => $composableBuilder(
    column: $table.caraUkur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lingkarKepalaCm => $composableBuilder(
    column: $table.lingkarKepalaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lilaCm => $composableBuilder(
    column: $table.lilaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keluhan => $composableBuilder(
    column: $table.keluhan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sedangSakit => $composableBuilder(
    column: $table.sedangSakit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get asiEksklusif => $composableBuilder(
    column: $table.asiEksklusif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peringatanValidasi => $composableBuilder(
    column: $table.peringatanValidasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pesanSync => $composableBuilder(
    column: $table.pesanSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataServerJson => $composableBuilder(
    column: $table.dataServerJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PengukuranLokalTableOrderingComposer
    extends Composer<_$LocalDatabase, $PengukuranLokalTable> {
  $$PengukuranLokalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pendaftaranId => $composableBuilder(
    column: $table.pendaftaranId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anakId => $composableBuilder(
    column: $table.anakId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggalUkur => $composableBuilder(
    column: $table.tanggalUkur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bbKg => $composableBuilder(
    column: $table.bbKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tbCm => $composableBuilder(
    column: $table.tbCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caraUkur => $composableBuilder(
    column: $table.caraUkur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lingkarKepalaCm => $composableBuilder(
    column: $table.lingkarKepalaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lilaCm => $composableBuilder(
    column: $table.lilaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keluhan => $composableBuilder(
    column: $table.keluhan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sedangSakit => $composableBuilder(
    column: $table.sedangSakit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get asiEksklusif => $composableBuilder(
    column: $table.asiEksklusif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peringatanValidasi => $composableBuilder(
    column: $table.peringatanValidasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pesanSync => $composableBuilder(
    column: $table.pesanSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataServerJson => $composableBuilder(
    column: $table.dataServerJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PengukuranLokalTableAnnotationComposer
    extends Composer<_$LocalDatabase, $PengukuranLokalTable> {
  $$PengukuranLokalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pendaftaranId => $composableBuilder(
    column: $table.pendaftaranId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anakId =>
      $composableBuilder(column: $table.anakId, builder: (column) => column);

  GeneratedColumn<String> get tanggalUkur => $composableBuilder(
    column: $table.tanggalUkur,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bbKg =>
      $composableBuilder(column: $table.bbKg, builder: (column) => column);

  GeneratedColumn<double> get tbCm =>
      $composableBuilder(column: $table.tbCm, builder: (column) => column);

  GeneratedColumn<String> get caraUkur =>
      $composableBuilder(column: $table.caraUkur, builder: (column) => column);

  GeneratedColumn<double> get lingkarKepalaCm => $composableBuilder(
    column: $table.lingkarKepalaCm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lilaCm =>
      $composableBuilder(column: $table.lilaCm, builder: (column) => column);

  GeneratedColumn<String> get keluhan =>
      $composableBuilder(column: $table.keluhan, builder: (column) => column);

  GeneratedColumn<bool> get sedangSakit => $composableBuilder(
    column: $table.sedangSakit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get asiEksklusif => $composableBuilder(
    column: $table.asiEksklusif,
    builder: (column) => column,
  );

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  GeneratedColumn<String> get peringatanValidasi => $composableBuilder(
    column: $table.peringatanValidasi,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pesanSync =>
      $composableBuilder(column: $table.pesanSync, builder: (column) => column);

  GeneratedColumn<String> get dataServerJson => $composableBuilder(
    column: $table.dataServerJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PengukuranLokalTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $PengukuranLokalTable,
          PengukuranRow,
          $$PengukuranLokalTableFilterComposer,
          $$PengukuranLokalTableOrderingComposer,
          $$PengukuranLokalTableAnnotationComposer,
          $$PengukuranLokalTableCreateCompanionBuilder,
          $$PengukuranLokalTableUpdateCompanionBuilder,
          (
            PengukuranRow,
            BaseReferences<
              _$LocalDatabase,
              $PengukuranLokalTable,
              PengukuranRow
            >,
          ),
          PengukuranRow,
          PrefetchHooks Function()
        > {
  $$PengukuranLokalTableTableManager(
    _$LocalDatabase db,
    $PengukuranLokalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PengukuranLokalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PengukuranLokalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PengukuranLokalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> pendaftaranId = const Value.absent(),
                Value<String> anakId = const Value.absent(),
                Value<String> tanggalUkur = const Value.absent(),
                Value<double> bbKg = const Value.absent(),
                Value<double> tbCm = const Value.absent(),
                Value<String> caraUkur = const Value.absent(),
                Value<double?> lingkarKepalaCm = const Value.absent(),
                Value<double?> lilaCm = const Value.absent(),
                Value<String> keluhan = const Value.absent(),
                Value<bool> sedangSakit = const Value.absent(),
                Value<bool> asiEksklusif = const Value.absent(),
                Value<String> catatan = const Value.absent(),
                Value<String> peringatanValidasi = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> statusData = const Value.absent(),
                Value<String?> statusServer = const Value.absent(),
                Value<String?> pesanSync = const Value.absent(),
                Value<String?> dataServerJson = const Value.absent(),
                Value<int> diubahLokal = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PengukuranLokalCompanion(
                id: id,
                pendaftaranId: pendaftaranId,
                anakId: anakId,
                tanggalUkur: tanggalUkur,
                bbKg: bbKg,
                tbCm: tbCm,
                caraUkur: caraUkur,
                lingkarKepalaCm: lingkarKepalaCm,
                lilaCm: lilaCm,
                keluhan: keluhan,
                sedangSakit: sedangSakit,
                asiEksklusif: asiEksklusif,
                catatan: catatan,
                peringatanValidasi: peringatanValidasi,
                version: version,
                statusData: statusData,
                statusServer: statusServer,
                pesanSync: pesanSync,
                dataServerJson: dataServerJson,
                diubahLokal: diubahLokal,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String pendaftaranId,
                required String anakId,
                Value<String> tanggalUkur = const Value.absent(),
                required double bbKg,
                required double tbCm,
                Value<String> caraUkur = const Value.absent(),
                Value<double?> lingkarKepalaCm = const Value.absent(),
                Value<double?> lilaCm = const Value.absent(),
                Value<String> keluhan = const Value.absent(),
                Value<bool> sedangSakit = const Value.absent(),
                Value<bool> asiEksklusif = const Value.absent(),
                Value<String> catatan = const Value.absent(),
                Value<String> peringatanValidasi = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> statusData = const Value.absent(),
                Value<String?> statusServer = const Value.absent(),
                Value<String?> pesanSync = const Value.absent(),
                Value<String?> dataServerJson = const Value.absent(),
                required int diubahLokal,
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PengukuranLokalCompanion.insert(
                id: id,
                pendaftaranId: pendaftaranId,
                anakId: anakId,
                tanggalUkur: tanggalUkur,
                bbKg: bbKg,
                tbCm: tbCm,
                caraUkur: caraUkur,
                lingkarKepalaCm: lingkarKepalaCm,
                lilaCm: lilaCm,
                keluhan: keluhan,
                sedangSakit: sedangSakit,
                asiEksklusif: asiEksklusif,
                catatan: catatan,
                peringatanValidasi: peringatanValidasi,
                version: version,
                statusData: statusData,
                statusServer: statusServer,
                pesanSync: pesanSync,
                dataServerJson: dataServerJson,
                diubahLokal: diubahLokal,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PengukuranLokalTable, PengukuranRow>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $PengukuranLokalTable,
                    PengukuranRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PengukuranLokalTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $PengukuranLokalTable,
      PengukuranRow,
      $$PengukuranLokalTableFilterComposer,
      $$PengukuranLokalTableOrderingComposer,
      $$PengukuranLokalTableAnnotationComposer,
      $$PengukuranLokalTableCreateCompanionBuilder,
      $$PengukuranLokalTableUpdateCompanionBuilder,
      (
        PengukuranRow,
        BaseReferences<_$LocalDatabase, $PengukuranLokalTable, PengukuranRow>,
      ),
      PengukuranRow,
      PrefetchHooks Function()
    >;
typedef $$PemeriksaanLokalTableCreateCompanionBuilder =
    PemeriksaanLokalCompanion Function({
      required String id,
      required String pendaftaranId,
      Value<String> isiJson,
      Value<String?> paketServerJson,
      Value<int> version,
      Value<String> statusData,
      Value<String?> statusServer,
      Value<String?> pesanSync,
      required int diubahLokal,
      Value<String> updatedAt,
      Value<int> rowid,
    });
typedef $$PemeriksaanLokalTableUpdateCompanionBuilder =
    PemeriksaanLokalCompanion Function({
      Value<String> id,
      Value<String> pendaftaranId,
      Value<String> isiJson,
      Value<String?> paketServerJson,
      Value<int> version,
      Value<String> statusData,
      Value<String?> statusServer,
      Value<String?> pesanSync,
      Value<int> diubahLokal,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$PemeriksaanLokalTableFilterComposer
    extends Composer<_$LocalDatabase, $PemeriksaanLokalTable> {
  $$PemeriksaanLokalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pendaftaranId => $composableBuilder(
    column: $table.pendaftaranId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get isiJson => $composableBuilder(
    column: $table.isiJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paketServerJson => $composableBuilder(
    column: $table.paketServerJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pesanSync => $composableBuilder(
    column: $table.pesanSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PemeriksaanLokalTableOrderingComposer
    extends Composer<_$LocalDatabase, $PemeriksaanLokalTable> {
  $$PemeriksaanLokalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pendaftaranId => $composableBuilder(
    column: $table.pendaftaranId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get isiJson => $composableBuilder(
    column: $table.isiJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paketServerJson => $composableBuilder(
    column: $table.paketServerJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pesanSync => $composableBuilder(
    column: $table.pesanSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PemeriksaanLokalTableAnnotationComposer
    extends Composer<_$LocalDatabase, $PemeriksaanLokalTable> {
  $$PemeriksaanLokalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pendaftaranId => $composableBuilder(
    column: $table.pendaftaranId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get isiJson =>
      $composableBuilder(column: $table.isiJson, builder: (column) => column);

  GeneratedColumn<String> get paketServerJson => $composableBuilder(
    column: $table.paketServerJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pesanSync =>
      $composableBuilder(column: $table.pesanSync, builder: (column) => column);

  GeneratedColumn<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PemeriksaanLokalTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $PemeriksaanLokalTable,
          PemeriksaanRow,
          $$PemeriksaanLokalTableFilterComposer,
          $$PemeriksaanLokalTableOrderingComposer,
          $$PemeriksaanLokalTableAnnotationComposer,
          $$PemeriksaanLokalTableCreateCompanionBuilder,
          $$PemeriksaanLokalTableUpdateCompanionBuilder,
          (
            PemeriksaanRow,
            BaseReferences<
              _$LocalDatabase,
              $PemeriksaanLokalTable,
              PemeriksaanRow
            >,
          ),
          PemeriksaanRow,
          PrefetchHooks Function()
        > {
  $$PemeriksaanLokalTableTableManager(
    _$LocalDatabase db,
    $PemeriksaanLokalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PemeriksaanLokalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PemeriksaanLokalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PemeriksaanLokalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> pendaftaranId = const Value.absent(),
                Value<String> isiJson = const Value.absent(),
                Value<String?> paketServerJson = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> statusData = const Value.absent(),
                Value<String?> statusServer = const Value.absent(),
                Value<String?> pesanSync = const Value.absent(),
                Value<int> diubahLokal = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PemeriksaanLokalCompanion(
                id: id,
                pendaftaranId: pendaftaranId,
                isiJson: isiJson,
                paketServerJson: paketServerJson,
                version: version,
                statusData: statusData,
                statusServer: statusServer,
                pesanSync: pesanSync,
                diubahLokal: diubahLokal,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String pendaftaranId,
                Value<String> isiJson = const Value.absent(),
                Value<String?> paketServerJson = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> statusData = const Value.absent(),
                Value<String?> statusServer = const Value.absent(),
                Value<String?> pesanSync = const Value.absent(),
                required int diubahLokal,
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PemeriksaanLokalCompanion.insert(
                id: id,
                pendaftaranId: pendaftaranId,
                isiJson: isiJson,
                paketServerJson: paketServerJson,
                version: version,
                statusData: statusData,
                statusServer: statusServer,
                pesanSync: pesanSync,
                diubahLokal: diubahLokal,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PemeriksaanLokalTable, PemeriksaanRow>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $PemeriksaanLokalTable,
                    PemeriksaanRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PemeriksaanLokalTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $PemeriksaanLokalTable,
      PemeriksaanRow,
      $$PemeriksaanLokalTableFilterComposer,
      $$PemeriksaanLokalTableOrderingComposer,
      $$PemeriksaanLokalTableAnnotationComposer,
      $$PemeriksaanLokalTableCreateCompanionBuilder,
      $$PemeriksaanLokalTableUpdateCompanionBuilder,
      (
        PemeriksaanRow,
        BaseReferences<_$LocalDatabase, $PemeriksaanLokalTable, PemeriksaanRow>,
      ),
      PemeriksaanRow,
      PrefetchHooks Function()
    >;
typedef $$RujukanLokalTableCreateCompanionBuilder =
    RujukanLokalCompanion Function({
      required String id,
      required String anakId,
      Value<String> namaAnak,
      Value<String> nomor,
      required String tanggal,
      Value<String> posyandu,
      Value<String> status,
      Value<String> keluhan,
      Value<String> diagnosis,
      Value<String> tindakan,
      Value<String> tujuan,
      Value<String?> detailServerJson,
      Value<int> version,
      Value<String> statusData,
      Value<String?> statusServer,
      Value<String?> pesanSync,
      Value<String?> dataServerJson,
      required int diubahLokal,
      Value<String> updatedAt,
      Value<int> rowid,
    });
typedef $$RujukanLokalTableUpdateCompanionBuilder =
    RujukanLokalCompanion Function({
      Value<String> id,
      Value<String> anakId,
      Value<String> namaAnak,
      Value<String> nomor,
      Value<String> tanggal,
      Value<String> posyandu,
      Value<String> status,
      Value<String> keluhan,
      Value<String> diagnosis,
      Value<String> tindakan,
      Value<String> tujuan,
      Value<String?> detailServerJson,
      Value<int> version,
      Value<String> statusData,
      Value<String?> statusServer,
      Value<String?> pesanSync,
      Value<String?> dataServerJson,
      Value<int> diubahLokal,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$RujukanLokalTableFilterComposer
    extends Composer<_$LocalDatabase, $RujukanLokalTable> {
  $$RujukanLokalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anakId => $composableBuilder(
    column: $table.anakId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaAnak => $composableBuilder(
    column: $table.namaAnak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posyandu => $composableBuilder(
    column: $table.posyandu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keluhan => $composableBuilder(
    column: $table.keluhan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diagnosis => $composableBuilder(
    column: $table.diagnosis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tindakan => $composableBuilder(
    column: $table.tindakan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tujuan => $composableBuilder(
    column: $table.tujuan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detailServerJson => $composableBuilder(
    column: $table.detailServerJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pesanSync => $composableBuilder(
    column: $table.pesanSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataServerJson => $composableBuilder(
    column: $table.dataServerJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RujukanLokalTableOrderingComposer
    extends Composer<_$LocalDatabase, $RujukanLokalTable> {
  $$RujukanLokalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anakId => $composableBuilder(
    column: $table.anakId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaAnak => $composableBuilder(
    column: $table.namaAnak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posyandu => $composableBuilder(
    column: $table.posyandu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keluhan => $composableBuilder(
    column: $table.keluhan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diagnosis => $composableBuilder(
    column: $table.diagnosis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tindakan => $composableBuilder(
    column: $table.tindakan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tujuan => $composableBuilder(
    column: $table.tujuan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailServerJson => $composableBuilder(
    column: $table.detailServerJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pesanSync => $composableBuilder(
    column: $table.pesanSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataServerJson => $composableBuilder(
    column: $table.dataServerJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RujukanLokalTableAnnotationComposer
    extends Composer<_$LocalDatabase, $RujukanLokalTable> {
  $$RujukanLokalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get anakId =>
      $composableBuilder(column: $table.anakId, builder: (column) => column);

  GeneratedColumn<String> get namaAnak =>
      $composableBuilder(column: $table.namaAnak, builder: (column) => column);

  GeneratedColumn<String> get nomor =>
      $composableBuilder(column: $table.nomor, builder: (column) => column);

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get posyandu =>
      $composableBuilder(column: $table.posyandu, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get keluhan =>
      $composableBuilder(column: $table.keluhan, builder: (column) => column);

  GeneratedColumn<String> get diagnosis =>
      $composableBuilder(column: $table.diagnosis, builder: (column) => column);

  GeneratedColumn<String> get tindakan =>
      $composableBuilder(column: $table.tindakan, builder: (column) => column);

  GeneratedColumn<String> get tujuan =>
      $composableBuilder(column: $table.tujuan, builder: (column) => column);

  GeneratedColumn<String> get detailServerJson => $composableBuilder(
    column: $table.detailServerJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pesanSync =>
      $composableBuilder(column: $table.pesanSync, builder: (column) => column);

  GeneratedColumn<String> get dataServerJson => $composableBuilder(
    column: $table.dataServerJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RujukanLokalTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $RujukanLokalTable,
          RujukanRow,
          $$RujukanLokalTableFilterComposer,
          $$RujukanLokalTableOrderingComposer,
          $$RujukanLokalTableAnnotationComposer,
          $$RujukanLokalTableCreateCompanionBuilder,
          $$RujukanLokalTableUpdateCompanionBuilder,
          (
            RujukanRow,
            BaseReferences<_$LocalDatabase, $RujukanLokalTable, RujukanRow>,
          ),
          RujukanRow,
          PrefetchHooks Function()
        > {
  $$RujukanLokalTableTableManager(_$LocalDatabase db, $RujukanLokalTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RujukanLokalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RujukanLokalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RujukanLokalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> anakId = const Value.absent(),
                Value<String> namaAnak = const Value.absent(),
                Value<String> nomor = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<String> posyandu = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> keluhan = const Value.absent(),
                Value<String> diagnosis = const Value.absent(),
                Value<String> tindakan = const Value.absent(),
                Value<String> tujuan = const Value.absent(),
                Value<String?> detailServerJson = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> statusData = const Value.absent(),
                Value<String?> statusServer = const Value.absent(),
                Value<String?> pesanSync = const Value.absent(),
                Value<String?> dataServerJson = const Value.absent(),
                Value<int> diubahLokal = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RujukanLokalCompanion(
                id: id,
                anakId: anakId,
                namaAnak: namaAnak,
                nomor: nomor,
                tanggal: tanggal,
                posyandu: posyandu,
                status: status,
                keluhan: keluhan,
                diagnosis: diagnosis,
                tindakan: tindakan,
                tujuan: tujuan,
                detailServerJson: detailServerJson,
                version: version,
                statusData: statusData,
                statusServer: statusServer,
                pesanSync: pesanSync,
                dataServerJson: dataServerJson,
                diubahLokal: diubahLokal,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String anakId,
                Value<String> namaAnak = const Value.absent(),
                Value<String> nomor = const Value.absent(),
                required String tanggal,
                Value<String> posyandu = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> keluhan = const Value.absent(),
                Value<String> diagnosis = const Value.absent(),
                Value<String> tindakan = const Value.absent(),
                Value<String> tujuan = const Value.absent(),
                Value<String?> detailServerJson = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> statusData = const Value.absent(),
                Value<String?> statusServer = const Value.absent(),
                Value<String?> pesanSync = const Value.absent(),
                Value<String?> dataServerJson = const Value.absent(),
                required int diubahLokal,
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RujukanLokalCompanion.insert(
                id: id,
                anakId: anakId,
                namaAnak: namaAnak,
                nomor: nomor,
                tanggal: tanggal,
                posyandu: posyandu,
                status: status,
                keluhan: keluhan,
                diagnosis: diagnosis,
                tindakan: tindakan,
                tujuan: tujuan,
                detailServerJson: detailServerJson,
                version: version,
                statusData: statusData,
                statusServer: statusServer,
                pesanSync: pesanSync,
                dataServerJson: dataServerJson,
                diubahLokal: diubahLokal,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RujukanLokalTable, RujukanRow>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $RujukanLokalTable,
                    RujukanRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RujukanLokalTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $RujukanLokalTable,
      RujukanRow,
      $$RujukanLokalTableFilterComposer,
      $$RujukanLokalTableOrderingComposer,
      $$RujukanLokalTableAnnotationComposer,
      $$RujukanLokalTableCreateCompanionBuilder,
      $$RujukanLokalTableUpdateCompanionBuilder,
      (
        RujukanRow,
        BaseReferences<_$LocalDatabase, $RujukanLokalTable, RujukanRow>,
      ),
      RujukanRow,
      PrefetchHooks Function()
    >;
typedef $$AnakRujukanLokalTableCreateCompanionBuilder =
    AnakRujukanLokalCompanion Function({
      required String anakId,
      Value<String> dataJson,
      required int disimpan,
      Value<int> rowid,
    });
typedef $$AnakRujukanLokalTableUpdateCompanionBuilder =
    AnakRujukanLokalCompanion Function({
      Value<String> anakId,
      Value<String> dataJson,
      Value<int> disimpan,
      Value<int> rowid,
    });

class $$AnakRujukanLokalTableFilterComposer
    extends Composer<_$LocalDatabase, $AnakRujukanLokalTable> {
  $$AnakRujukanLokalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get anakId => $composableBuilder(
    column: $table.anakId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get disimpan => $composableBuilder(
    column: $table.disimpan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnakRujukanLokalTableOrderingComposer
    extends Composer<_$LocalDatabase, $AnakRujukanLokalTable> {
  $$AnakRujukanLokalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get anakId => $composableBuilder(
    column: $table.anakId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get disimpan => $composableBuilder(
    column: $table.disimpan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnakRujukanLokalTableAnnotationComposer
    extends Composer<_$LocalDatabase, $AnakRujukanLokalTable> {
  $$AnakRujukanLokalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get anakId =>
      $composableBuilder(column: $table.anakId, builder: (column) => column);

  GeneratedColumn<String> get dataJson =>
      $composableBuilder(column: $table.dataJson, builder: (column) => column);

  GeneratedColumn<int> get disimpan =>
      $composableBuilder(column: $table.disimpan, builder: (column) => column);
}

class $$AnakRujukanLokalTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $AnakRujukanLokalTable,
          AnakRujukanRow,
          $$AnakRujukanLokalTableFilterComposer,
          $$AnakRujukanLokalTableOrderingComposer,
          $$AnakRujukanLokalTableAnnotationComposer,
          $$AnakRujukanLokalTableCreateCompanionBuilder,
          $$AnakRujukanLokalTableUpdateCompanionBuilder,
          (
            AnakRujukanRow,
            BaseReferences<
              _$LocalDatabase,
              $AnakRujukanLokalTable,
              AnakRujukanRow
            >,
          ),
          AnakRujukanRow,
          PrefetchHooks Function()
        > {
  $$AnakRujukanLokalTableTableManager(
    _$LocalDatabase db,
    $AnakRujukanLokalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnakRujukanLokalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnakRujukanLokalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnakRujukanLokalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> anakId = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
                Value<int> disimpan = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnakRujukanLokalCompanion(
                anakId: anakId,
                dataJson: dataJson,
                disimpan: disimpan,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String anakId,
                Value<String> dataJson = const Value.absent(),
                required int disimpan,
                Value<int> rowid = const Value.absent(),
              }) => AnakRujukanLokalCompanion.insert(
                anakId: anakId,
                dataJson: dataJson,
                disimpan: disimpan,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnakRujukanLokalTable, AnakRujukanRow>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $AnakRujukanLokalTable,
                    AnakRujukanRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnakRujukanLokalTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $AnakRujukanLokalTable,
      AnakRujukanRow,
      $$AnakRujukanLokalTableFilterComposer,
      $$AnakRujukanLokalTableOrderingComposer,
      $$AnakRujukanLokalTableAnnotationComposer,
      $$AnakRujukanLokalTableCreateCompanionBuilder,
      $$AnakRujukanLokalTableUpdateCompanionBuilder,
      (
        AnakRujukanRow,
        BaseReferences<_$LocalDatabase, $AnakRujukanLokalTable, AnakRujukanRow>,
      ),
      AnakRujukanRow,
      PrefetchHooks Function()
    >;
typedef $$RiwayatAwalLokalTableCreateCompanionBuilder =
    RiwayatAwalLokalCompanion Function({
      required String id,
      required String anakId,
      Value<String> isiJson,
      Value<String> statusData,
      Value<String?> statusServer,
      Value<String?> pesanSync,
      Value<String?> dataServerJson,
      required int diubahLokal,
      Value<int> rowid,
    });
typedef $$RiwayatAwalLokalTableUpdateCompanionBuilder =
    RiwayatAwalLokalCompanion Function({
      Value<String> id,
      Value<String> anakId,
      Value<String> isiJson,
      Value<String> statusData,
      Value<String?> statusServer,
      Value<String?> pesanSync,
      Value<String?> dataServerJson,
      Value<int> diubahLokal,
      Value<int> rowid,
    });

class $$RiwayatAwalLokalTableFilterComposer
    extends Composer<_$LocalDatabase, $RiwayatAwalLokalTable> {
  $$RiwayatAwalLokalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anakId => $composableBuilder(
    column: $table.anakId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get isiJson => $composableBuilder(
    column: $table.isiJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pesanSync => $composableBuilder(
    column: $table.pesanSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataServerJson => $composableBuilder(
    column: $table.dataServerJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RiwayatAwalLokalTableOrderingComposer
    extends Composer<_$LocalDatabase, $RiwayatAwalLokalTable> {
  $$RiwayatAwalLokalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anakId => $composableBuilder(
    column: $table.anakId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get isiJson => $composableBuilder(
    column: $table.isiJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pesanSync => $composableBuilder(
    column: $table.pesanSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataServerJson => $composableBuilder(
    column: $table.dataServerJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RiwayatAwalLokalTableAnnotationComposer
    extends Composer<_$LocalDatabase, $RiwayatAwalLokalTable> {
  $$RiwayatAwalLokalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get anakId =>
      $composableBuilder(column: $table.anakId, builder: (column) => column);

  GeneratedColumn<String> get isiJson =>
      $composableBuilder(column: $table.isiJson, builder: (column) => column);

  GeneratedColumn<String> get statusData => $composableBuilder(
    column: $table.statusData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusServer => $composableBuilder(
    column: $table.statusServer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pesanSync =>
      $composableBuilder(column: $table.pesanSync, builder: (column) => column);

  GeneratedColumn<String> get dataServerJson => $composableBuilder(
    column: $table.dataServerJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diubahLokal => $composableBuilder(
    column: $table.diubahLokal,
    builder: (column) => column,
  );
}

class $$RiwayatAwalLokalTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $RiwayatAwalLokalTable,
          RiwayatAwalRow,
          $$RiwayatAwalLokalTableFilterComposer,
          $$RiwayatAwalLokalTableOrderingComposer,
          $$RiwayatAwalLokalTableAnnotationComposer,
          $$RiwayatAwalLokalTableCreateCompanionBuilder,
          $$RiwayatAwalLokalTableUpdateCompanionBuilder,
          (
            RiwayatAwalRow,
            BaseReferences<
              _$LocalDatabase,
              $RiwayatAwalLokalTable,
              RiwayatAwalRow
            >,
          ),
          RiwayatAwalRow,
          PrefetchHooks Function()
        > {
  $$RiwayatAwalLokalTableTableManager(
    _$LocalDatabase db,
    $RiwayatAwalLokalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RiwayatAwalLokalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RiwayatAwalLokalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RiwayatAwalLokalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> anakId = const Value.absent(),
                Value<String> isiJson = const Value.absent(),
                Value<String> statusData = const Value.absent(),
                Value<String?> statusServer = const Value.absent(),
                Value<String?> pesanSync = const Value.absent(),
                Value<String?> dataServerJson = const Value.absent(),
                Value<int> diubahLokal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RiwayatAwalLokalCompanion(
                id: id,
                anakId: anakId,
                isiJson: isiJson,
                statusData: statusData,
                statusServer: statusServer,
                pesanSync: pesanSync,
                dataServerJson: dataServerJson,
                diubahLokal: diubahLokal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String anakId,
                Value<String> isiJson = const Value.absent(),
                Value<String> statusData = const Value.absent(),
                Value<String?> statusServer = const Value.absent(),
                Value<String?> pesanSync = const Value.absent(),
                Value<String?> dataServerJson = const Value.absent(),
                required int diubahLokal,
                Value<int> rowid = const Value.absent(),
              }) => RiwayatAwalLokalCompanion.insert(
                id: id,
                anakId: anakId,
                isiJson: isiJson,
                statusData: statusData,
                statusServer: statusServer,
                pesanSync: pesanSync,
                dataServerJson: dataServerJson,
                diubahLokal: diubahLokal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RiwayatAwalLokalTable, RiwayatAwalRow>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $RiwayatAwalLokalTable,
                    RiwayatAwalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RiwayatAwalLokalTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $RiwayatAwalLokalTable,
      RiwayatAwalRow,
      $$RiwayatAwalLokalTableFilterComposer,
      $$RiwayatAwalLokalTableOrderingComposer,
      $$RiwayatAwalLokalTableAnnotationComposer,
      $$RiwayatAwalLokalTableCreateCompanionBuilder,
      $$RiwayatAwalLokalTableUpdateCompanionBuilder,
      (
        RiwayatAwalRow,
        BaseReferences<_$LocalDatabase, $RiwayatAwalLokalTable, RiwayatAwalRow>,
      ),
      RiwayatAwalRow,
      PrefetchHooks Function()
    >;
typedef $$InfoSinkronTableCreateCompanionBuilder =
    InfoSinkronCompanion Function({
      required String kunci,
      required String nilai,
      Value<int> rowid,
    });
typedef $$InfoSinkronTableUpdateCompanionBuilder =
    InfoSinkronCompanion Function({
      Value<String> kunci,
      Value<String> nilai,
      Value<int> rowid,
    });

class $$InfoSinkronTableFilterComposer
    extends Composer<_$LocalDatabase, $InfoSinkronTable> {
  $$InfoSinkronTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kunci => $composableBuilder(
    column: $table.kunci,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nilai => $composableBuilder(
    column: $table.nilai,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InfoSinkronTableOrderingComposer
    extends Composer<_$LocalDatabase, $InfoSinkronTable> {
  $$InfoSinkronTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kunci => $composableBuilder(
    column: $table.kunci,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nilai => $composableBuilder(
    column: $table.nilai,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InfoSinkronTableAnnotationComposer
    extends Composer<_$LocalDatabase, $InfoSinkronTable> {
  $$InfoSinkronTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kunci =>
      $composableBuilder(column: $table.kunci, builder: (column) => column);

  GeneratedColumn<String> get nilai =>
      $composableBuilder(column: $table.nilai, builder: (column) => column);
}

class $$InfoSinkronTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $InfoSinkronTable,
          InfoSinkronRow,
          $$InfoSinkronTableFilterComposer,
          $$InfoSinkronTableOrderingComposer,
          $$InfoSinkronTableAnnotationComposer,
          $$InfoSinkronTableCreateCompanionBuilder,
          $$InfoSinkronTableUpdateCompanionBuilder,
          (
            InfoSinkronRow,
            BaseReferences<_$LocalDatabase, $InfoSinkronTable, InfoSinkronRow>,
          ),
          InfoSinkronRow,
          PrefetchHooks Function()
        > {
  $$InfoSinkronTableTableManager(_$LocalDatabase db, $InfoSinkronTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InfoSinkronTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InfoSinkronTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InfoSinkronTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kunci = const Value.absent(),
                Value<String> nilai = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InfoSinkronCompanion(
                kunci: kunci,
                nilai: nilai,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kunci,
                required String nilai,
                Value<int> rowid = const Value.absent(),
              }) => InfoSinkronCompanion.insert(
                kunci: kunci,
                nilai: nilai,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InfoSinkronTable, InfoSinkronRow>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $InfoSinkronTable,
                    InfoSinkronRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InfoSinkronTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $InfoSinkronTable,
      InfoSinkronRow,
      $$InfoSinkronTableFilterComposer,
      $$InfoSinkronTableOrderingComposer,
      $$InfoSinkronTableAnnotationComposer,
      $$InfoSinkronTableCreateCompanionBuilder,
      $$InfoSinkronTableUpdateCompanionBuilder,
      (
        InfoSinkronRow,
        BaseReferences<_$LocalDatabase, $InfoSinkronTable, InfoSinkronRow>,
      ),
      InfoSinkronRow,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$JadwalLokalTableTableManager get jadwalLokal =>
      $$JadwalLokalTableTableManager(_db, _db.jadwalLokal);
  $$AnakLokalTableTableManager get anakLokal =>
      $$AnakLokalTableTableManager(_db, _db.anakLokal);
  $$PendaftaranLokalTableTableManager get pendaftaranLokal =>
      $$PendaftaranLokalTableTableManager(_db, _db.pendaftaranLokal);
  $$PengukuranLokalTableTableManager get pengukuranLokal =>
      $$PengukuranLokalTableTableManager(_db, _db.pengukuranLokal);
  $$PemeriksaanLokalTableTableManager get pemeriksaanLokal =>
      $$PemeriksaanLokalTableTableManager(_db, _db.pemeriksaanLokal);
  $$RujukanLokalTableTableManager get rujukanLokal =>
      $$RujukanLokalTableTableManager(_db, _db.rujukanLokal);
  $$AnakRujukanLokalTableTableManager get anakRujukanLokal =>
      $$AnakRujukanLokalTableTableManager(_db, _db.anakRujukanLokal);
  $$RiwayatAwalLokalTableTableManager get riwayatAwalLokal =>
      $$RiwayatAwalLokalTableTableManager(_db, _db.riwayatAwalLokal);
  $$InfoSinkronTableTableManager get infoSinkron =>
      $$InfoSinkronTableTableManager(_db, _db.infoSinkron);
}

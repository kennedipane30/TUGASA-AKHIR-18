import 'package:dio/dio.dart';

import '../../../core/lokal/local_database.dart';
import '../../../service/rujukan_service.dart';
import '../../../service/sinkron_service.dart';

/// Offline-first untuk surat rujukan bidan.
///
/// - Buat & ubah rujukan disimpan di HP lebih dulu (status pending), lalu
///   dikirim otomatis oleh sinkron. Nomor surat diberikan server saat sinkron.
/// - Daftar & detail rujukan dibaca dari HP (diisi dari GET /sync/pull).
/// - Catat hasil, batal, dan hapus tetap online; jawaban server langsung
///   disimpan ke HP.

LocalDatabase get _db => LocalDatabase.instance;

/// Gangguan jaringan (bukan error dari server).
bool galatJaringanRujukan(Object e) {
  if (e is! DioException) return false;
  if (e.response != null) {
    final kode = e.response!.statusCode ?? 0;
    return kode == 502 || kode == 503 || kode == 504;
  }
  return e.type != DioExceptionType.cancel && e.type != DioExceptionType.badCertificate;
}

/// Baris HP -> JSON berbentuk RujukanDetail server (ditambah status_sync).
Future<Map<String, dynamic>> _jsonRujukan(RujukanRow r, {String bidanNama = ''}) async {
  final j = LocalDatabase.detailServer(r) ?? <String, dynamic>{};
  var anak = j['data_anak'] is Map ? Map<String, dynamic>.from(j['data_anak'] as Map) : null;
  if (anak == null || (anak['nama']?.toString() ?? '').isEmpty) {
    anak = await _db.dataAnakRujukanLokal(r.anakId) ??
        <String, dynamic>{'anak_id': r.anakId, 'nama': r.namaAnak};
  }
  if ((anak['nama']?.toString() ?? '').isEmpty) anak['nama'] = r.namaAnak;
  j
    ..['id'] = r.id
    ..['anak_id'] = r.anakId
    ..['nomor'] = r.nomor
    ..['tanggal'] = r.tanggal
    ..['posyandu'] = r.posyandu
    ..['status'] = r.status
    ..['keluhan'] = r.keluhan
    ..['diagnosis'] = r.diagnosis
    ..['tindakan'] = r.tindakan
    ..['tujuan'] = r.tujuan
    ..['data_anak'] = anak
    ..['status_sync'] = r.statusData == StatusLokal.tersinkron ? '' : r.statusData
    ..['status_server'] = r.statusServer ?? ''
    ..['pesan_sync'] = r.pesanSync ?? '';
  if ((j['bidan_nama']?.toString() ?? '').isEmpty) j['bidan_nama'] = bidanNama;
  return j;
}

Future<RujukanRingkas> _ringkas(RujukanRow r) async {
  final j = await _jsonRujukan(r);
  final anak = j['data_anak'] as Map;
  return RujukanRingkas.fromJson({
    'id': r.id,
    'nomor': r.nomor,
    'tanggal': r.tanggal,
    'anak_id': r.anakId,
    'nama_anak': (anak['nama']?.toString() ?? '').isNotEmpty ? anak['nama'] : r.namaAnak,
    'jenis_kelamin': anak['jenis_kelamin'] ?? '',
    'usia_teks': _s(anak['usia_teks']).isNotEmpty
        ? anak['usia_teks']
        : LocalDatabase.usiaTeks(_s(anak['tanggal_lahir'])),
    'diagnosis': r.diagnosis,
    'tujuan': r.tujuan,
    'status': r.status,
    'status_sync': j['status_sync'],
  });
}

/// Daftar rujukan di HP. [aktif] true = status dirujuk; false = selesai & dibatalkan.
Stream<List<RujukanRingkas>> pantauRujukanLokal({required bool aktif}) {
  return _db.pantauDaftarRujukan(status: aktif ? StatusRujukan.dirujuk : null).asyncMap((rows) async {
    final out = <RujukanRingkas>[];
    for (final r in rows) {
      if (!aktif && r.status == StatusRujukan.dirujuk) continue;
      out.add(await _ringkas(r));
    }
    return out;
  });
}

/// Detail rujukan dari HP; null bila tidak ada.
Future<RujukanDetail?> detailRujukanLokal(String id, {String bidanNama = ''}) async {
  final r = await _db.rujukan(id);
  if (r == null) return null;
  return RujukanDetail.fromJson(await _jsonRujukan(r, bidanNama: bidanNama));
}

/// Pantau detail di HP (berubah saat sinkron selesai, mis. nomor surat diterima).
Stream<RujukanDetail?> pantauDetailRujukanLokal(String id, {String bidanNama = ''}) =>
    _db.pantauRujukan(id).asyncMap((r) async =>
        r == null ? null : RujukanDetail.fromJson(await _jsonRujukan(r, bidanNama: bidanNama)));

/// Detail rujukan: dari HP; bila belum ada di HP (mis. surat lama yang
/// selesai), ambil dari server lalu simpan salinannya.
Future<RujukanDetail> ambilDetailRujukan(String id, {String bidanNama = ''}) async {
  final lokal = await detailRujukanLokal(id, bidanNama: bidanNama);
  if (lokal != null) return lokal;
  final d = await const RujukanService().detailBidan(id);
  await _db.simpanRujukanServer(d.json);
  return d;
}

/// Buat rujukan baru di HP lalu kirim otomatis. Mengembalikan id rujukan.
Future<String> buatRujukanLokal({
  required DataAnakRujukan anak,
  required String keluhan,
  required String diagnosis,
  required String tindakan,
  required String tujuan,
}) async {
  final id = await _db.simpanRujukan(
    anakId: anak.anakId,
    namaAnak: anak.nama,
    keluhan: keluhan,
    diagnosis: diagnosis,
    tindakan: tindakan,
    tujuan: tujuan,
  );
  SinkronService.instance.setelahSimpan();
  return id;
}

/// Ubah isian rujukan yang masih aktif di HP lalu kirim otomatis.
Future<void> ubahRujukanLokal(
  RujukanDetail r, {
  required String keluhan,
  required String diagnosis,
  required String tindakan,
  required String tujuan,
}) async {
  if (await _db.rujukan(r.id) == null) {
    // Surat belum ada di HP: simpan salinan server dulu.
    await _db.simpanRujukanServer(r.json);
  }
  await _db.simpanRujukan(
    id: r.id,
    anakId: r.dataAnak.anakId.isNotEmpty ? r.dataAnak.anakId : _s(r.json['anak_id']),
    namaAnak: r.dataAnak.nama,
    keluhan: keluhan,
    diagnosis: diagnosis,
    tindakan: tindakan,
    tujuan: tujuan,
  );
  SinkronService.instance.setelahSimpan();
}

/// Simpan jawaban server (catat hasil / batal) ke HP.
Future<void> simpanJawabanRujukan(RujukanDetail r) => _db.simpanRujukanServer(r.json);

/// Rujukan dihapus di server: hapus juga di HP.
Future<void> hapusRujukanDiHp(String id) => _db.hapusRujukanLokal(id);

/// "Pakai data server": buang perubahan HP yang gagal terkirim.
Future<void> pakaiDataServerRujukan(String id) => _db.pakaiDataServerRujukan(id);

/// Hapus rujukan yang belum pernah diterima server (hanya ada di HP).
Future<void> hapusRujukanBelumTerkirim(String id) => _db.hapusRujukanLokal(id);

String _s(dynamic v) => v == null ? '' : v.toString();
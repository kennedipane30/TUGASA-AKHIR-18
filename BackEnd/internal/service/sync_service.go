package service

// Delta sync (offline-first): HP menyimpan data lebih dulu di database lokal, lalu
//   - PUSH: mengirim data tertunda per paket (maks. BatasPaketSync), server menjawab per data;
//   - PULL: mengambil perubahan sejak waktu sinkron terakhir (jam server), hanya posyandunya.
//
// Data yang dapat di-push: pengukuran (kader), pemeriksaan bidan (bidan; catatan +
// imunisasi + suplemen + KPSP sebagai satu paket), dan rujukan (bidan; buat & ubah).
// Pull mengirim jadwal, pendaftaran, anak, pengukuran, pemeriksaan bidan, dan rujukan
// posyandu tersebut.

import (
	"context"
	"encoding/json"
	"errors"
	"log"
	"sort"
	"strings"
	"time"

	"posyandu-api/internal/models"
	"posyandu-api/internal/repository"

	"github.com/google/uuid"
)

const (
	BatasPaketSync = 20 // data per paket push
	// HariAwalSync: sinkron pertama mengambil jadwal sejak sekian hari lalu.
	HariAwalSync = 90

	TabelSyncAnak        = "anak"
	TabelSyncPendaftaran = "pendaftaran"
	TabelSyncPengukuran  = "pengukuran"
	TabelSyncPemeriksaan = "pemeriksaan_bidan"
	TabelSyncRujukan     = "rujukan"
	TabelSyncRiwayatAwal = "riwayat_imunisasi_awal"

	// Status jawaban push per data (selain models.StatusDataTersinkron/Konflik/Dikunci).
	StatusSyncDitolak = "ditolak" // data tidak valid / tidak ditemukan; HP menandai gagal
	StatusSyncError   = "error"   // gangguan server; HP tetap pending dan mencoba lagi
)

// urutanTabelSync: anak -> pendaftaran -> pengukuran (data induk lebih dulu).
var urutanTabelSync = map[string]int{
	// riwayat imunisasi awal sebelum pemeriksaan bidan: imunisasi hari ini
	// diperiksa terhadap riwayat anak.
	TabelSyncAnak: 0, TabelSyncPendaftaran: 1, TabelSyncPengukuran: 2, TabelSyncRiwayatAwal: 3,
	TabelSyncPemeriksaan: 4, TabelSyncRujukan: 5,
}

type SyncService struct {
	repo      *repository.SyncRepository
	pelayanan *PelayananService
	rujukan   *RujukanService
	imunisasi *ImunisasiService
}

// SetImunisasi: aktifkan sinkron riwayat imunisasi awal dari HP bidan.
func (s *SyncService) SetImunisasi(i *ImunisasiService) { s.imunisasi = i }

// SetRujukan: aktifkan sinkron rujukan (push buat/ubah & pull daftar rujukan).
func (s *SyncService) SetRujukan(r *RujukanService) { s.rujukan = r }

func NewSyncService(r *repository.SyncRepository, p *PelayananService) *SyncService {
	return &SyncService{repo: r, pelayanan: p}
}

// InfoPerangkat: dari header X-Perangkat-ID, X-Platform, X-Nama-Perangkat, X-Versi-Aplikasi.
type InfoPerangkat struct {
	ID       uuid.UUID
	Platform string
	Nama     string
	Versi    string
}

// ---------------------------------------------------------------- health

type HasilHealth struct {
	Status      string    `json:"status"` // ok | db_gagal
	WaktuServer time.Time `json:"waktu_server"`
}

func (s *SyncService) Health(ctx context.Context) HasilHealth {
	h := HasilHealth{Status: "ok", WaktuServer: time.Now()}
	if err := s.repo.Ping(ctx); err != nil {
		log.Printf("health: database tidak merespons: %v", err)
		h.Status = "db_gagal"
	}
	return h
}

// ---------------------------------------------------------------- push

// ItemPush: satu data dari antrean HP.
//
//	{"tabel":"pengukuran","id":"<uuid dari HP>","version":1,
//	 "pendaftaran_id":"<uuid>","data":{"bb_kg":10.2,"tb_cm":80, ...}}
//	{"tabel":"pemeriksaan_bidan","id":"<uuid dari HP>","version":1,
//	 "pendaftaran_id":"<uuid>","data":{"catatan_evaluasi":"...","imunisasi":[...], ...}}
type ItemPush struct {
	Tabel         string          `json:"tabel"`
	ID            string          `json:"id"`
	Version       int             `json:"version"`
	PendaftaranID string          `json:"pendaftaran_id"`
	Data          json.RawMessage `json:"data"`
}

type PushInput struct {
	Items []ItemPush `json:"items"`
}

// HasilItemPush: jawaban per data. Data = isi terbaru di server (untuk disimpan HP,
// termasuk saat konflik/dikunci agar kader bisa memilih "pakai data server").
type HasilItemPush struct {
	Tabel   string `json:"tabel"`
	ID      string `json:"id"`
	Status  string `json:"status"` // tersinkron | konflik | dikunci | ditolak | error
	Pesan   string `json:"pesan,omitempty"`
	Version int    `json:"version,omitempty"`
	Data    any    `json:"data,omitempty"`
}

type HasilPush struct {
	WaktuServer time.Time       `json:"waktu_server"`
	Hasil       []HasilItemPush `json:"hasil"`
}

func (s *SyncService) Push(userID uint, role, pos string, dev InfoPerangkat, in PushInput) (*HasilPush, error) {
	if dev.ID == uuid.Nil {
		return nil, validasi("header X-Perangkat-ID wajib diisi (UUID perangkat)")
	}
	if len(in.Items) == 0 {
		return nil, validasi("items kosong")
	}
	if len(in.Items) > BatasPaketSync {
		return nil, validasi("maksimal %d data per paket", BatasPaketSync)
	}
	s.catatPerangkat(userID, dev)

	// Data induk lebih dulu; urutan kiriman HP (lama -> baru) dipertahankan.
	items := append([]ItemPush(nil), in.Items...)
	sort.SliceStable(items, func(i, j int) bool {
		return urutanTabel(items[i].Tabel) < urutanTabel(items[j].Tabel)
	})

	out := &HasilPush{WaktuServer: time.Now(), Hasil: make([]HasilItemPush, 0, len(items))}
	for _, it := range items {
		out.Hasil = append(out.Hasil, s.pushSatu(userID, role, pos, dev.ID, it))
	}
	return out, nil
}

func urutanTabel(t string) int {
	if u, ok := urutanTabelSync[t]; ok {
		return u
	}
	return len(urutanTabelSync)
}

// roleTabelSync: role yang boleh mengirim setiap tabel.
var roleTabelSync = map[string]string{
	TabelSyncPengukuran:  string(models.RoleKader),
	TabelSyncPemeriksaan: string(models.RoleBidan),
	TabelSyncRujukan:     string(models.RoleBidan),
	TabelSyncRiwayatAwal: string(models.RoleBidan),
}

func (s *SyncService) pushSatu(userID uint, role, pos string, devID uuid.UUID, it ItemPush) HasilItemPush {
	h := HasilItemPush{Tabel: it.Tabel, ID: it.ID}
	boleh, dikenal := roleTabelSync[it.Tabel]
	if !dikenal {
		h.Status, h.Pesan = StatusSyncDitolak, "tabel belum didukung untuk sinkronisasi"
		return h
	}
	if role != boleh {
		h.Status, h.Pesan = StatusSyncDitolak, "akun ini tidak berhak mengirim data "+it.Tabel
		return h
	}
	id, err := uuid.Parse(strings.TrimSpace(it.ID))
	if err != nil {
		h.Status, h.Pesan = StatusSyncDitolak, "id tidak valid"
		return h
	}
	ver := it.Version
	if ver < 1 {
		ver = 1
	}
	opsi := OpsiSync{ID: id, Version: ver, Perangkat: devID}

	// Rujukan tidak terikat kunjungan (pendaftaran): anak_id ada di dalam data.
	if it.Tabel == TabelSyncRujukan {
		if s.rujukan == nil {
			h.Status, h.Pesan = StatusSyncDitolak, "sinkron rujukan belum aktif di server"
			return h
		}
		var data RujukanSyncInput
		if err := json.Unmarshal(it.Data, &data); err != nil {
			h.Status, h.Pesan = StatusSyncDitolak, "data rujukan tidak valid"
			return h
		}
		d, err := s.rujukan.SimpanSync(userID, pos, data, opsi)
		if d != nil {
			isiHasil(&h, d, d.Version, err)
		} else {
			isiHasil(&h, nil, 0, err)
		}
		return h
	}

	// Riwayat imunisasi awal: per anak (anak_id ada di dalam data).
	if it.Tabel == TabelSyncRiwayatAwal {
		if s.imunisasi == nil {
			h.Status, h.Pesan = StatusSyncDitolak, "sinkron riwayat imunisasi belum aktif di server"
			return h
		}
		var data RiwayatAwalSyncInput
		if err := json.Unmarshal(it.Data, &data); err != nil {
			h.Status, h.Pesan = StatusSyncDitolak, "data riwayat imunisasi tidak valid"
			return h
		}
		k, err := s.imunisasi.SimpanRiwayatAwalSync(userID, pos, data)
		if k != nil {
			isiHasil(&h, k, 1, err)
		} else {
			isiHasil(&h, nil, 0, err)
		}
		return h
	}

	pid, err := uuid.Parse(strings.TrimSpace(it.PendaftaranID))
	if err != nil {
		h.Status, h.Pesan = StatusSyncDitolak, "pendaftaran_id tidak valid"
		return h
	}

	switch it.Tabel {
	case TabelSyncPengukuran:
		var data PengukuranInput
		if err := json.Unmarshal(it.Data, &data); err != nil {
			h.Status, h.Pesan = StatusSyncDitolak, "data pengukuran tidak valid"
			return h
		}
		m, err := s.pelayanan.CatatPengukuranSync(userID, pos, pid, data, opsi)
		if m != nil && m.ID != uuid.Nil {
			isiHasil(&h, m, m.Version, err)
		} else {
			isiHasil(&h, nil, 0, err)
		}
	case TabelSyncPemeriksaan:
		var data CatatanBidanInput
		if err := json.Unmarshal(it.Data, &data); err != nil {
			h.Status, h.Pesan = StatusSyncDitolak, "data pemeriksaan tidak valid"
			return h
		}
		d, err := s.pelayanan.SimpanCatatanSync(userID, pos, pid, data, opsi)
		if d != nil && d.Catatan != nil {
			isiHasil(&h, paketDariDetail(d), d.Catatan.Version, err)
		} else {
			isiHasil(&h, nil, 0, err)
		}
	}
	return h
}

// PaketPemeriksaan: pemeriksaan bidan satu kunjungan beserta rinciannya. HP mengganti
// seluruh imunisasi/suplemen/KPSP kunjungan tersebut dengan isi paket ini.
type PaketPemeriksaan struct {
	PendaftaranID uuid.UUID               `json:"pendaftaran_id"`
	Catatan       models.PemeriksaanBidan `json:"catatan"`
	Imunisasi     []models.ImunisasiAnak  `json:"imunisasi"`
	Suplemen      []models.SuplemenAnak   `json:"suplemen"`
	Kpsp          *models.HasilKpsp       `json:"kpsp"`
}

func paketDariDetail(d *DetailBidan) *PaketPemeriksaan {
	p := &PaketPemeriksaan{
		PendaftaranID: d.Catatan.PendaftaranID,
		Catatan:       *d.Catatan,
		Imunisasi:     d.Imunisasi,
		Suplemen:      d.Suplemen,
		Kpsp:          d.Kpsp,
	}
	if p.Imunisasi == nil {
		p.Imunisasi = []models.ImunisasiAnak{}
	}
	if p.Suplemen == nil {
		p.Suplemen = []models.SuplemenAnak{}
	}
	return p
}

// isiHasil: ubah hasil/error layanan menjadi status per data.
func isiHasil(h *HasilItemPush, data any, version int, err error) {
	if data != nil {
		h.Version = version
		h.Data = data
	}
	var es ErrSinkron
	var ev ErrValidasi
	var ek ErrKonflik
	var et ErrTerlarang
	switch {
	case err == nil:
		h.Status = models.StatusDataTersinkron
	case errors.As(err, &es):
		h.Status, h.Pesan = es.Status, es.Pesan
	case errors.As(err, &ev):
		h.Status, h.Pesan = StatusSyncDitolak, ev.Pesan
	case errors.As(err, &ek):
		h.Status, h.Pesan = StatusSyncDitolak, ek.Pesan
	case errors.As(err, &et):
		h.Status, h.Pesan = StatusSyncDitolak, et.Pesan
	case errors.Is(err, ErrJadwalTidakAda), errors.Is(err, ErrPendaftaranTidakAda), errors.Is(err, ErrAnakTidakAda):
		h.Status, h.Pesan = StatusSyncDitolak, err.Error()
	default:
		log.Printf("sync push %s %s gagal: %v", h.Tabel, h.ID, err)
		h.Status, h.Pesan = StatusSyncError, "gangguan server, data akan dikirim ulang"
		h.Data, h.Version = nil, 0
	}
}

// ---------------------------------------------------------------- pull

type DataDihapus struct {
	Tabel string    `json:"tabel"`
	ID    uuid.UUID `json:"id"`
}

// HasilPull: WaktuServer disimpan HP sebagai "since" pull berikutnya (jam server, bukan jam HP).
type HasilPull struct {
	WaktuServer time.Time               `json:"waktu_server"`
	Awal        bool                    `json:"awal"` // true = sinkron pertama (data lengkap)
	Jadwal      []models.JadwalPosyandu `json:"jadwal"`
	Pendaftaran []models.Pendaftaran    `json:"pendaftaran"`
	Anak        []models.Anak           `json:"anak"`
	Pengukuran  []models.Pengukuran     `json:"pengukuran"`
	Pemeriksaan []PaketPemeriksaan      `json:"pemeriksaan_bidan"`
	Rujukan     []RujukanDetail         `json:"rujukan"`
	AnakRujukan []DataAnakRujukan       `json:"anak_rujukan"` // data form rujukan (bidan)
	Dihapus     []DataDihapus           `json:"dihapus"`
}

// Pull: since kosong = sinkron pertama. Waktu server dicatat SEBELUM kueri agar perubahan
// selama kueri berjalan ikut terambil pada pull berikutnya (filter >=, HP menimpa per id).
func (s *SyncService) Pull(userID uint, role, pos string, dev InfoPerangkat, since string) (*HasilPull, error) {
	out := &HasilPull{WaktuServer: time.Now(), Dihapus: []DataDihapus{}}
	rg := repository.RentangSync{Awal: hariIni().AddDate(0, 0, -HariAwalSync)}
	if t := strings.TrimSpace(since); t != "" {
		v, err := time.Parse(time.RFC3339Nano, t)
		if err != nil {
			return nil, validasi("since harus format RFC3339, mis. 2026-11-30T10:00:00+07:00")
		}
		rg.Since = &v
	} else {
		out.Awal = true
	}
	if dev.ID != uuid.Nil {
		s.catatPerangkat(userID, dev)
	}

	jadwal, err := s.repo.Jadwal(pos, rg)
	if err != nil {
		return nil, err
	}
	pendaftaran, err := s.repo.Pendaftaran(pos, rg)
	if err != nil {
		return nil, err
	}
	anak, err := s.repo.Anak(pos, rg)
	if err != nil {
		return nil, err
	}
	ukur, err := s.repo.Pengukuran(pos, rg)
	if err != nil {
		return nil, err
	}
	periksa, err := s.repo.Pemeriksaan(pos, rg)
	if err != nil {
		return nil, err
	}
	// Rujukan & data anak untuk form rujukan hanya untuk bidan.
	bidanRujukan := s.rujukan != nil && role == string(models.RoleBidan)
	var rujuk []models.Rujukan
	var idAnakRujukan []uuid.UUID
	if bidanRujukan {
		if rujuk, err = s.repo.Rujukan(pos, rg); err != nil {
			return nil, err
		}
		if idAnakRujukan, err = s.repo.AnakRujukan(pos, rg); err != nil {
			return nil, err
		}
	}

	// Pisahkan data terhapus (soft delete) agar HP ikut menghapusnya.
	out.Jadwal = pisahHapus(jadwal, TabelSyncJadwal, &out.Dihapus,
		func(m models.JadwalPosyandu) (uuid.UUID, bool) { return m.ID, m.DeletedAt.Valid })
	out.Pendaftaran = pisahHapus(pendaftaran, TabelSyncPendaftaran, &out.Dihapus,
		func(m models.Pendaftaran) (uuid.UUID, bool) { return m.ID, m.DeletedAt.Valid })
	out.Anak = pisahHapus(anak, TabelSyncAnak, &out.Dihapus,
		func(m models.Anak) (uuid.UUID, bool) { return m.ID, m.DeletedAt.Valid })
	out.Pengukuran = pisahHapus(ukur, TabelSyncPengukuran, &out.Dihapus,
		func(m models.Pengukuran) (uuid.UUID, bool) { return m.ID, m.DeletedAt.Valid })
	aktif := pisahHapus(periksa, TabelSyncPemeriksaan, &out.Dihapus,
		func(m models.PemeriksaanBidan) (uuid.UUID, bool) { return m.ID, m.DeletedAt.Valid })
	if out.Pemeriksaan, err = s.paketPemeriksaan(aktif); err != nil {
		return nil, err
	}
	out.Rujukan = []RujukanDetail{}
	out.AnakRujukan = []DataAnakRujukan{}
	if bidanRujukan {
		rujukAktif := pisahHapus(rujuk, TabelSyncRujukan, &out.Dihapus,
			func(m models.Rujukan) (uuid.UUID, bool) { return m.ID, m.DeletedAt.Valid })
		out.Rujukan = s.rujukan.DetailSync(rujukAktif)
		out.AnakRujukan = s.rujukan.DataAnakSync(idAnakRujukan)
	}
	return out, nil
}

// paketPemeriksaan: lengkapi pemeriksaan bidan dengan imunisasi, suplemen, dan KPSP kunjungannya.
func (s *SyncService) paketPemeriksaan(list []models.PemeriksaanBidan) ([]PaketPemeriksaan, error) {
	out := make([]PaketPemeriksaan, 0, len(list))
	if len(list) == 0 {
		return out, nil
	}
	ids := make([]uuid.UUID, 0, len(list))
	for _, c := range list {
		ids = append(ids, c.PendaftaranID)
	}
	r := s.pelayanan.repo
	imun, err := r.ListImunisasi(ids)
	if err != nil {
		return nil, err
	}
	sup, err := r.ListSuplemen(ids)
	if err != nil {
		return nil, err
	}
	kpsp, err := r.ListKpsp(ids)
	if err != nil {
		return nil, err
	}
	petaImun := map[uuid.UUID][]models.ImunisasiAnak{}
	for _, x := range imun {
		if x.PendaftaranID != nil {
			petaImun[*x.PendaftaranID] = append(petaImun[*x.PendaftaranID], x)
		}
	}
	petaSup := map[uuid.UUID][]models.SuplemenAnak{}
	for _, x := range sup {
		if x.PendaftaranID != nil {
			petaSup[*x.PendaftaranID] = append(petaSup[*x.PendaftaranID], x)
		}
	}
	petaKpsp := map[uuid.UUID]*models.HasilKpsp{}
	for i := range kpsp {
		if kpsp[i].PendaftaranID != nil {
			petaKpsp[*kpsp[i].PendaftaranID] = &kpsp[i]
		}
	}
	for _, c := range list {
		p := PaketPemeriksaan{
			PendaftaranID: c.PendaftaranID,
			Catatan:       c,
			Imunisasi:     petaImun[c.PendaftaranID],
			Suplemen:      petaSup[c.PendaftaranID],
			Kpsp:          petaKpsp[c.PendaftaranID],
		}
		if p.Imunisasi == nil {
			p.Imunisasi = []models.ImunisasiAnak{}
		}
		if p.Suplemen == nil {
			p.Suplemen = []models.SuplemenAnak{}
		}
		out = append(out, p)
	}
	return out, nil
}

const TabelSyncJadwal = "jadwal_posyandu"

func pisahHapus[T any](list []T, tabel string, dihapus *[]DataDihapus, info func(T) (uuid.UUID, bool)) []T {
	aktif := make([]T, 0, len(list))
	for _, x := range list {
		id, hapus := info(x)
		if hapus {
			*dihapus = append(*dihapus, DataDihapus{Tabel: tabel, ID: id})
			continue
		}
		aktif = append(aktif, x)
	}
	return aktif
}

// ---------------------------------------------------------------- perangkat

func (s *SyncService) catatPerangkat(userID uint, dev InfoPerangkat) {
	if err := s.repo.CatatPerangkat(dev.ID, userID,
		notifPotong(dev.Platform, 20), notifPotong(dev.Nama, 100), notifPotong(dev.Versi, 20), time.Now()); err != nil {
		log.Printf("sync: gagal mencatat perangkat %s: %v", dev.ID, err)
	}
}

// PerangkatPosyandu: untuk sekretaris, kapan terakhir setiap HP melakukan sinkron.
func (s *SyncService) PerangkatPosyandu(pos string) ([]repository.PerangkatSinkron, error) {
	return s.repo.PerangkatPosyandu(pos)
}
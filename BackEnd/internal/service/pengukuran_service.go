package service

// Pendataan kader: antrean anak yang sudah check-in, dan pencatatan pengukuran
// anak (berat, tinggi, lingkar kepala, LILA, keluhan).

import (
	"errors"
	"fmt"
	"log"
	"sort"
	"strings"
	"time"

	"posyandu-api/internal/models"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

// Fitur kader: antrean pendataan dan pencatatan pengukuran anak
// (berat, tinggi, lingkar kepala, LILA, keluhan).

type PengukuranInput struct {
	BbKg            float64  `json:"bb_kg" binding:"required"`
	TbCm            float64  `json:"tb_cm" binding:"required"`
	CaraUkur        string   `json:"cara_ukur"` // berbaring | berdiri (kosong = otomatis dari usia)
	LingkarKepalaCm *float64 `json:"lingkar_kepala_cm"`
	LilaCm          *float64 `json:"lila_cm"`
	Keluhan         string   `json:"keluhan"`
	SedangSakit     bool     `json:"sedang_sakit"`
	AsiEksklusif    bool     `json:"asi_eksklusif"`
	Catatan         string   `json:"catatan"`
}

type AntreanItem struct {
	PendaftaranID     uuid.UUID                `json:"pendaftaran_id"`
	AnakID            uuid.UUID                `json:"anak_id"`
	Nama              string                   `json:"nama"`
	JenisKelamin      string                   `json:"jenis_kelamin"`
	TanggalLahir      string                   `json:"tanggal_lahir"` // YYYY-MM-DD, untuk usia detail di aplikasi
	UsiaBulan         int                      `json:"usia_bulan"`
	NomorAntrean      *int16                   `json:"nomor_antrean"`
	StatusKehadiran   string                   `json:"status_kehadiran"`
	Sumber            string                   `json:"sumber"`
	SudahDiukur       bool                     `json:"sudah_diukur"`
	SudahDicatatBidan bool                     `json:"sudah_dicatat_bidan"`
	StatusGizi        *models.StatusGizi       `json:"status_gizi"`
	Penilaian         *models.PenilaianTimbang `json:"penilaian"`
}

// AntreanKader: antrean pendataan, yaitu anak yang sudah check-in pada satu jadwal di posyandu kader.
func (s *PelayananService) AntreanKader(jadwalID uuid.UUID, pos string) ([]AntreanItem, error) {
	if _, err := s.jadwalPos(jadwalID, pos); err != nil {
		return nil, err
	}
	list, err := s.jadwal.ListPendaftaranJadwal(jadwalID, "sudah_checkin")
	if err != nil {
		return nil, err
	}
	sort.SliceStable(list, func(i, j int) bool {
		a, b := list[i].WaktuCheckin, list[j].WaktuCheckin
		if a == nil || b == nil {
			return a != nil
		}
		return a.Before(*b)
	})
	ids := idPendaftaran(list)
	ukur, err := s.repo.ListPengukuran(ids)
	if err != nil {
		return nil, err
	}
	periksa, err := s.repo.ListPemeriksaan(ids)
	if err != nil {
		return nil, err
	}
	adaUkur := map[uuid.UUID]bool{}
	ukurPer := map[uuid.UUID]uuid.UUID{}
	for _, u := range ukur {
		adaUkur[u.PendaftaranID] = true
		ukurPer[u.PendaftaranID] = u.ID
	}
	nilai, err := s.petaPenilaian(ukur)
	if err != nil {
		return nil, err
	}
	petaGizi := map[uuid.UUID]models.StatusGizi{}
	if s.gizi != nil {
		ukurIDs := make([]uuid.UUID, 0, len(ukur))
		for _, u := range ukur {
			ukurIDs = append(ukurIDs, u.ID)
		}
		if petaGizi, err = s.gizi.PetaPengukuran(ukurIDs); err != nil {
			return nil, err
		}
	}
	adaCatatan := map[uuid.UUID]bool{}
	for _, c := range periksa {
		adaCatatan[c.PendaftaranID] = true
	}

	now := time.Now()
	out := make([]AntreanItem, 0, len(list))
	for _, p := range list {
		it := AntreanItem{
			PendaftaranID:     p.ID,
			AnakID:            p.AnakID,
			NomorAntrean:      p.NomorAntrean,
			StatusKehadiran:   p.StatusKehadiran,
			Sumber:            p.Sumber,
			SudahDiukur:       adaUkur[p.ID],
			SudahDicatatBidan: adaCatatan[p.ID],
		}
		if n, ok := nilai[ukurPer[p.ID]]; ok && adaUkur[p.ID] {
			nn := n
			it.Penilaian = &nn
		}
		if g, ok := petaGizi[ukurPer[p.ID]]; ok && adaUkur[p.ID] {
			gg := g
			it.StatusGizi = &gg
		}
		if p.Anak != nil {
			it.Nama = p.Anak.Nama
			it.JenisKelamin = p.Anak.JenisKelamin
			it.TanggalLahir = p.Anak.TanggalLahir.Format("2006-01-02")
			it.UsiaBulan = usiaBulan(p.Anak.TanggalLahir, now)
		}
		out = append(out, it)
	}
	return out, nil
}

// OpsiSync: data tambahan bila pengukuran dikirim dari antrean HP (delta sync).
// nil = input langsung (online) seperti sebelumnya.
type OpsiSync struct {
	ID        uuid.UUID // UUID dibuat di HP; kirim ulang tidak membuat data dobel
	Version   int       // version data di HP (baru = 1, diubah = version server + 1)
	Perangkat uuid.UUID // HP pengirim (perangkat_asal)
}

func (s *PelayananService) CatatPengukuran(kaderID uint, pos string, pendaftaranID uuid.UUID, in PengukuranInput) (*models.Pengukuran, error) {
	return s.catatPengukuran(kaderID, pos, pendaftaranID, in, nil)
}

// CatatPengukuranSync: pengukuran dari antrean HP. Aturan version:
//   - data belum ada di server          -> dibuat dengan UUID dari HP
//   - version HP = version server + 1   -> perubahan diterima
//   - version HP = version server dan
//     dikirim HP yang sama             -> kirim ulang (jawaban sebelumnya hilang), ditimpa tanpa dobel
//   - selain itu                        -> konflik (data sudah diubah perangkat/pengguna lain)
func (s *PelayananService) CatatPengukuranSync(kaderID uint, pos string, pendaftaranID uuid.UUID, in PengukuranInput, opsi OpsiSync) (*models.Pengukuran, error) {
	return s.catatPengukuran(kaderID, pos, pendaftaranID, in, &opsi)
}

func (s *PelayananService) catatPengukuran(kaderID uint, pos string, pendaftaranID uuid.UUID, in PengukuranInput, sync *OpsiSync) (*models.Pengukuran, error) {
	p, err := s.pendaftaranPos(pendaftaranID, pos)
	if err != nil {
		return nil, err
	}
	if p.StatusKehadiran != "sudah_checkin" {
		return nil, konflik("anak belum check-in, pengukuran belum dapat dicatat")
	}
	if err := cekSesiSudahMulai(p.Jadwal); err != nil {
		return nil, err
	}
	if p.Anak == nil {
		return nil, ErrAnakTidakAda
	}
	lama, err := s.repo.GetPengukuran(p.ID)
	if errors.Is(err, gorm.ErrRecordNotFound) {
		lama, err = nil, nil
	}
	if err != nil {
		return nil, err
	}
	if sync != nil {
		if err := s.cekVersiSync(p.ID, lama, sync); err != nil {
			return lama, err
		}
		// Kirim ulang dengan isi yang sama (jawaban server sebelumnya tidak sampai ke HP):
		// tidak disimpan ulang, cukup dijawab berhasil.
		if lama != nil && sync.Version == lama.Version && samaIsiPengukuran(lama, in) {
			return lama, nil
		}
	}
	// Urutan pencatatan bebas: bidan boleh mencatat lebih dulu (pengukuran kader
	// tertunda/offline). Pengukuran BARU selalu diterima agar data kader tidak hilang,
	// juga setelah jadwal selesai (data tertunda dari HP). Yang dikunci setelah jadwal
	// selesai hanya MENGUBAH pengukuran yang sudah ada.
	if lama != nil && jadwalSelesai(p.Jadwal) {
		return lama, ErrSinkron{Status: models.StatusDataDikunci,
			Pesan: "jadwal posyandu sudah selesai, pengukuran tidak dapat diubah lagi"}
	}

	// validasi angka
	if err := positif(in.BbKg, "berat badan (kg)"); err != nil {
		return nil, err
	}
	if err := positif(in.TbCm, "tinggi/panjang badan (cm)"); err != nil {
		return nil, err
	}
	if in.LingkarKepalaCm != nil {
		if err := positif(*in.LingkarKepalaCm, "lingkar kepala (cm)"); err != nil {
			return nil, err
		}
	}
	if in.LilaCm != nil {
		if err := positif(*in.LilaCm, "lingkar lengan atas (cm)"); err != nil {
			return nil, err
		}
	}

	// Tanggal ukur = tanggal jadwal posyandu (bukan jam HP / jam server saat data
	// tertunda baru terkirim), agar usia & status gizi tetap benar.
	hari := tanggalJadwal(p.Jadwal)
	usia := usiaBulan(p.Anak.TanggalLahir, hari)
	cara := strings.TrimSpace(in.CaraUkur)
	switch cara {
	case "berbaring", "berdiri":
	case "":
		cara = "berdiri"
		if usia < 24 {
			cara = "berbaring"
		}
	default:
		return nil, validasi("cara_ukur harus berbaring atau berdiri")
	}

	// peringatan bila angka berubah tidak wajar dari kunjungan sebelumnya
	var peringatan []string
	prev, err := s.repo.PengukuranSebelumnya(p.AnakID, p.ID)
	switch {
	case err == nil:
		if in.BbKg < prev.BbKg-0.3 {
			peringatan = append(peringatan, fmt.Sprintf("BB lebih rendah dari kunjungan sebelumnya (%.1f kg)", prev.BbKg))
		}
		if in.BbKg > prev.BbKg+3 {
			peringatan = append(peringatan, fmt.Sprintf("BB naik lebih dari 3 kg dari kunjungan sebelumnya (%.1f kg)", prev.BbKg))
		}
		if in.TbCm < prev.TbCm-0.5 {
			peringatan = append(peringatan, fmt.Sprintf("TB lebih rendah dari kunjungan sebelumnya (%.1f cm)", prev.TbCm))
		}
	case errors.Is(err, gorm.ErrRecordNotFound):
	default:
		return nil, err
	}

	m := lama
	baru := lama == nil
	if baru {
		m = &models.Pengukuran{
			PendaftaranID: p.ID,
			AnakID:        p.AnakID,
			TanggalUkur:   hari,
			DicatatOleh:   kaderID,
			Version:       1,
		}
		if sync != nil {
			m.ID = sync.ID
		}
	} else if sync == nil || sync.Version > m.Version {
		m.Version++
	}
	if sync != nil {
		dev := sync.Perangkat
		m.PerangkatAsal = &dev
	}
	m.StatusData = models.StatusDataTersinkron
	m.UsiaBulan = int16(usia)
	m.BbKg = in.BbKg
	m.TbCm = in.TbCm
	m.CaraUkur = cara
	m.LingkarKepalaCm = in.LingkarKepalaCm
	m.LilaCm = in.LilaCm
	m.Keluhan = strings.TrimSpace(in.Keluhan)
	m.SedangSakit = in.SedangSakit
	m.AsiEksklusif = in.AsiEksklusif
	m.Catatan = strings.TrimSpace(in.Catatan)
	m.PeringatanValidasi = strings.Join(peringatan, "; ")

	if baru {
		err = s.repo.CreatePengukuran(m)
	} else {
		err = s.repo.SavePengukuran(m)
	}
	if err != nil {
		return nil, err
	}
	// Hitung z-score dan status gizi (WHO). Kegagalan tidak membatalkan pengukuran.
	if s.gizi != nil {
		if _, err := s.gizi.HitungDanSimpan(p.Anak, m); err != nil {
			log.Printf("status gizi pengukuran %s gagal dihitung: %v", m.ID, err)
		}
	}
	// Penilaian N/T (KBM), 2T, dan BGM. Kegagalan tidak membatalkan pengukuran.
	if s.kbm != nil {
		pengirim := kaderID
		if _, err := s.kbm.NilaiDanKabari(p.Anak, m, &pengirim); err != nil {
			log.Printf("penilaian KBM pengukuran %s gagal: %v", m.ID, err)
		}
	}
	s.hubungkanPemeriksaan(p, m, baru, kaderID)
	return m, nil
}

// hubungkanPemeriksaan: bila bidan sudah mencatat pemeriksaan lebih dulu, pengukuran
// kader dihubungkan ke catatan itu dan bidan dikabari untuk meninjau ulang
// (saran gizi bidan dibuat sebelum BB/TB tersedia). Kegagalan tidak membatalkan pengukuran.
func (s *PelayananService) hubungkanPemeriksaan(p *models.Pendaftaran, m *models.Pengukuran, baru bool, kaderID uint) {
	c, err := s.repo.GetPemeriksaan(p.ID)
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return
	}
	if err != nil {
		log.Printf("pemeriksaan bidan untuk pendaftaran %s gagal dibaca: %v", p.ID, err)
		return
	}
	if c.PengukuranID == nil || *c.PengukuranID != m.ID {
		c.PengukuranID = idPengukuran(m)
		c.Version++
		if err := s.repo.SavePemeriksaan(c); err != nil {
			log.Printf("pengukuran %s gagal dihubungkan ke pemeriksaan bidan: %v", m.ID, err)
		}
	}
	if s.notif != nil && p.Anak != nil && p.Jadwal != nil {
		a, j, u := *p.Anak, *p.Jadwal, *m
		pengirim := kaderID
		go s.notif.PengukuranSusulan(&j, &a, &u, baru, &pengirim)
	}
}

// PengukuranKader: data pengukuran satu kunjungan (nil bila belum diinput kader).
func (s *PelayananService) PengukuranKader(pos string, pendaftaranID uuid.UUID) (*models.Pengukuran, error) {
	if _, err := s.pendaftaranPos(pendaftaranID, pos); err != nil {
		return nil, err
	}
	m, err := s.repo.GetPengukuran(pendaftaranID)
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	return m, nil
}

// cekVersiSync: aturan version delta sync (lihat CatatPengukuranSync).
func (s *PelayananService) cekVersiSync(pendaftaranID uuid.UUID, lama *models.Pengukuran, sync *OpsiSync) error {
	if sync.ID == uuid.Nil {
		return validasi("id pengukuran dari HP wajib diisi")
	}
	if lama == nil {
		// UUID sudah dipakai pengukuran kunjungan lain (termasuk yang terhapus): tolak.
		if lain, err := s.repo.GetPengukuranID(sync.ID); err == nil && lain.PendaftaranID != pendaftaranID {
			return validasi("id pengukuran sudah dipakai kunjungan lain")
		} else if err != nil && !errors.Is(err, gorm.ErrRecordNotFound) {
			return err
		}
		return nil
	}
	return aturanVersiSync(lama.ID, lama.Version, lama.PerangkatAsal, sync, "pengukuran")
}

// aturanVersiSync: data sudah ada di server; bandingkan id, version, dan HP pengirim.
func aturanVersiSync(id uuid.UUID, version int, perangkat *uuid.UUID, sync *OpsiSync, nama string) error {
	if id != sync.ID {
		return ErrSinkron{Status: models.StatusDataKonflik,
			Pesan: nama + " kunjungan ini sudah dicatat dari perangkat lain"}
	}
	samaHP := perangkat != nil && *perangkat == sync.Perangkat
	switch {
	case sync.Version == version+1:
		return nil
	case sync.Version == version && samaHP:
		return nil // kirim ulang dari HP yang sama
	default:
		return ErrSinkron{Status: models.StatusDataKonflik,
			Pesan: fmt.Sprintf("%s sudah diubah pengguna lain (versi server %d, versi HP %d)", nama, version, sync.Version)}
	}
}

// tanggalJadwal: tanggal jadwal posyandu (format sama dengan hariIni).
func tanggalJadwal(j *models.JadwalPosyandu) time.Time {
	if j == nil || j.Tanggal.IsZero() {
		return hariIni()
	}
	t := j.Tanggal
	return time.Date(t.Year(), t.Month(), t.Day(), 0, 0, 0, 0, time.UTC)
}

// samaIsiPengukuran: isi kiriman HP sama dengan data server (deteksi kirim ulang).
func samaIsiPengukuran(m *models.Pengukuran, in PengukuranInput) bool {
	samaPtr := func(a, b *float64) bool {
		if a == nil || b == nil {
			return a == nil && b == nil
		}
		return *a == *b
	}
	cara := strings.TrimSpace(in.CaraUkur)
	return m.BbKg == in.BbKg && m.TbCm == in.TbCm &&
		(cara == "" || cara == m.CaraUkur) &&
		samaPtr(m.LingkarKepalaCm, in.LingkarKepalaCm) && samaPtr(m.LilaCm, in.LilaCm) &&
		m.Keluhan == strings.TrimSpace(in.Keluhan) && m.SedangSakit == in.SedangSakit &&
		m.AsiEksklusif == in.AsiEksklusif && m.Catatan == strings.TrimSpace(in.Catatan)
}
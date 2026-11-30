package models

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

// KPSP (Kuesioner Pra Skrining Perkembangan): skrining perkembangan anak yang
// diisi bidan saat sesi posyandu. Data KPSP dipecah menjadi tiga tabel:
//
//	pertanyaan_kpsp  master 10 pertanyaan per kelompok umur  (pertanyaan_kpsp.go)
//	hasil_kpsp       satu lembar KPSP per kunjungan         (hasil_kpsp.go)
//	jawaban_kpsp     jawaban Ya/Tidak per nomor pertanyaan  (jawaban_kpsp.go)

// Aspek perkembangan yang dinilai KPSP.
const (
	AspekGerakKasar  = "gerak_kasar"
	AspekGerakHalus  = "gerak_halus"
	AspekBicara      = "bicara"
	AspekSosialisasi = "sosialisasi"
)

// UsiaKpsp adalah kelompok umur skrining KPSP dalam bulan:
// tiap 3 bulan sampai umur 24 bulan, lalu tiap 6 bulan sampai 72 bulan.
var UsiaKpsp = []int16{3, 6, 9, 12, 15, 18, 21, 24, 30, 36, 42, 48, 54, 60, 66, 72}

// KelompokUsiaKpsp memilih lembar KPSP yang dipakai untuk anak berumur
// usiaBulan. Sesuai pedoman, bila umur anak belum mencapai kelompok berikutnya,
// yang dipakai adalah kelompok umur terdekat yang lebih muda.
//
// Mengembalikan (0, false) bila anak belum berumur 3 bulan atau sudah lewat
// 72 bulan, yaitu di luar jangkauan KPSP.
func KelompokUsiaKpsp(usiaBulan int) (int16, bool) {
	if usiaBulan < 3 || usiaBulan > 72 {
		return 0, false
	}
	pilih := UsiaKpsp[0]
	for _, u := range UsiaKpsp {
		if int(u) <= usiaBulan {
			pilih = u
			continue
		}
		break
	}
	return pilih, true
}

// PertanyaanKpsp adalah master pertanyaan KPSP per kelompok umur.
// Diisi sekali lewat seed, tidak diubah dari aplikasi.
//
// Tabel : pertanyaan_kpsp
type PertanyaanKpsp struct {
	// ID: kunci utama (UUID).
	ID uuid.UUID `gorm:"type:char(36);primaryKey;column:id" json:"id"`

	// UsiaBulan: kelompok umur lembar KPSP (lihat UsiaKpsp).
	UsiaBulan int16 `gorm:"column:usia_bulan;not null;uniqueIndex:ux_pertanyaan_kpsp" json:"usia_bulan"`

	// Nomor: nomor urut pertanyaan 1-10 dalam satu lembar.
	Nomor int16 `gorm:"column:nomor;not null;uniqueIndex:ux_pertanyaan_kpsp" json:"nomor"`

	// Aspek: aspek perkembangan yang dinilai (lihat konstanta Aspek*).
	Aspek string `gorm:"column:aspek;size:20;not null" json:"aspek"`

	// Pertanyaan: bunyi pertanyaan yang dibacakan kepada orang tua.
	Pertanyaan string `gorm:"column:pertanyaan;type:text;not null" json:"pertanyaan"`

	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
}

func (PertanyaanKpsp) TableName() string { return "pertanyaan_kpsp" }

func (m *PertanyaanKpsp) BeforeCreate(*gorm.DB) error {
	if m.ID == uuid.Nil {
		m.ID = uuid.New()
	}
	return nil
}
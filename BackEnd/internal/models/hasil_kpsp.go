package models

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

// Penilaian KPSP mengikuti pedoman SDIDTK Kemenkes:
//
//	jumlah jawaban "Ya" 9-10  -> Sesuai (S)
//	jumlah jawaban "Ya" 7-8   -> Meragukan (M)
//	jumlah jawaban "Ya" <= 6  -> Kemungkinan ada Penyimpangan (P)

// Hasil penilaian KPSP.
const (
	KpspSesuai       = "sesuai"
	KpspMeragukan    = "meragukan"
	KpspPenyimpangan = "penyimpangan"
)

// HitungHasilKpsp menerjemahkan jumlah jawaban "Ya" menjadi hasil S/M/P.
func HitungHasilKpsp(jumlahYa int) string {
	switch {
	case jumlahYa >= 9:
		return KpspSesuai
	case jumlahYa >= 7:
		return KpspMeragukan
	default:
		return KpspPenyimpangan
	}
}

// HasilKpsp adalah satu lembar KPSP yang diisi bidan pada satu kunjungan.
//
// Tabel : hasil_kpsp
type HasilKpsp struct {
	// ID: kunci utama (UUID).
	ID uuid.UUID `gorm:"type:char(36);primaryKey;column:id" json:"id"`

	// AnakID: anak yang diskrining (FK ke anak).
	AnakID uuid.UUID `gorm:"column:anak_id;type:char(36);not null;index" json:"anak_id"`

	// PendaftaranID: kunjungan posyandu saat KPSP diisi (FK ke pendaftaran).
	PendaftaranID *uuid.UUID `gorm:"column:pendaftaran_id;type:char(36);index" json:"pendaftaran_id"`

	// UsiaBulan: kelompok umur lembar KPSP yang dipakai.
	UsiaBulan int16 `gorm:"column:usia_bulan;not null" json:"usia_bulan"`

	// JumlahYa: banyaknya jawaban "Ya", 0-10.
	JumlahYa int16 `gorm:"column:jumlah_ya;not null" json:"jumlah_ya"`

	// Hasil: sesuai | meragukan | penyimpangan, dihitung dari JumlahYa.
	Hasil string `gorm:"column:hasil;size:20;not null;index" json:"hasil"`

	// Tanggal: tanggal skrining dilakukan.
	Tanggal time.Time `gorm:"column:tanggal;type:date;not null;index" json:"tanggal"`

	// Catatan: catatan bidan atas hasil skrining (opsional).
	Catatan string `gorm:"column:catatan;type:text" json:"catatan"`

	// DicatatOleh: user bidan yang mengisi (FK ke users).
	DicatatOleh uint `gorm:"column:dicatat_oleh;not null;index" json:"dicatat_oleh"`

	// Relasi
	Anak            *Anak         `gorm:"foreignKey:AnakID;constraint:OnUpdate:CASCADE,OnDelete:RESTRICT" json:"-"`
	Pendaftaran     *Pendaftaran  `gorm:"foreignKey:PendaftaranID;constraint:OnUpdate:CASCADE,OnDelete:SET NULL" json:"-"`
	DicatatOlehUser *User         `gorm:"foreignKey:DicatatOleh;constraint:OnUpdate:CASCADE,OnDelete:RESTRICT" json:"-"`
	Jawaban         []JawabanKpsp `gorm:"foreignKey:HasilKpspID;constraint:OnUpdate:CASCADE,OnDelete:CASCADE" json:"jawaban,omitempty"`

	// Sinkronisasi offline-first
	Version       int        `gorm:"default:1;column:version" json:"version"`
	PerangkatAsal *uuid.UUID `gorm:"type:char(36);column:perangkat_asal" json:"perangkat_asal,omitempty"`

	CreatedAt time.Time      `json:"created_at"`
	UpdatedAt time.Time      `gorm:"index" json:"updated_at"`
	DeletedAt gorm.DeletedAt `gorm:"index" json:"-"`
}

func (HasilKpsp) TableName() string { return "hasil_kpsp" }

func (m *HasilKpsp) BeforeCreate(*gorm.DB) error {
	if m.ID == uuid.Nil {
		m.ID = uuid.New()
	}
	return nil
}
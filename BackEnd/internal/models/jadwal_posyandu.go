package models

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

// JadwalPosyandu: jadwal pelaksanaan posyandu.
// Pendaftaran dibuka sejak jadwal dibuat sampai posyandu selesai; check-in dibuka
// 60 menit sebelum jam mulai (konstanta bukaCheckinMenit di service).
// Posyandu: kode posyandu pemilik jadwal (sitoluama | aek_bolon | silaen).
type JadwalPosyandu struct {
	ID             uuid.UUID      `gorm:"type:char(36);primaryKey;column:id" json:"id"`
	Posyandu       string         `gorm:"column:posyandu;size:20;not null;default:'';index" json:"posyandu"`
	Tanggal        time.Time      `gorm:"column:tanggal;type:date;not null" json:"tanggal"`
	// Jam disimpan sebagai teks "HH:MM" (VARCHAR(5)) agar terbaca sama persis di MySQL;
	// urutan teks "HH:MM" sama dengan urutan waktu sehingga ORDER BY tetap benar.
	JamMulai       string         `gorm:"column:jam_mulai;size:5;not null" json:"jam_mulai"`
	JamSelesai     *string        `gorm:"column:jam_selesai;size:5" json:"jam_selesai"`
	Lokasi         string         `gorm:"column:lokasi;size:150" json:"lokasi"`
	Status         string         `gorm:"column:status;size:20;default:terjadwal" json:"status"`
	AlasanBatal    string         `gorm:"column:alasan_batal;type:text" json:"alasan_batal"`
	DibuatOleh     uint           `gorm:"column:dibuat_oleh;not null;index" json:"dibuat_oleh"`
	DibuatOlehUser *User          `gorm:"foreignKey:DibuatOleh;constraint:OnUpdate:CASCADE,OnDelete:RESTRICT" json:"-"`
	Version        int            `gorm:"default:1;column:version" json:"version"`
	PerangkatAsal  *uuid.UUID     `gorm:"type:char(36);column:perangkat_asal" json:"perangkat_asal,omitempty"`
	CreatedAt      time.Time      `json:"created_at"`
	UpdatedAt      time.Time      `gorm:"index" json:"updated_at"`
	DeletedAt      gorm.DeletedAt `gorm:"index" json:"-"`
}

func (JadwalPosyandu) TableName() string { return "jadwal_posyandu" }

func (m *JadwalPosyandu) BeforeCreate(*gorm.DB) error {
	if m.ID == uuid.Nil {
		m.ID = uuid.New()
	}
	return nil
}
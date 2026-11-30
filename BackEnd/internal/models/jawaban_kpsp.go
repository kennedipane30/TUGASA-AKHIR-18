package models

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

// JawabanKpsp adalah jawaban Ya/Tidak untuk satu nomor pertanyaan.
//
// Tabel : jawaban_kpsp
type JawabanKpsp struct {
	// ID: kunci utama (UUID).
	ID uuid.UUID `gorm:"type:char(36);primaryKey;column:id" json:"id"`

	// HasilKpspID: lembar KPSP pemilik jawaban ini (FK ke hasil_kpsp).
	HasilKpspID uuid.UUID `gorm:"column:hasil_kpsp_id;type:char(36);not null;uniqueIndex:ux_jawaban_kpsp" json:"hasil_kpsp_id"`

	// Nomor: nomor pertanyaan 1-10.
	Nomor int16 `gorm:"column:nomor;not null;uniqueIndex:ux_jawaban_kpsp" json:"nomor"`

	// Ya: true bila bidan menjawab "Ya".
	Ya bool `gorm:"column:ya;not null" json:"ya"`

	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
}

func (JawabanKpsp) TableName() string { return "jawaban_kpsp" }

func (m *JawabanKpsp) BeforeCreate(*gorm.DB) error {
	if m.ID == uuid.Nil {
		m.ID = uuid.New()
	}
	return nil
}
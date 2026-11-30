package models

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

// Keluarga: satu keluarga anak (alamat dan RT/RW).
// Posyandu: kode posyandu keluarga (sitoluama | aek_bolon | silaen), dipilih saat registrasi.
type Keluarga struct {
	ID            uuid.UUID      `gorm:"type:char(36);primaryKey;column:id" json:"id"`
	Posyandu      string         `gorm:"column:posyandu;size:20;not null;default:'';index" json:"posyandu"`
	Alamat        string         `gorm:"column:alamat;type:text" json:"alamat"`
	RT            string         `gorm:"column:rt;size:5" json:"rt"`
	RW            string         `gorm:"column:rw;size:5" json:"rw"`
	NoKontak      string         `gorm:"column:no_kontak;size:20" json:"no_kontak"`
	TanpaAyah     bool           `gorm:"column:tanpa_ayah;default:false" json:"tanpa_ayah"`
	Status        string         `gorm:"column:status;size:10;default:aktif" json:"status"`
	StatusData    string         `gorm:"column:status_data;size:20;not null;default:'tersinkron';index" json:"status_data"`
	Version       int            `gorm:"column:version;default:1" json:"version"`
	PerangkatAsal *uuid.UUID     `gorm:"column:perangkat_asal;type:char(36)" json:"perangkat_asal,omitempty"`
	CreatedAt     time.Time      `json:"created_at"`
	UpdatedAt     time.Time      `gorm:"index" json:"updated_at"`
	DeletedAt     gorm.DeletedAt `gorm:"index" json:"-"`
}

func (Keluarga) TableName() string { return "keluarga" }

func (k *Keluarga) BeforeCreate(*gorm.DB) error {
	if k.ID == uuid.Nil {
		k.ID = uuid.New()
	}
	return nil
}

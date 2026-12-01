package repository

// Kueri delta sync: perubahan data satu posyandu sejak waktu sinkron terakhir HP,
// termasuk data yang dihapus (soft delete), serta catatan perangkat yang sinkron.

import (
	"context"
	"errors"
	"time"

	"posyandu-api/internal/models"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type SyncRepository struct{ db *gorm.DB }

func NewSyncRepository(db *gorm.DB) *SyncRepository { return &SyncRepository{db} }

// Ping: cek koneksi database untuk GET /health.
func (r *SyncRepository) Ping(ctx context.Context) error {
	sqlDB, err := r.db.DB()
	if err != nil {
		return err
	}
	return sqlDB.PingContext(ctx)
}

// Rentang data yang diambil.
//   - Since != nil : hanya baris yang berubah/terhapus sejak Since (delta).
//   - Since == nil : sinkron pertama; jadwal mulai tanggal Awal beserta pendaftaran &
//     pengukurannya, dan seluruh anak posyandu (tanpa data terhapus).
type RentangSync struct {
	Since *time.Time
	Awal  time.Time
}

// berubah: filter delta (updated_at / deleted_at sejak Since), atau tanpa data terhapus.
func (rg RentangSync) berubah(q *gorm.DB) *gorm.DB {
	if rg.Since == nil {
		return q.Where("deleted_at IS NULL")
	}
	return q.Where("(updated_at >= ? OR deleted_at >= ?)", *rg.Since, *rg.Since)
}

// subJadwal: id jadwal posyandu ini (termasuk terhapus, agar penghapusan anaknya ikut terkirim).
func (r *SyncRepository) subJadwal(pos string, rg RentangSync) *gorm.DB {
	q := r.db.Unscoped().Model(&models.JadwalPosyandu{}).Select("id").Where("posyandu = ?", pos)
	if rg.Since == nil {
		q = q.Where("deleted_at IS NULL AND tanggal >= ?", rg.Awal)
	}
	return q
}

func (r *SyncRepository) Jadwal(pos string, rg RentangSync) ([]models.JadwalPosyandu, error) {
	list := []models.JadwalPosyandu{}
	q := r.db.Unscoped().Where("posyandu = ?", pos)
	if rg.Since == nil {
		q = q.Where("tanggal >= ?", rg.Awal)
	}
	err := rg.berubah(q).Order("tanggal, jam_mulai").Find(&list).Error
	return list, err
}

func (r *SyncRepository) Pendaftaran(pos string, rg RentangSync) ([]models.Pendaftaran, error) {
	list := []models.Pendaftaran{}
	q := r.db.Unscoped().Where("jadwal_id IN (?)", r.subJadwal(pos, rg))
	err := rg.berubah(q).Order("waktu_daftar").Find(&list).Error
	return list, err
}

func (r *SyncRepository) Pengukuran(pos string, rg RentangSync) ([]models.Pengukuran, error) {
	list := []models.Pengukuran{}
	sub := r.db.Unscoped().Model(&models.Pendaftaran{}).Select("id").
		Where("jadwal_id IN (?)", r.subJadwal(pos, rg))
	q := r.db.Unscoped().Where("pendaftaran_id IN (?)", sub)
	err := rg.berubah(q).Order("tanggal_ukur, created_at").Find(&list).Error
	return list, err
}

func (r *SyncRepository) Pemeriksaan(pos string, rg RentangSync) ([]models.PemeriksaanBidan, error) {
	list := []models.PemeriksaanBidan{}
	sub := r.db.Unscoped().Model(&models.Pendaftaran{}).Select("id").
		Where("jadwal_id IN (?)", r.subJadwal(pos, rg))
	q := r.db.Unscoped().Where("pendaftaran_id IN (?)", sub)
	err := rg.berubah(q).Order("created_at").Find(&list).Error
	return list, err
}

// Rujukan: surat rujukan posyandu ini. Sinkron pertama: semua rujukan yang masih
// aktif (dirujuk) ditambah rujukan sejak tanggal Awal.
func (r *SyncRepository) Rujukan(pos string, rg RentangSync) ([]models.Rujukan, error) {
	list := []models.Rujukan{}
	q := r.db.Unscoped().Where("posyandu = ?", pos)
	if rg.Since == nil {
		q = q.Where("(status = ? OR tanggal >= ?)", models.StatusRujukanDirujuk, rg.Awal)
	}
	err := rg.berubah(q).Order("tanggal, created_at").Find(&list).Error
	return list, err
}

// AnakRujukan: id anak aktif posyandu ini yang data form rujukannya perlu dikirim.
// Sinkron pertama: semua anak aktif. Delta: anak yang datanya, keluarganya, orang
// tuanya, pengukurannya, atau pemeriksaan bidannya berubah sejak Since.
func (r *SyncRepository) AnakRujukan(pos string, rg RentangSync) ([]uuid.UUID, error) {
	kel := r.db.Model(&models.Keluarga{}).Select("id").Where("posyandu = ?", pos)
	q := r.db.Model(&models.Anak{}).Where("status = ? AND keluarga_id IN (?)", models.StatusAnakAktif, kel)
	if rg.Since != nil {
		s := *rg.Since
		q = q.Where("(updated_at >= ? OR keluarga_id IN (?) OR keluarga_id IN (?) OR id IN (?) OR id IN (?))",
			s,
			r.db.Unscoped().Model(&models.Keluarga{}).Select("id").
				Where("updated_at >= ? OR deleted_at >= ?", s, s),
			r.db.Unscoped().Model(&models.OrangTua{}).Select("keluarga_id").
				Where("updated_at >= ? OR deleted_at >= ?", s, s),
			r.db.Unscoped().Model(&models.Pengukuran{}).Select("anak_id").
				Where("updated_at >= ? OR deleted_at >= ?", s, s),
			r.db.Unscoped().Table("pemeriksaan_bidan pb").Select("p.anak_id").
				Joins("JOIN pendaftaran p ON p.id = pb.pendaftaran_id").
				Where("pb.updated_at >= ? OR pb.deleted_at >= ?", s, s),
		)
	}
	ids := []uuid.UUID{}
	err := q.Order("nama").Pluck("id", &ids).Error
	return ids, err
}

// Anak: anak dari keluarga posyandu ini (termasuk yang diarsipkan).
func (r *SyncRepository) Anak(pos string, rg RentangSync) ([]models.Anak, error) {
	list := []models.Anak{}
	sub := r.db.Unscoped().Model(&models.Keluarga{}).Select("id").Where("posyandu = ?", pos)
	q := r.db.Unscoped().Where("keluarga_id IN (?)", sub)
	err := rg.berubah(q).Order("created_at").Find(&list).Error
	return list, err
}

// CatatPerangkat: simpan/perbarui HP yang melakukan sinkron beserta waktu sinkron terakhir.
func (r *SyncRepository) CatatPerangkat(id uuid.UUID, userID uint, platform, nama, versi string, waktu time.Time) error {
	var p models.Perangkat
	err := r.db.Where("id = ?", id).First(&p).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		p = models.Perangkat{
			ID:              id,
			UserID:          userID,
			Platform:        platform,
			NamaPerangkat:   nama,
			VersiAplikasi:   versi,
			TerakhirSinkron: &waktu,
		}
		return r.db.Create(&p).Error
	}
	if err != nil {
		return err
	}
	ubah := map[string]any{"user_id": userID, "terakhir_sinkron": waktu}
	if platform != "" {
		ubah["platform"] = platform
	}
	if nama != "" {
		ubah["nama_perangkat"] = nama
	}
	if versi != "" {
		ubah["versi_aplikasi"] = versi
	}
	return r.db.Model(&models.Perangkat{}).Where("id = ?", id).Updates(ubah).Error
}

// PerangkatSinkron: HP petugas & orang tua posyandu ini yang pernah sinkron, terbaru dulu.
type PerangkatSinkron struct {
	ID              uuid.UUID  `json:"id"`
	NamaPerangkat   string     `json:"nama_perangkat"`
	Platform        string     `json:"platform"`
	VersiAplikasi   string     `json:"versi_aplikasi"`
	TerakhirSinkron *time.Time `json:"terakhir_sinkron"`
	UserID          uint       `json:"user_id"`
	NamaPengguna    string     `json:"nama_pengguna"`
	Role            string     `json:"role"`
}

func (r *SyncRepository) PerangkatPosyandu(pos string) ([]PerangkatSinkron, error) {
	list := []PerangkatSinkron{}
	err := r.db.Table("perangkat AS p").
		Select("p.id, p.nama_perangkat, p.platform, p.versi_aplikasi, p.terakhir_sinkron, "+
			"u.id AS user_id, u.nama AS nama_pengguna, u.role").
		Joins("JOIN users u ON u.id = p.user_id").
		Where("u.posyandu = ? AND p.terakhir_sinkron IS NOT NULL", pos).
		Order("p.terakhir_sinkron DESC").
		Scan(&list).Error
	return list, err
}
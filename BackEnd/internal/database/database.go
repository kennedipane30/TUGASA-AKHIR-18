package database

import (
	"fmt"
	"log"
	"net/url"
	"os"
	"strings"

	"posyandu-api/internal/models"

	"gorm.io/driver/mysql"
	"gorm.io/gorm"
)

// Connect: koneksi ke MySQL / MariaDB (XAMPP) lalu membuat seluruh tabel otomatis.
// Variabel .env: DB_HOST, DB_PORT (default 3306), DB_USER, DB_PASSWORD, DB_NAME.
func Connect() (*gorm.DB, error) {
	port := os.Getenv("DB_PORT")
	if port == "" {
		port = "3306"
	}
	// parseTime: kolom DATE/DATETIME dibaca sebagai time.Time; loc: zona waktu WIB.
	dsn := fmt.Sprintf(
		"%s:%s@tcp(%s:%s)/%s?charset=utf8mb4&parseTime=true&loc=%s",
		os.Getenv("DB_USER"), os.Getenv("DB_PASSWORD"),
		os.Getenv("DB_HOST"), port, os.Getenv("DB_NAME"),
		url.QueryEscape("Asia/Jakarta"),
	)
	db, err := gorm.Open(mysql.New(mysql.Config{
		DSN:               dsn,
		DefaultStringSize: 255, // kolom teks tanpa ukuran menjadi VARCHAR(255)
	}), &gorm.Config{})
	if err != nil {
		return nil, err
	}

	if err := db.AutoMigrate(models.AllModels()...); err != nil {
		return nil, err
	}

	buatIndeksUnikAktif(db)
	samakanKodePosyandu(db)
	isiPosyanduData(db)
	return db, nil
}

// indeksUnik: unique index yang hanya berlaku untuk baris tertentu
// (mis. baris yang belum dihapus / soft delete).
type indeksUnik struct {
	tabel string
	nama  string
	kolom []string
	ekspr string // nilai kolom bantu: NULL berarti baris tidak ikut dicek unik
	bantu string // nama kolom bantu (generated column)
	tipe  string
}

// MySQL tidak mendukung partial unique index (WHERE ...). Sebagai gantinya dibuat
// kolom bantu (generated column) yang bernilai NULL untuk baris yang tidak perlu
// dicek, lalu unique index memakai kolom tersebut (MySQL mengizinkan banyak NULL).
var daftarIndeksUnik = []indeksUnik{
	{"orang_tua", "ux_orang_tua_nik", []string{"nik"}, "IF(deleted_at IS NULL, 1, NULL)", "aktif_unik", "TINYINT"},
	{"anak", "ux_anak_nik", []string{"nik"}, "IF(deleted_at IS NULL, 1, NULL)", "aktif_unik", "TINYINT"},
	{"pendaftaran", "ux_pendaftaran_komposit", []string{"jadwal_id", "anak_id"}, "IF(deleted_at IS NULL, 1, NULL)", "aktif_unik", "TINYINT"},
	{"pengukuran", "ux_pengukuran_pendaftaran_id", []string{"pendaftaran_id"}, "IF(deleted_at IS NULL, 1, NULL)", "aktif_unik", "TINYINT"},
	{"pemeriksaan_bidan", "ux_pemeriksaan_bidan_pendaftaran_id", []string{"pendaftaran_id"}, "IF(deleted_at IS NULL, 1, NULL)", "aktif_unik", "TINYINT"},
	{"status_gizi", "ux_status_gizi_pengukuran", []string{"pengukuran_id"}, "IF(deleted_at IS NULL, 1, NULL)", "aktif_unik", "TINYINT"},
	{"penilaian_timbang", "ux_penilaian_timbang_pengukuran", []string{"pengukuran_id"}, "IF(deleted_at IS NULL, 1, NULL)", "aktif_unik", "TINYINT"},
	{"notifikasi", "ux_notifikasi_user_kunci", []string{"user_id"}, "IF(kunci <> '', kunci, NULL)", "kunci_unik", "VARCHAR(150)"},
}

// buatIndeksUnikAktif: aman dijalankan berulang kali (yang sudah ada dilewati).
func buatIndeksUnikAktif(db *gorm.DB) {
	m := db.Migrator()
	for _, x := range daftarIndeksUnik {
		if !m.HasColumn(x.tabel, x.bantu) {
			sql := fmt.Sprintf("ALTER TABLE `%s` ADD COLUMN `%s` %s GENERATED ALWAYS AS (%s) VIRTUAL",
				x.tabel, x.bantu, x.tipe, x.ekspr)
			if err := db.Exec(sql).Error; err != nil {
				log.Printf("peringatan: kolom bantu %s.%s gagal dibuat: %v", x.tabel, x.bantu, err)
				continue
			}
		}
		if !m.HasIndex(x.tabel, x.nama) {
			kolom := "`" + strings.Join(append(append([]string{}, x.kolom...), x.bantu), "`, `") + "`"
			sql := fmt.Sprintf("CREATE UNIQUE INDEX `%s` ON `%s` (%s)", x.nama, x.tabel, kolom)
			if err := db.Exec(sql).Error; err != nil {
				log.Printf("peringatan: unique index %s gagal dibuat: %v", x.nama, err)
			}
		}
	}
}

// samakanKodePosyandu: ubah kode lama menjadi kode baku (silimbat, sitoluama, aekbolon).
func samakanKodePosyandu(db *gorm.DB) {
	ganti := map[string]string{
		"aek_bolon": models.PosyanduAekBolon,
		"silaen":    models.PosyanduSilimbat,
	}
	for _, tabel := range []string{"keluarga", "jadwal_posyandu", "users"} {
		for lama, baru := range ganti {
			if err := db.Exec("UPDATE "+tabel+" SET posyandu = ? WHERE posyandu = ?", baru, lama).Error; err != nil {
				log.Printf("peringatan: samakan kode posyandu tabel %s gagal: %v", tabel, err)
			}
		}
	}
}

// isiPosyanduData: data lama yang belum punya posyandu dianggap milik posyandu bawaan.
// Ubah lewat DEFAULT_POSYANDU di .env (silimbat | sitoluama | aekbolon).
func isiPosyanduData(db *gorm.DB) {
	def, ok := models.NormalisasiPosyandu(os.Getenv("DEFAULT_POSYANDU"))
	if !ok {
		def = models.PosyanduSitoluama
	}
	for _, tabel := range []string{"keluarga", "jadwal_posyandu"} {
		if err := db.Exec("UPDATE "+tabel+" SET posyandu = ? WHERE posyandu IS NULL OR posyandu = ''", def).Error; err != nil {
			log.Printf("peringatan: isi posyandu tabel %s gagal: %v", tabel, err)
		}
	}
	if err := db.Exec(
		"UPDATE users SET posyandu = ? WHERE role <> 'admin' AND (posyandu IS NULL OR posyandu = '')", def,
	).Error; err != nil {
		log.Printf("peringatan: isi posyandu akun gagal: %v", err)
	}
}
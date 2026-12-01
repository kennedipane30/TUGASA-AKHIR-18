package router

import (
	"context"

	"posyandu-api/internal/handler"
	"posyandu-api/internal/middleware"
	"posyandu-api/internal/repository"
	"posyandu-api/internal/service"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

func Setup(db *gorm.DB) *gin.Engine {
	r := gin.Default()

	// repository
	userRepo := repository.NewUserRepository(db)
	keluargaRepo := repository.NewKeluargaRepository(db)
	jadwalRepo := repository.NewJadwalRepository(db)
	pelayananRepo := repository.NewPelayananRepository(db)
	notifRepo := repository.NewNotifikasiRepository(db)
	giziRepo := repository.NewStatusGiziRepository(db)
	imunisasiRepo := repository.NewImunisasiRepository(db)
	rekapRepo := repository.NewRekapRepository(db)
	kbmRepo := repository.NewKbmRepository(db)
	anakRepo := repository.NewAnakRepository(db)
	skdnRepo := repository.NewSkdnRepository(db)
	logAktivitasRepo := repository.NewLogAktivitasRepository(db)
	laporanBulananRepo := repository.NewLaporanBulananRepository(db)
	anakArsipRepo := repository.NewAnakArsipRepository(db)
	kpspRepo := repository.NewKpspRepository(db)

	// service
	jadwalSvc := service.NewJadwalService(jadwalRepo, keluargaRepo)
	notifSvc := service.NewNotifikasiService(notifRepo, service.NewPushService())
	giziSvc := service.NewStatusGiziService(giziRepo)
	pelayananSvc := service.NewPelayananService(jadwalRepo, pelayananRepo, keluargaRepo)
	pelayananSvc.SetStatusGizi(giziSvc)
	imunisasiSvc := service.NewImunisasiService(imunisasiRepo)
	pelayananSvc.SetImunisasi(imunisasiSvc)
	kbmSvc := service.NewKbmService(kbmRepo)
	kbmSvc.SetNotifikasi(notifSvc)
	pelayananSvc.SetKbm(kbmSvc)
	// rencana & pengingat imunisasi, Vitamin A, dan obat cacing (ikut jadwal posyandu)
	notifSvc.SetImunisasi(imunisasiRepo)
	jadwalSvc.SetNotifikasi(notifSvc)
	pelayananSvc.SetNotifikasi(notifSvc) // "Rencana Hari Ini" di catatan bidan
	imunisasiSvc.SetNotifikasi(notifSvc) // laporan reaksi imunisasi (KIPI) ke bidan

	// master jenis imunisasi & jadwal imunisasi rutin Kemenkes (dibuat/diperbarui otomatis)
	imunisasiSvc.SiapkanMaster()

	// pengingat otomatis (24 jam sebelum mulai, check-in dibuka, kesehatan anak 07.00 WIB)
	go notifSvc.JalankanPengingat(context.Background())
	// hitung status gizi, lalu penilaian N/T (KBM), 2T, BGM untuk pengukuran lama
	go func() {
		giziSvc.HitungDataLama()
		kbmSvc.HitungDataLama()
	}()
	// arsip otomatis anak yang sudah berusia 60 bulan (lulus posyandu), dicek setiap hari
	anakArsipSvc := service.NewAnakArsipService(anakArsipRepo)
	go anakArsipSvc.JalankanLulusAnak(context.Background())

	// handler
	authH := handler.NewAuthHandler(service.NewAuthService(userRepo))
	pinH := handler.NewPinHandler(service.NewPinService(userRepo))
	keluargaH := handler.NewKeluargaHandler(service.NewKeluargaService(keluargaRepo))
	jadwalH := handler.NewJadwalHandler(jadwalSvc, notifSvc)
	pelayananH := handler.NewPelayananHandler(pelayananSvc)
	notifH := handler.NewNotifikasiHandler(notifSvc)
	imunisasiH := handler.NewImunisasiHandler(imunisasiSvc)
	kpspH := handler.NewKpspHandler(service.NewKpspService(kpspRepo))
	rekapH := handler.NewRekapHandler(service.NewRekapService(rekapRepo))
	anakH := handler.NewAnakHandler(service.NewAnakService(anakRepo, imunisasiRepo))
	skdnH := handler.NewSkdnHandler(service.NewSkdnService(rekapRepo, skdnRepo))
	// laporan bulanan posyandu (sekretaris & bidan)
	// rujukan anak (bidan membuat, orang tua melihat)
	rujukanSvc := service.NewRujukanService(repository.NewRujukanRepository(db))
	rujukanSvc.SetNotifikasi(notifSvc)
	rujukanH := handler.NewRujukanHandler(rujukanSvc)
	laporanBulananH := handler.NewLaporanBulananHandler(service.NewLaporanBulananService(
		rekapRepo, laporanBulananRepo, service.NewRekapService(rekapRepo), service.NewSkdnService(rekapRepo, skdnRepo)))
	kaderKeluargaH := handler.NewKaderKeluargaHandler(service.NewKaderKeluargaService(userRepo, keluargaRepo))
	anakArsipH := handler.NewAnakArsipHandler(anakArsipSvc)
	logAktivitasH := handler.NewLogAktivitasHandler(logAktivitasRepo)
	// OTP WhatsApp: registrasi orang tua & lupa PIN
	otpH := handler.NewOtpHandler(service.NewOtpService(
		repository.NewOtpRepository(db), userRepo, service.NewAuthService(userRepo), service.NewWaService()))

	// delta sync (offline-first): health, push antrean HP, pull perubahan
	syncSvc := service.NewSyncService(repository.NewSyncRepository(db), pelayananSvc)
	syncSvc.SetRujukan(rujukanSvc)
	syncSvc.SetImunisasi(imunisasiSvc)
	syncH := handler.NewSyncHandler(syncSvc)

	api := r.Group("/api/v1")
	// log aktivitas: mencatat aksi semua role (POST/PUT/PATCH/DELETE yang berhasil)
	api.Use(middleware.CatatLogAktivitas(logAktivitasRepo))
	api.GET("/health", syncH.Health)         // publik, cek server sebelum sinkron (batas 3 detik)
	api.GET("/posyandu", authH.ListPosyandu) // publik, untuk registrasi
	api.POST("/auth/register", authH.Register)
	api.POST("/auth/login", pinH.Login) // identitas + PIN 6 digit (semua role)
	// OTP WhatsApp (publik)
	api.POST("/auth/otp/kirim", otpH.Kirim)           // {no_hp, tujuan: registrasi | reset_pin}
	api.POST("/auth/otp/verifikasi", otpH.Verifikasi) // {no_hp, tujuan, kode} -> token_otp
	api.POST("/auth/register-otp", otpH.Register)     // registrasi + token_otp
	api.POST("/auth/lupa-pin", otpH.LupaPIN)          // {no_hp, pin_baru, token_otp}

	// semua role (sudah login); posyandu akun dimuat di middleware
	protected := api.Group("/", middleware.AuthRequired(), middleware.Posyandu(userRepo))
	protected.GET("/auth/me", authH.Me)
	protected.POST("/auth/ubah-pin", pinH.UbahPIN)
	protected.GET("/jadwal", jadwalH.List)
	protected.GET("/jadwal/terdekat", jadwalH.Terdekat)
	protected.GET("/imunisasi", pelayananH.ListJenisImunisasi)
	protected.GET("/imunisasi/jadwal", imunisasiH.JadwalMaster)
	protected.GET("/imunisasi/anak/:anak_id", imunisasiH.KartuAnak)
	protected.POST("/imunisasi/bukti", imunisasiH.UnggahBukti) // orang tua & bidan (dicek di handler)
	protected.GET("/imunisasi/bukti/:nama", imunisasiH.AmbilBukti)

	// notifikasi (semua role)
	protected.GET("/notifikasi", notifH.List)
	protected.GET("/notifikasi/jumlah-belum-dibaca", notifH.JumlahBelumDibaca)
	protected.POST("/notifikasi/baca-semua", notifH.BacaSemua)
	protected.PATCH("/notifikasi/:id/baca", notifH.Baca)
	protected.DELETE("/notifikasi/:id", notifH.Hapus)
	protected.POST("/notifikasi/hapus", notifH.HapusBanyak)      // hapus notifikasi terpilih
	protected.POST("/notifikasi/hapus-semua", notifH.HapusSemua) // ?sudah_dibaca=true: hanya yang sudah dibaca
	protected.POST("/perangkat/token", notifH.SimpanToken)
	protected.DELETE("/perangkat/token", notifH.HapusToken)
	// delta sync: perubahan data posyandu sejak sinkron terakhir (?since=, jam server)
	protected.GET("/sync/pull", middleware.RoleRequired("kader", "bidan"), syncH.Pull)
	// delta sync: kirim antrean HP (kader: pengukuran; bidan: riwayat_imunisasi_awal, pemeriksaan_bidan, rujukan; maks. 20 per paket)
	protected.POST("/sync/push", middleware.RoleRequired("kader", "bidan"), syncH.Push)

	// sekretaris (satu akun per desa, hanya mengelola desanya sendiri)
	sekretaris := protected.Group("/sekretaris", middleware.RoleRequired("sekretaris"))
	sekretaris.POST("/users", authH.CreateStaff)
	sekretaris.GET("/users", authH.ListStaff)
	sekretaris.PUT("/users/:id", authH.UpdateStaff)
	sekretaris.PATCH("/users/:id/aktif", authH.SetStaffActive)
	sekretaris.DELETE("/users/:id", authH.DeleteStaff)
	sekretaris.POST("/users/:id/reset-pin", pinH.ResetPIN)
	sekretaris.POST("/jadwal", jadwalH.Buat)
	sekretaris.GET("/jadwal/riwayat", jadwalH.Riwayat) // harus sebelum /jadwal/:id
	sekretaris.PUT("/jadwal/:id", jadwalH.Ubah)
	sekretaris.DELETE("/jadwal/:id", jadwalH.Hapus)
	sekretaris.POST("/jadwal/:id/batalkan", jadwalH.Batalkan)
	sekretaris.GET("/qr", jadwalH.QRPosyandu) // QR tetap, satu per posyandu
	sekretaris.GET("/jadwal/:id/qr", jadwalH.QRJadwal)
	// riwayat pemeriksaan: tanggal posyandu -> anak -> hasil pendataan
	sekretaris.GET("/riwayat/jadwal", pelayananH.SekretarisRiwayatJadwal)
	sekretaris.GET("/riwayat/jadwal/:id/anak", pelayananH.SekretarisRiwayatAnak)
	sekretaris.GET("/riwayat/pendaftaran/:id", pelayananH.SekretarisRiwayatDetail)
	sekretaris.GET("/imunisasi/statistik", imunisasiH.Statistik)
	// rekap posyandu: status gizi, Vitamin A & obat cacing, anak tidak hadir
	sekretaris.GET("/rekap/gizi", rekapH.Gizi)
	sekretaris.GET("/rekap/suplemen", rekapH.Suplemen)
	sekretaris.GET("/rekap/tidak-hadir", rekapH.TidakHadir)
	// semua anak posyandu
	sekretaris.GET("/semua-anak", anakH.Daftar)
	sekretaris.GET("/semua-anak/:anak_id", anakH.Detail)
	// ringkasan penimbangan (SKDN)
	sekretaris.GET("/skdn", skdnH.Hitung)
	sekretaris.GET("/laporan-bulanan", laporanBulananH.Laporan)
	// log aktivitas semua role di posyandu sekretaris
	sekretaris.GET("/log-aktivitas", logAktivitasH.Daftar)
	// kapan terakhir setiap HP melakukan sinkron
	sekretaris.GET("/perangkat", syncH.Perangkat)

	// orang tua (check-in dengan memindai QR tetap posyandu)
	ortu := protected.Group("/", middleware.RoleRequired("orang_tua"))
	ortu.GET("/keluarga/saya", keluargaH.Get)
	ortu.PUT("/keluarga/saya", keluargaH.SimpanProfil)
	ortu.POST("/keluarga/saya/anak", keluargaH.TambahAnak)
	ortu.PUT("/keluarga/saya/anak/:id", keluargaH.UbahAnak)
	ortu.DELETE("/keluarga/saya/anak/:id", keluargaH.HapusAnak)
	ortu.GET("/keluarga", keluargaH.Get)
	ortu.PUT("/keluarga", keluargaH.SimpanProfil)
	ortu.POST("/keluarga/anak", keluargaH.TambahAnak)
	ortu.PUT("/keluarga/anak/:id", keluargaH.UbahAnak)
	ortu.DELETE("/keluarga/anak/:id", keluargaH.HapusAnak)
	ortu.PUT("/keluarga/anak/:id/arsip", anakArsipH.Arsipkan)    // pindah | meninggal | lainnya
	ortu.PUT("/keluarga/anak/:id/aktifkan", anakArsipH.Aktifkan) // batalkan arsip
	ortu.POST("/jadwal/:id/daftar", jadwalH.Daftar)
	ortu.POST("/jadwal/:id/batal", jadwalH.BatalDaftar)
	ortu.POST("/jadwal/:id/scan", jadwalH.Scan)
	ortu.GET("/jadwal/:id/kartu", jadwalH.Kartu)
	ortu.GET("/riwayat", pelayananH.Riwayat)
	// laporan reaksi setelah imunisasi (riwayat imunisasi awal dicatat bidan)
	ortu.POST("/imunisasi/riwayat/:id/kipi", imunisasiH.LaporKipi)
	// rujukan anak (lihat & unduh surat)
	ortu.GET("/rujukan", rujukanH.DaftarOrangTua)
	ortu.GET("/rujukan/:id", rujukanH.DetailOrangTua)

	// kader (menampilkan QR tetap posyandu, bukan memindai)
	kader := protected.Group("/kader", middleware.RoleRequired("kader"))
	kader.GET("/anak", jadwalH.CariAnak)
	kader.POST("/users/:id/reset-pin", pinH.ResetPIN) // hanya akun orang tua
	kader.GET("/qr", jadwalH.QRPosyandu)              // QR tetap, satu per posyandu
	kader.GET("/jadwal/:id/qr", jadwalH.QRJadwal)
	kader.POST("/jadwal/:id/walkin", jadwalH.WalkIn)
	kader.POST("/pendaftaran/:id/checkin", jadwalH.CheckinManual)
	kader.GET("/jadwal/:id/antrean", pelayananH.AntreanKader)
	kader.GET("/pendaftaran/:id/pengukuran", pelayananH.PengukuranKader)
	kader.PUT("/pendaftaran/:id/pengukuran", pelayananH.CatatPengukuran)
	// delta sync: kirim antrean pengukuran dari HP (maks. 20 data per paket)
	kader.POST("/sync/push", syncH.Push)
	// riwayat pemeriksaan: tanggal posyandu -> anak -> hasil pendataan
	kader.GET("/riwayat/jadwal", pelayananH.KaderRiwayatJadwal)
	kader.GET("/riwayat/jadwal/:id/anak", pelayananH.KaderRiwayatAnak)
	kader.GET("/riwayat/pendaftaran/:id", pelayananH.KaderRiwayatDetail)
	kader.GET("/rekap/tidak-hadir", rekapH.TidakHadir)
	kader.GET("/semua-anak", anakH.Daftar)
	kader.GET("/semua-anak/:anak_id", anakH.Detail)
	// Tambahkan Akun & Data Keluarga oleh kader (orang tua tanpa akun / tanpa HP)
	kader.GET("/cek-akun", kaderKeluargaH.CekAkun) // ?nik=&no_hp= : cek langsung saat diisi
	kader.GET("/keluarga", kaderKeluargaH.Cari)    // ?cari= nama ibu / NIK / No. HP / nama anak
	kader.POST("/keluarga", kaderKeluargaH.Tambah) // akun + data keluarga + satu/lebih anak
	kader.GET("/keluarga/:id", kaderKeluargaH.Detail)
	kader.PUT("/keluarga/:id", kaderKeluargaH.UbahProfil)
	kader.POST("/keluarga/:id/anak", kaderKeluargaH.TambahAnak)
	kader.PUT("/keluarga/:id/anak/:anak_id", kaderKeluargaH.UbahAnak)
	// Daftarkan anak ke sesi posyandu hari ini (walk-in)
	kader.GET("/daftar-anak", jadwalH.CariAnakSesi) // ?cari= nama anak / nama orang tua
	kader.POST("/daftar-anak/:anak_id", jadwalH.DaftarkanAnak)

	// bidan
	bidan := protected.Group("/bidan", middleware.RoleRequired("bidan"))
	bidan.GET("/jadwal/:id/pengukuran", pelayananH.AntreanBidan)
	bidan.GET("/pendaftaran/:id", pelayananH.DetailBidan)
	bidan.PUT("/pendaftaran/:id/catatan", pelayananH.SimpanCatatan)
	// riwayat pemeriksaan: tanggal posyandu -> anak -> hasil pendataan
	bidan.GET("/riwayat/jadwal", pelayananH.BidanRiwayatJadwal)
	bidan.GET("/riwayat/jadwal/:id/anak", pelayananH.BidanRiwayatAnak)
	bidan.GET("/riwayat/pendaftaran/:id", pelayananH.BidanRiwayatDetail)
	// imunisasi susulan (diberikan di luar sesi posyandu)
	bidan.POST("/imunisasi/riwayat", imunisasiH.CatatRiwayat)
	bidan.DELETE("/imunisasi/riwayat/:id", imunisasiH.HapusRiwayat)
	bidan.PUT("/imunisasi/riwayat/:id/konfirmasi", imunisasiH.KonfirmasiRiwayat)
	bidan.PUT("/imunisasi/riwayat/:id/kipi", imunisasiH.TindakLanjutKipi)
	bidan.POST("/imunisasi/anak/:anak_id/konfirmasi-selesai", imunisasiH.SelesaiKonfirmasi)
	// riwayat imunisasi sebelum posyandu (kunjungan pertama) & imunisasi di luar program
	bidan.POST("/imunisasi/anak/:anak_id/riwayat-awal", imunisasiH.CatatRiwayatAwal)
	bidan.DELETE("/imunisasi/mandiri/:id", imunisasiH.HapusImunisasiMandiri)
	// KPSP (skrining perkembangan): ambil 10 pertanyaan sesuai umur anak.
	// Pengisiannya ikut tersimpan lewat PUT /bidan/pendaftaran/:id/catatan.
	bidan.GET("/kpsp/lembar", kpspH.Lembar)
	bidan.GET("/semua-anak", anakH.Daftar)
	bidan.GET("/anak-berisiko", anakH.Berisiko)
	bidan.GET("/semua-anak/:anak_id", anakH.Detail)
	// ringkasan penimbangan (SKDN)
	bidan.GET("/skdn", skdnH.Hitung)
	bidan.GET("/laporan-bulanan", laporanBulananH.Laporan)
	// surat rujukan
	bidan.GET("/rujukan", rujukanH.DaftarBidan) // ?status=aktif|selesai
	bidan.POST("/rujukan", rujukanH.Buat)
	bidan.GET("/rujukan/:id", rujukanH.DetailBidan)
	bidan.PUT("/rujukan/:id", rujukanH.Ubah)
	bidan.DELETE("/rujukan/:id", rujukanH.Hapus)
	bidan.PUT("/rujukan/:id/balik", rujukanH.CatatBalik)
	bidan.POST("/rujukan/:id/batal", rujukanH.Batal)
	bidan.GET("/rujukan-anak", rujukanH.CariAnak)          // ?cari=nama/NIK
	bidan.GET("/rujukan-anak/:anak_id", rujukanH.DataAnak) // data anak otomatis
	// rekap posyandu: status gizi, Vitamin A & obat cacing, anak tidak hadir
	// (sama dengan sekretaris; data dibatasi ke posyandu akun bidan)
	bidan.GET("/rekap/gizi", rekapH.Gizi)
	bidan.GET("/rekap/suplemen", rekapH.Suplemen)
	bidan.GET("/rekap/tidak-hadir", rekapH.TidakHadir)

	return r
}
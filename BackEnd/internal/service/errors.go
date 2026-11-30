package service

import (
	"errors"
	"fmt"
)

var (
	ErrJadwalTidakAda      = errors.New("jadwal tidak ditemukan")
	ErrPendaftaranTidakAda = errors.New("pendaftaran tidak ditemukan")
	ErrAnakTidakAda        = errors.New("anak tidak ditemukan")
)

// ErrValidasi: input tidak valid (kode 400).
type ErrValidasi struct{ Pesan string }

func (e ErrValidasi) Error() string { return e.Pesan }

// ErrKonflik: aturan alur tidak terpenuhi (dijawab dengan kode 409).
type ErrKonflik struct{ Pesan string }

func (e ErrKonflik) Error() string { return e.Pesan }

// ErrTerlarang: pengguna tidak berhak atas data tersebut (kode 403).
type ErrTerlarang struct{ Pesan string }

func (e ErrTerlarang) Error() string { return e.Pesan }

// ErrSinkron: data dari antrean HP ditolak karena konflik version atau sudah dikunci
// (kode 409). Status: models.StatusDataKonflik | models.StatusDataDikunci.
type ErrSinkron struct{ Status, Pesan string }

func (e ErrSinkron) Error() string { return e.Pesan }

func validasi(format string, a ...any) error  { return ErrValidasi{fmt.Sprintf(format, a...)} }
func konflik(format string, a ...any) error   { return ErrKonflik{fmt.Sprintf(format, a...)} }
func terlarang(format string, a ...any) error { return ErrTerlarang{fmt.Sprintf(format, a...)} }

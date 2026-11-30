package models

// Status data untuk delta sync (kolom status_data).
//
// Di server, setiap baris yang sudah tersimpan berarti sudah sampai (tersinkron).
// Nilai konflik & dikunci dipakai pada jawaban POST /sync/push per data, agar HP
// tahu alasan data ditolak. Di HP (SQLite) kolom yang sama berisi
// pending | tersinkron | gagal.
const (
	StatusDataTersinkron = "tersinkron" // data sudah ada di server (default)
	StatusDataKonflik    = "konflik"    // ditolak: version HP lebih lama / diubah perangkat lain
	StatusDataDikunci    = "dikunci"    // ditolak: jadwal posyandu selesai, data tidak dapat diubah
)

package handler

// Endpoint delta sync (offline-first):
//   GET  /health             cek server & database (publik, ringan; HP memakai batas 3 detik)
//   POST /sync/push          kirim antrean data tertunda dari HP (maks. 20 per paket):
//                            kader -> pengukuran, bidan -> pemeriksaan_bidan
//   POST /kader/sync/push    sama dengan /sync/push (khusus kader)
//   GET  /sync/pull?since=   ambil perubahan sejak sinkron terakhir (kader & bidan)
//   GET  /sekretaris/perangkat  kapan terakhir setiap HP melakukan sinkron
//
// Header perangkat dari HP: X-Perangkat-ID (UUID, wajib untuk push),
// X-Platform, X-Nama-Perangkat, X-Versi-Aplikasi (opsional).

import (
	"context"
	"net/http"
	"strings"
	"time"

	"posyandu-api/internal/service"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type SyncHandler struct{ svc *service.SyncService }

func NewSyncHandler(s *service.SyncService) *SyncHandler { return &SyncHandler{s} }

func infoPerangkat(c *gin.Context) service.InfoPerangkat {
	id, _ := uuid.Parse(strings.TrimSpace(c.GetHeader("X-Perangkat-ID")))
	return service.InfoPerangkat{
		ID:       id,
		Platform: strings.TrimSpace(c.GetHeader("X-Platform")),
		Nama:     strings.TrimSpace(c.GetHeader("X-Nama-Perangkat")),
		Versi:    strings.TrimSpace(c.GetHeader("X-Versi-Aplikasi")),
	}
}

// GET /health
func (h *SyncHandler) Health(c *gin.Context) {
	ctx, batal := context.WithTimeout(c.Request.Context(), 2*time.Second)
	defer batal()
	hasil := h.svc.Health(ctx)
	kode := http.StatusOK
	if hasil.Status != "ok" {
		kode = http.StatusServiceUnavailable
	}
	c.JSON(kode, hasil)
}

// POST /sync/push, POST /kader/sync/push
func (h *SyncHandler) Push(c *gin.Context) {
	var in service.PushInput
	if err := c.ShouldBindJSON(&in); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}
	hasil, err := h.svc.Push(c.GetUint("user_id"), c.GetString("role"), c.GetString("posyandu"), infoPerangkat(c), in)
	if err != nil {
		tulisError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"data": hasil})
}

// GET /sync/pull?since=2026-11-30T10:00:00.123+07:00
func (h *SyncHandler) Pull(c *gin.Context) {
	hasil, err := h.svc.Pull(c.GetUint("user_id"), c.GetString("role"), c.GetString("posyandu"), infoPerangkat(c), c.Query("since"))
	if err != nil {
		tulisError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"data": hasil})
}

// GET /sekretaris/perangkat
func (h *SyncHandler) Perangkat(c *gin.Context) {
	list, err := h.svc.PerangkatPosyandu(c.GetString("posyandu"))
	if err != nil {
		tulisError(c, err)
		return
	}
	c.JSON(http.StatusOK, gin.H{"data": list})
}
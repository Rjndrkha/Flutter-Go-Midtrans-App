package handlers

import (
	"basicapi/internal/database"
	"basicapi/internal/models"
	"net/http"

	"github.com/gin-gonic/gin"
)

func GetOrderHistory(c *gin.Context) {
	user, _ := c.Get("currentUser")
	currUser := user.(models.User)

	var orders []models.Order

	if err := database.DB.Preload("Items.Product").
		Where("user_id = ?", currUser.ID).
		Order("created_at desc").
		Find(&orders).Error; err != nil {
		c.JSON(500, gin.H{"error": "Gagal mengambil riwayat"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"status": true,
		"data":   orders,
	})
}

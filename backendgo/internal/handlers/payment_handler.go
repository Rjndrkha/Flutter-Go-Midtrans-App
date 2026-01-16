package handlers

import (
	"basicapi/internal/database"
	"basicapi/internal/models"
	"net/http"
	"os"
	"strings"

	"github.com/gin-gonic/gin"
	"github.com/midtrans/midtrans-go"
	"github.com/midtrans/midtrans-go/coreapi"
)

func HandleNotification(c *gin.Context) {
	var notificationPayload map[string]interface{}
	if err := c.ShouldBindJSON(&notificationPayload); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Payload tidak valid"})
		return
	}

	orderID, _ := notificationPayload["order_id"].(string)

	cAPI := coreapi.Client{}
	cAPI.New(os.Getenv("MIDTRANS_SERVER_KEY"), midtrans.Sandbox)

	transactionStatus, err := cAPI.CheckTransaction(orderID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal verifikasi ke Midtrans"})
		return
	}

	cleanID := strings.Replace(orderID, "AW-ORDER-", "", 1)

	var order models.Order
	if err := database.DB.First(&order, cleanID).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Order tidak ditemukan di DB"})
		return
	}

	switch transactionStatus.TransactionStatus {
	case "settlement", "capture":
		order.StatusBayar = "success"
	case "expire", "deny", "cancel":
		order.StatusBayar = "failed"
	case "pending":
		order.StatusBayar = "pending"
	}

	if err := database.DB.Save(&order).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal update status di database"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "Status pesanan berhasil diperbarui"})
}

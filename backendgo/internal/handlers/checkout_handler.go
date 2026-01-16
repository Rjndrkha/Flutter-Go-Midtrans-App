package handlers

import (
	"basicapi/internal/database"
	"basicapi/internal/models"
	"fmt"
	"net/http"
	"os"

	"github.com/gin-gonic/gin"
	"github.com/midtrans/midtrans-go"
	"github.com/midtrans/midtrans-go/snap"
)

func Checkout(c *gin.Context) {
	user, _ := c.Get("currentUser")
	currUser := user.(models.User)

	var input struct {
		Items []struct {
			ProductID uint `json:"product_id" binding:"required"`
			Qty       int  `json:"qty" binding:"required"`
		} `json:"items" binding:"required"`
	}

	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	var totalHarga int64
	var orderItems []models.OrderItem
	var midtransItems []midtrans.ItemDetails

	for _, item := range input.Items {
		var product models.Product
		if err := database.DB.First(&product, item.ProductID).Error; err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": fmt.Sprintf("Produk ID %d tidak ditemukan", item.ProductID)})
			return
		}

		subTotal := int64(product.Price) * int64(item.Qty)
		totalHarga += subTotal

		orderItems = append(orderItems, models.OrderItem{
			ProductID: item.ProductID,
			Qty:       item.Qty,
			Harga:     int64(product.Price),
		})

		midtransItems = append(midtransItems, midtrans.ItemDetails{
			ID:    fmt.Sprintf("%d", product.ID),
			Name:  product.Name,
			Price: int64(product.Price),
			Qty:   int32(item.Qty),
		})
	}

	order := models.Order{
		UserID:      currUser.ID,
		TotalHarga:  totalHarga,
		StatusBayar: "pending",
		Items:       orderItems,
	}

	if err := database.DB.Create(&order).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal menyimpan order"})
		return
	}

	s := snap.Client{}
	s.New(os.Getenv("MIDTRANS_SERVER_KEY"), midtrans.Sandbox)

	req := &snap.Request{
		TransactionDetails: midtrans.TransactionDetails{
			OrderID:  fmt.Sprintf("AW-ORDER-%d", order.ID),
			GrossAmt: totalHarga,
		},
		Items: &midtransItems,
		CustomerDetail: &midtrans.CustomerDetails{
			FName: currUser.Nama,
			Email: currUser.Email,
			Phone: currUser.Phone,
		},
	}

	snapResp, _ := s.CreateTransaction(req)
	database.DB.Model(&order).Update("SnapToken", snapResp.Token)

	c.JSON(http.StatusOK, gin.H{
		"message":      "Checkout banyak item berhasil",
		"snap_token":   snapResp.Token,
		"redirect_url": snapResp.RedirectURL,
		"order_id":     order.ID,
	})
}

package handlers

import (
	"basicapi/internal/database"
	"basicapi/internal/models"
	"net/http"

	"github.com/gin-gonic/gin"
)

func GetCategories(c *gin.Context) {
	var categories []models.Category
	database.DB.Find(&categories)
	c.JSON(http.StatusOK, gin.H{"data": categories})
}

func GetProducts(c *gin.Context) {
	var products []models.Product
	categoryID := c.Query("category_id")

	query := database.DB.Preload("Category")

	if categoryID != "" {
		query = query.Where("category_id = ?", categoryID)
	}

	if err := query.Find(&products).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal mengambil data"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"data": products})
}

func GetProductDetail(c *gin.Context) {
	id := c.Param("id")
	var product models.Product

	if err := database.DB.Preload("Category").First(&product, id).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Produk tidak ditemukan"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"data": product})
}

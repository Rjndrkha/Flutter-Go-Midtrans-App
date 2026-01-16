package handlers

import (
	"basicapi/internal/database"
	"basicapi/internal/models"
	"basicapi/internal/utils"
	"net/http"

	"github.com/gin-gonic/gin"
)

func Register(c *gin.Context) {
	var input struct {
		Nama     string `json:"nama" binding:"required"`
		Email    string `json:"email" binding:"required,email"`
		Password string `json:"password" binding:"required,min=6,strong_pass"`
	}

	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"status":  false,
			"message": "Validasi gagal: pastikan password memiliki huruf besar, angka, dan simbol",
			"error":   err.Error(),
		})
		return
	}

	hashedPassword, _ := utils.HashPassword(input.Password)

	user := models.User{
		Nama:     input.Nama,
		Email:    input.Email,
		Password: hashedPassword,
	}

	if err := database.DB.Create(&user).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"status":  false,
			"message": "Email sudah terdaftar",
		})
		return
	}

	c.JSON(http.StatusCreated, gin.H{
		"status":  true,
		"message": "Registrasi berhasil",
	})
}

func Login(c *gin.Context) {
	var input struct {
		Email    string `json:"email" binding:"required"`
		Password string `json:"password" binding:"required"`
	}

	if err := c.ShouldBindJSON(&input); err != nil {

		c.JSON(http.StatusBadRequest, gin.H{
			"status":  false,
			"message": err.Error(),
		})
		return
	}

	var user models.User
	if err := database.DB.Where("email = ?", input.Email).First(&user).Error; err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{

			"status":  false,
			"message": "Email Password salah",
		})
		return
	}

	if !utils.CheckPassword(input.Password, user.Password) {
		c.JSON(http.StatusUnauthorized, gin.H{
			"status":  false,
			"message": "Email Password salah",
		})
		return
	}

	token, _ := utils.GenerateToken(user.ID, user.Email, user.Nama)

	c.JSON(http.StatusOK, gin.H{
		"status":  true,
		"message": "Login berhasil",
		"token":   token,
	})
}

func GetProfile(c *gin.Context) {

	user, exists := c.Get("currentUser")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"status":  true,
		"message": "Data profil berhasil diambil",
		"data":    user,
	})
}

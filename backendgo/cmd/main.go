package main

import (
	"basicapi/internal/database"
	"basicapi/internal/routes"
	"log"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
)

func main() {
	err := godotenv.Load()
	if err != nil {
		log.Fatal("Error loading .env file")
	}

	database.InitDB()
	database.SeedData()

	r := gin.Default()
	r.GET("/ping", func(c *gin.Context) {
		c.JSON(200, gin.H{
			"message": "pong",
		})
	})

	// Routes
	routes.AuthRoutes(r)
	routes.UserRoutes(r)
	routes.ProductRoutes(r)
	routes.PaymentRoutes(r)

	r.Run(":8080")
}

package routes

import (
	"basicapi/internal/handlers"

	"github.com/gin-gonic/gin"
)

func ProductRoutes(r *gin.Engine) {
	p := r.Group("/api")
	{
		p.GET("/categories", handlers.GetCategories)
		p.GET("/products", handlers.GetProducts)
		p.GET("/products/:id", handlers.GetProductDetail)
	}
}

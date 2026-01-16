package routes

import (
	"basicapi/internal/handlers"
	"basicapi/internal/middleware"

	"github.com/gin-gonic/gin"
)

func PaymentRoutes(r *gin.Engine) {
	r.POST("/api/payment/notification", handlers.HandleNotification)

	protected := r.Group("/api")
	protected.Use(middleware.AuthMiddleware())
	{
		protected.GET("/shipping/cost", handlers.GetShippingCost)
		protected.GET("/shipping/destination", handlers.SearchDestination)

		protected.POST("/checkout", handlers.Checkout)
		protected.GET("/checkout/history", handlers.GetOrderHistory)
	}
}

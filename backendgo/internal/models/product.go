package models

import "gorm.io/gorm"

type Category struct {
	gorm.Model
	Name     string    `json:"name" binding:"required"`
	Products []Product `json:"products"`
	Image    string    `json:"image" binding:"required"`
}

type Product struct {
	gorm.Model
	Name        string   `json:"name" binding:"required"`
	Image       string   `json:"image" binding:"required"`
	Description string   `json:"description" binding:"required"`
	Price       float64  `json:"price" binding:"required,gt=0"`
	CategoryID  uint     `json:"category_id" binding:"required"`
	Category    Category `json:"category" gorm:"foreignKey:CategoryID"`
}

package models

import "gorm.io/gorm"

type User struct {
	gorm.Model
	Nama     string `json:"nama" binding:"required"`
	Email    string `json:"email" gorm:"unique" binding:"required,email"`
	Password string `json:"-"`
	Phone    string `json:"phone"`
	Address  string `json:"address"`
}

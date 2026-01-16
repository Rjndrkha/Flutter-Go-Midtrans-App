package models

import "gorm.io/gorm"

type Order struct {
	gorm.Model
	UserID      uint   `json:"user_id"`
	TotalHarga  int64  `json:"total_harga"`
	StatusBayar string `json:"status_bayar"`
	SnapToken   string `json:"snap_token"`
	Items       []OrderItem
}

type OrderItem struct {
	gorm.Model
	OrderID   uint    `json:"order_id"`
	ProductID uint    `json:"product_id"`
	Qty       int     `json:"qty"`
	Harga     int64   `json:"harga"`
	Product   Product `json:"product" gorm:"foreignKey:ProductID"`
}

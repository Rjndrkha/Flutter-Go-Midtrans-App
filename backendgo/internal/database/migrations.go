package database

import "basicapi/internal/models"

func RunMigrations() {

	err := DB.AutoMigrate(
		&models.User{},
		&models.Product{},
		&models.Category{},
		&models.Order{},
		&models.OrderItem{},
	)

	if err != nil {
		panic("Gagal melakukan migrasi: " + err.Error())
	}
}

package database

import (
	"basicapi/internal/models"
	"fmt"
)

func SeedData() {
	categories := []models.Category{
		{Name: "Elektronik", Image: "https://down-id.img.susercontent.com/file/dcd61dcb7c1448a132f49f938b0cb553@resize_w640_nl.webp"},
		{Name: "Pakaian", Image: "https://down-id.img.susercontent.com/file/04dba508f1ad19629518defb94999ef9@resize_w640_nl.webp"},
	}

	for _, cat := range categories {
		DB.FirstOrCreate(&cat, models.Category{Name: cat.Name})
	}

	var catElektronik models.Category
	DB.Where("name = ?", "Elektronik").First(&catElektronik)

	var catPakaian models.Category
	DB.Where("name = ?", "Pakaian").First(&catPakaian)

	products := []models.Product{
		{
			Name:        "Kabel Charger Cepat 30W",
			Image:       "https://down-id.img.susercontent.com/file/sg-11134301-7rcda-m66iwyya5e5a62@resize_w900_nl.webp",
			Description: "Kabel charger dengan teknologi pengisian cepat 30W",
			Price:       5000000,
			CategoryID:  catElektronik.ID,
		},
		{
			Name:        "Headset Bluetooth Noise Cancelling",
			Image:       "https://down-id.img.susercontent.com/file/id-11134201-7rbk1-m6sjs6p4qu937d@resize_w900_nl.webp",
			Description: "Headset dengan teknologi noise cancelling untuk pengalaman audio yang lebih baik",
			Price:       15000000,
			CategoryID:  catElektronik.ID,
		},
		{
			Name:        "Kemeja Batik Pria",
			Image:       "https://down-id.img.susercontent.com/file/sg-11134201-23010-3mo75s8g9emv12@resize_w900_nl.webp",
			Description: "Kemeja batik pria dengan motif tradisional yang elegan",
			Price:       100000,
			CategoryID:  catPakaian.ID,
		},
	}

	for _, prod := range products {
		DB.FirstOrCreate(&prod, models.Product{Name: prod.Name})
	}

	fmt.Println("Seeding data berhasil dijalankan!")
}

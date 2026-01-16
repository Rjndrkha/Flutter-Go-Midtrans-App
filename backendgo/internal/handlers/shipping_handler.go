package handlers

import (
	"fmt"
	"io"
	"net/http"

	"github.com/gin-gonic/gin"
)

func SearchDestination(c *gin.Context) {
	keyword := c.Query("keyword")
	apiKey := "a708c6e67ea017945e8ee2ef14642f73"
	url := "https://api.collaborator.komerce.id/tariff/api/v1/destination/search?keyword=" + keyword

	req, _ := http.NewRequest("GET", url, nil)
	req.Header.Add("x-api-key", apiKey)

	res, err := http.DefaultClient.Do(req)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	defer res.Body.Close()
	body, err := io.ReadAll(res.Body)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.Data(http.StatusOK, "application/json", body)
}

func GetShippingCost(c *gin.Context) {
	apiKey := "a708c6e67ea017945e8ee2ef14642f73"

	shipperID := c.DefaultQuery("origin_id", "31597")
	receiverID := c.Query("destination_id")
	weight := c.DefaultQuery("weight", "1")

	url := fmt.Sprintf("https://api.collaborator.komerce.id/tariff/api/v1/calculate?shipper_destination_id=%s&receiver_destination_id=%s&weight=%s&item_value=300000&cod=yes",
		shipperID, receiverID, weight)

	req, _ := http.NewRequest("GET", url, nil)
	req.Header.Add("x-api-key", apiKey)

	res, err := http.DefaultClient.Do(req)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	defer res.Body.Close()
	body, err := io.ReadAll(res.Body)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.Data(http.StatusOK, "application/json", body)
}

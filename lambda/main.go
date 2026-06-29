package main

import (
	"context"
	"encoding/json"
	"fmt"
	"os"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-lambda-go/lambda"
	"github.com/aws/aws-sdk-go/aws"
	"github.com/aws/aws-sdk-go/aws/credentials"
	"github.com/aws/aws-sdk-go/aws/session"
	"github.com/aws/aws-sdk-go/service/dynamodb"
)

func HandleRequest(ctx context.Context, request events.APIGatewayProxyRequest) (events.APIGatewayProxyResponse, error) {
	// 1. Route to the LocalStack Bridge
	host := os.Getenv("LOCALSTACK_HOSTNAME")
	if host == "" {
		host = "192.168.1.200" // Fallback to the mock-aws LXC IP
	}

	// 2. The Offline Security Bypass
	// We MUST hit port 4566 AND inject static dummy credentials ("test"/"test").
	sess := session.Must(session.NewSession(&aws.Config{
		Region:      aws.String("us-east-1"),
		Endpoint:    aws.String(fmt.Sprintf("http://%s:4566", host)),
		Credentials: credentials.NewStaticCredentials("test", "test", ""),
	}))
	db := dynamodb.New(sess)

	// 3. Execute a basic Scan to prove the database connection works
	params := &dynamodb.ScanInput{
		TableName: aws.String("app_data"),
		Limit:     aws.Int64(5),
	}

	result, err := db.Scan(params)
	if err != nil {
		return errorResponse(500, "DynamoDB Scan Error: "+err.Error())
	}

	// 4. Clean up and format the DynamoDB payload
	var records []map[string]string
	for _, item := range result.Items {
		record := make(map[string]string)
		for k, v := range item {
			if v.S != nil {
				record[k] = *v.S
			}
		}
		records = append(records, record)
	}

	// Return a success message alongside whatever data is (or isn't) in the table
	bodyBytes, _ := json.Marshal(map[string]interface{}{
		"status":  "Connection successful",
		"results": records,
	})

	return events.APIGatewayProxyResponse{
		StatusCode: 200,
		Headers: map[string]string{
			"Content-Type": "application/json",
		},
		Body: string(bodyBytes),
	}, nil
}

// errorResponse is a helper to format HTTP errors correctly for API Gateway
func errorResponse(code int, msg string) (events.APIGatewayProxyResponse, error) {
	errJson, _ := json.Marshal(map[string]string{"error": msg})
	return events.APIGatewayProxyResponse{
		StatusCode: code,
		Body:       string(errJson),
	}, nil
}

func main() {
	lambda.Start(HandleRequest)
}

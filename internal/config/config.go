package config

import (
	"os"
	"strconv"

	"github.com/joho/godotenv"
)

type Config struct {
	Port                 string
	DatabaseURL          string
	RabbitMQURL          string
	RabbitMQQueue        string
	MinioEndpoint        string
	MinioAccessKey       string
	MinioSecretKey       string
	MinioRegion          string
	MinioRawBucket       string
	MinioProcessedBucket string
	MinioUseSSL          bool
	JWTSecret            string
}

func Load() Config {
	_ = godotenv.Load()

	return Config{
		Port:                 getEnv("PORT", "8080"),
		DatabaseURL:          getEnv("DATABASE_URL", "postgres://postgres:postgres@localhost:5432/streaming?sslmode=disable"),
		RabbitMQURL:          getEnv("RABBITMQ_URL", "amqp://cpp_producer:producer_secret@localhost:5672/"),
		RabbitMQQueue:        getEnv("RABBITMQ_QUEUE", "transcode_jobs"),
		MinioEndpoint:        getEnv("MINIO_ENDPOINT", "localhost:9000"),
		MinioAccessKey:       getEnv("MINIO_ACCESS_KEY", "transcoder_worker"),
		MinioSecretKey:       getEnv("MINIO_SECRET_KEY", "worker_secret_123"),
		MinioRegion:          getEnv("MINIO_REGION", "us-east-1"),
		MinioRawBucket:       getEnv("MINIO_RAW_BUCKET", "raw-videos"),
		MinioProcessedBucket: getEnv("MINIO_PROCESSED_BUCKET", "processed-videos"),
		MinioUseSSL:          getEnvBool("MINIO_USE_SSL", false),
		JWTSecret:            getEnv("JWT_SECRET", "dev_change_me_before_prod"),
	}
}

func getEnv(key, fallback string) string {
	if val := os.Getenv(key); val != "" {
		return val
	}
	return fallback
}

func getEnvBool(key string, fallback bool) bool {
	val := os.Getenv(key)
	if val == "" {
		return fallback
	}
	parsed, err := strconv.ParseBool(val)
	if err != nil {
		return fallback
	}
	return parsed
}

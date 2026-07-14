from functools import lru_cache
from typing import List, Optional
from pydantic import Field, PostgresDsn, RedisDsn, validator
from pydantic_settings import BaseSettings, SettingsConfigDict
import secrets


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=True,
        extra="ignore",
    )
    
    PROJECT_NAME: str = "RoomVerse AI"
    VERSION: str = "1.0.0"
    API_V1_STR: str = "/api/v1"
    SECRET_KEY: str = Field(default_factory=lambda: secrets.token_urlsafe(32))
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7
    REFRESH_TOKEN_EXPIRE_DAYS: int = 30
    ALGORITHM: str = "HS256"
    
    BACKEND_CORS_ORIGINS: List[str] = [
        "http://localhost:3000",
        "http://localhost:8080",
        "https://roomverse.ai",
        "https://app.roomverse.ai",
    ]
    
    ALLOWED_HOSTS: List[str] = [
        "localhost",
        "127.0.0.1",
        "roomverse.ai",
        "api.roomverse.ai",
        "*.roomverse.ai",
    ]
    
    DATABASE_URL: PostgresDsn = Field(
        default="postgresql+asyncpg://postgres:postgres@localhost:5432/roomverse",
        validation_alias="DATABASE_URL",
    )
    
    SUPABASE_URL: str = Field(default="https://your-project.supabase.co")
    SUPABASE_ANON_KEY: str = Field(default="your-anon-key")
    SUPABASE_SERVICE_ROLE_KEY: str = Field(default="your-service-role-key")
    
    REDIS_URL: RedisDsn = Field(
        default="redis://localhost:6379/0",
        validation_alias="REDIS_URL",
    )
    
    CELERY_BROKER_URL: str = Field(default="redis://localhost:6379/1")
    CELERY_RESULT_BACKEND: str = Field(default="redis://localhost:6379/2")
    
    AWS_ACCESS_KEY_ID: Optional[str] = None
    AWS_SECRET_ACCESS_KEY: Optional[str] = None
    AWS_REGION: str = "us-east-1"
    AWS_S3_BUCKET: str = "roomverse-assets"
    AWS_CLOUDFRONT_DOMAIN: Optional[str] = None
    
    GCP_PROJECT_ID: Optional[str] = None
    GCP_STORAGE_BUCKET: Optional[str] = None
    
    AZURE_STORAGE_CONNECTION_STRING: Optional[str] = None
    AZURE_STORAGE_CONTAINER: str = "roomverse-assets"
    
    AI_SERVICE_URL: str = "http://localhost:8001"
    AI_SERVICE_API_KEY: Optional[str] = None
    
    AR_SERVICE_URL: str = "http://localhost:8002"
    AR_SERVICE_API_KEY: Optional[str] = None
    
    SENTRY_DSN: Optional[str] = None
    SENTRY_ENVIRONMENT: str = "development"
    
    SMTP_HOST: Optional[str] = None
    SMTP_PORT: int = 587
    SMTP_USER: Optional[str] = None
    SMTP_PASSWORD: Optional[str] = None
    EMAIL_FROM: str = "noreply@roomverse.ai"
    EMAIL_FROM_NAME: str = "RoomVerse AI"
    
    FCM_SERVER_KEY: Optional[str] = None
    APNS_KEY_ID: Optional[str] = None
    APNS_TEAM_ID: Optional[str] = None
    APNS_BUNDLE_ID: Optional[str] = None
    APNS_AUTH_KEY_PATH: Optional[str] = None
    
    STRIPE_SECRET_KEY: Optional[str] = None
    STRIPE_PUBLISHABLE_KEY: Optional[str] = None
    STRIPE_WEBHOOK_SECRET: Optional[str] = None
    
    PAYPAL_CLIENT_ID: Optional[str] = None
    PAYPAL_CLIENT_SECRET: Optional[str] = None
    PAYPAL_MODE: str = "sandbox"
    
    GOOGLE_CLIENT_ID: Optional[str] = None
    GOOGLE_CLIENT_SECRET: Optional[str] = None
    APPLE_CLIENT_ID: Optional[str] = None
    APPLE_TEAM_ID: Optional[str] = None
    APPLE_KEY_ID: Optional[str] = None
    APPLE_PRIVATE_KEY: Optional[str] = None
    
    RATE_LIMIT_REQUESTS: int = 100
    RATE_LIMIT_WINDOW: int = 60
    
    MAX_FILE_SIZE: int = 100 * 1024 * 1024
    ALLOWED_FILE_TYPES: List[str] = [
        "image/jpeg",
        "image/png",
        "image/webp",
        "image/heic",
        "video/mp4",
        "video/webm",
        "model/gltf-binary",
        "model/obj",
        "application/octet-stream",
    ]
    
    SCAN_MAX_DURATION: int = 300
    SCAN_MIN_FRAMES: int = 50
    SCAN_MAX_POINTS: int = 5000000
    
    AI_BATCH_SIZE: int = 4
    AI_MAX_RETRIES: int = 3
    AI_TIMEOUT: int = 120
    
    AR_MAX_ANCHORS: int = 100
    AR_PLANE_DETECTION_CONFIDENCE: float = 0.7
    
    DEFAULT_PAGE_SIZE: int = 20
    MAX_PAGE_SIZE: int = 100
    
    CACHE_TTL: int = 3600
    CACHE_MAX_SIZE: int = 10000
    
    LOG_LEVEL: str = "INFO"
    LOG_FORMAT: str = "json"
    
    @validator("BACKEND_CORS_ORIGINS", mode="before")
    @classmethod
    def assemble_cors_origins(cls, v: str | List[str]) -> List[str]:
        if isinstance(v, str) and not v.startswith("["):
            return [i.strip() for i in v.split(",")]
        return v


@lru_cache()
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
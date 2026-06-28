"""应用配置"""

from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    PROJECT_NAME: str = "智能英语学习系统"
    VERSION: str = "0.1.0"
    DEBUG: bool = True
    
    # 数据库
    DATABASE_URL: str = "sqlite:///./english_learning.db"
    
    # JWT
    JWT_SECRET: str = "your-secret-key-change-in-production"
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 30  # 30天
    
    # 阿里云 SMS（短信验证码）
    SMS_ACCESS_KEY: str = ""
    SMS_SECRET_KEY: str = ""
    SMS_SIGN_NAME: str = "智能英语学习"
    
    # 存储
    OSS_ENDPOINT: str = ""
    OSS_BUCKET: str = "english-learning"
    
    model_config = {"env_file": ".env", "extra": "ignore"}


settings = Settings()

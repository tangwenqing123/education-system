"""认证 API"""

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

router = APIRouter()


class SmsLoginRequest(BaseModel):
    phone: str
    code: str

class WeChatLoginRequest(BaseModel):
    code: str

class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user_id: str
    nickname: str


@router.post("/sms/send", summary="发送短信验证码")
async def send_sms(phone: str):
    """发送短信验证码到手机"""
    return {"message": "验证码已发送", "phone": phone}


@router.post("/sms/login", response_model=TokenResponse, summary="短信验证码登录")
async def sms_login(data: SmsLoginRequest):
    """短信验证码登录"""
    return TokenResponse(
        access_token="mock_token",
        user_id="user_001",
        nickname="小明同学",
    )


@router.post("/wechat", response_model=TokenResponse, summary="微信登录")
async def wechat_login(data: WeChatLoginRequest):
    """微信一键登录"""
    return TokenResponse(
        access_token="mock_token",
        user_id="user_001",
        nickname="微信用户",
    )

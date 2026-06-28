"""学习记录 API"""

from fastapi import APIRouter
from pydantic import BaseModel
from datetime import date

router = APIRouter()


class CheckInRequest(BaseModel):
    user_id: str
    date: date


@router.post("/checkin", summary="每日打卡")
async def check_in(data: CheckInRequest):
    """每日学习打卡"""
    return {"message": "打卡成功", "continuous_days": 5}


@router.get("/checkin/calendar", summary="获取打卡日历")
async def get_calendar(user_id: str = None, year: int = None, month: int = None):
    """获取打卡日历数据"""
    return {"year": year, "month": month, "checked_days": [1, 2, 3, 4, 5], "continuous_days": 5}


@router.get("/tasks", summary="获取今日学习任务")
async def get_tasks(user_id: str = None):
    """获取今日学习任务"""
    return {
        "items": [
            {"id": "t1", "title": "Unit 3 课文跟读", "type": "textbook", "target_id": "l1", "completed": True},
            {"id": "t2", "title": "单词听写 Unit 3", "type": "vocabulary", "target_id": "u3", "completed": False},
            {"id": "t3", "title": "情景对话：购物", "type": "pronunciation", "target_id": "shopping", "completed": False},
        ],
        "total": 3,
    }


@router.post("/study-time", summary="记录学习时长")
async def record_study_time(user_id: str, module: str, minutes: int):
    """记录学习时长"""
    return {"message": "记录成功"}

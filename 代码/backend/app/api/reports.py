"""学习报告 API"""

from fastapi import APIRouter
from datetime import date

router = APIRouter()


@router.get("/daily", summary="获取每日报告")
async def get_daily_report(user_id: str = None, report_date: date = None):
    """获取每日学习报告"""
    return {
        "date": str(report_date or date.today()),
        "total_minutes": 45,
        "complete_tasks": 3,
        "total_tasks": 5,
        "check_in_days": 5,
        "module_minutes": {
            "textbook": 20,
            "pronunciation": 12,
            "vocabulary": 8,
            "listening": 5,
        },
    }


@router.get("/weekly", summary="获取每周报告")
async def get_weekly_report(user_id: str = None):
    """获取每周学习报告"""
    return {}


@router.get("/monthly", summary="获取每月报告")
async def get_monthly_report(user_id: str = None):
    """获取每月学习报告"""
    return {}

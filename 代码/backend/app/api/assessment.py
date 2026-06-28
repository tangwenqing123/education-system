"""作业测评 API"""

from fastapi import APIRouter

router = APIRouter()


@router.get("", summary="获取作业列表")
async def list_assessments(user_id: str = None, status: str = None):
    return {"items": [], "total": 0}


@router.post("/{assessment_id}/submit", summary="提交作业")
async def submit_assessment(assessment_id: str):
    return {"message": "提交成功", "score": 92}

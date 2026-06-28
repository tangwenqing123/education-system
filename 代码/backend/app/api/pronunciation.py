"""跟读纠音 API"""

from fastapi import APIRouter, UploadFile, File, Form
from pydantic import BaseModel

router = APIRouter()


class PronunciationResult(BaseModel):
    overall_score: int
    accuracy: int
    fluency: int
    completeness: int
    intonation: int
    word_results: list[dict]
    suggestion: str


@router.post("/evaluate", summary="提交口语评测")
async def evaluate_pronunciation(
    audio: UploadFile = File(...),
    reference_text: str = Form(...),
    lesson_id: str = Form(...),
    sentence_id: str = Form(...),
):
    """
    提交录音进行口语评测
    
    调用你的 AI 引擎 IAiEngine.evaluatePronunciation()
    """
    # 模拟评测结果
    return {
        "overall_score": 85,
        "accuracy": 82,
        "fluency": 90,
        "completeness": 88,
        "intonation": 78,
        "word_results": [
            {"word": "This", "status": "correct", "score": 95, "phonemes": []},
            {"word": "is", "status": "correct", "score": 92, "phonemes": []},
            {"word": "a", "status": "warning", "score": 70, "phonemes": [{"phoneme": "/ə/", "status": "wrong", "actual": "/eɪ/"}]},
        ],
        "suggestion": "注意 /ə/ 的发音，不要发成 /eɪ/",
    }


@router.get("/records/{lesson_id}", summary="获取历史评测记录")
async def get_records(lesson_id: str, user_id: str = None):
    """获取某课的历史评测记录"""
    return {"items": [], "total": 0}

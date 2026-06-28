"""课本 API"""

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

router = APIRouter()

# 模拟课本数据
TEXTBOOKS = {
    "pep_3a": {
        "id": "pep_3a",
        "name": "人教PEP 三年级上册",
        "version": "pep",
        "grade_id": "grade_3",
        "units": [
            {
                "id": "u1", "name": "Unit 1 Hello!", "order": 1,
                "lessons": [
                    {
                        "id": "l1", "title": "Lesson 1", "page_number": 2,
                        "audio_url": "https://audio.example.com/pep3a_u1_l1.mp3",
                        "sentences": [
                            {"id": "s1", "english": "Hello, I'm Mike.", "chinese": "你好，我是迈克。", "order": 1, "start_time": 0, "end_time": 2.5},
                            {"id": "s2", "english": "What's your name?", "chinese": "你叫什么名字？", "order": 2, "start_time": 2.5, "end_time": 5.0},
                            {"id": "s3", "english": "My name's Sarah.", "chinese": "我叫萨拉。", "order": 3, "start_time": 5.0, "end_time": 7.5},
                        ],
                        "words": [
                            {"id": "w1", "word": "hello", "phonetic": "/həˈləʊ/", "meaning": "你好", "part_of_speech": "int."},
                            {"id": "w2", "word": "name", "phonetic": "/neɪm/", "meaning": "名字", "part_of_speech": "n."},
                        ],
                    },
                ],
            },
        ],
    }
}


@router.get("", summary="获取课本列表")
async def list_textbooks(grade_id: str = None):
    """获取可用的课本列表"""
    return {"items": list(TEXTBOOKS.values()), "total": len(TEXTBOOKS)}


@router.get("/{textbook_id}", summary="获取课本详情")
async def get_textbook(textbook_id: str):
    """获取课本完整内容（含单元、课文、句子、单词）"""
    textbook = TEXTBOOKS.get(textbook_id)
    if not textbook:
        raise HTTPException(status_code=404, detail="课本不存在")
    return textbook

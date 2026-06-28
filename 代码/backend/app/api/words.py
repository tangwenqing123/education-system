"""单词 API"""

from fastapi import APIRouter
from pydantic import BaseModel

router = APIRouter()


@router.get("", summary="获取单词列表")
async def list_words(textbook_id: str = None, unit_id: str = None):
    """获取单词列表"""
    return {"items": [], "total": 0}


@router.get("/{word_id}", summary="获取单词详情")
async def get_word(word_id: str):
    """获取单词发音、拼读、释义、例句"""
    return {
        "id": word_id,
        "word": "apple",
        "phonetic_uk": "/ˈæp.l/",
        "phonetic_us": "/ˈæp.l/",
        "meaning": "苹果",
        "part_of_speech": "n.",
        "example_en": "I have an apple.",
        "example_zh": "我有一个苹果。",
        "audio_url_uk": "https://audio.example.com/apple_uk.mp3",
        "audio_url_us": "https://audio.example.com/apple_us.mp3",
    }

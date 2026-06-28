"""情景口语 API"""

from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from pydantic import BaseModel

router = APIRouter()

SCENARIOS = [
    {"id": "shopping", "name": "购物", "icon": "🛍️", "level": "入门", "description": "在商店购物对话"},
    {"id": "restaurant", "name": "餐厅", "icon": "🍽️", "level": "初级", "description": "在餐厅点餐对话"},
    {"id": "school", "name": "校园", "icon": "🏫", "level": "初级", "description": "校园日常对话"},
]


@router.get("", summary="获取场景列表")
async def list_scenarios():
    """获取所有情景口语场景"""
    return {"items": SCENARIOS, "total": len(SCENARIOS)}


@router.websocket("/ws/{scene_id}")
async def scenario_websocket(websocket: WebSocket, scene_id: str):
    """
    WebSocket 对话接口
    
    调用你的 AI 引擎 IAiEngine.startConversation()
    """
    await websocket.accept()
    try:
        while True:
            data = await websocket.receive_json()
            # 处理用户输入，返回 AI 回复
            await websocket.send_json({
                "type": "ai_speech",
                "text": "That sounds great! Tell me more.",
                "audio_url": None,
            })
    except WebSocketDisconnect:
        pass

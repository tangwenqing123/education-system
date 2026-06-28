"""听力 API"""

from fastapi import APIRouter

router = APIRouter()


@router.get("", summary="获取听力材料列表")
async def list_materials(level: str = None, type: str = None):
    """获取分级听力材料"""
    return {"items": [], "total": 0}


@router.get("/{material_id}", summary="获取听力材料详情")
async def get_material(material_id: str):
    """获取听力内容、题目、原文"""
    return {}

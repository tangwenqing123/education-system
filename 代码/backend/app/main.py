"""智能英语学习系统 — 后端 API 服务"""

from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api import auth, textbooks, words, pronunciation, scenarios, listening, assessment, reports, study

@asynccontextmanager
async def lifespan(app: FastAPI):
    yield

app = FastAPI(
    title="智能英语学习系统 API",
    version="0.1.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 注册路由
app.include_router(auth.router, prefix="/api/auth", tags=["认证"])
app.include_router(textbooks.router, prefix="/api/textbooks", tags=["课本"])
app.include_router(words.router, prefix="/api/words", tags=["单词"])
app.include_router(pronunciation.router, prefix="/api/pronunciation", tags=["跟读纠音"])
app.include_router(scenarios.router, prefix="/api/scenarios", tags=["情景口语"])
app.include_router(listening.router, prefix="/api/listening", tags=["听力"])
app.include_router(assessment.router, prefix="/api/assessment", tags=["作业测评"])
app.include_router(reports.router, prefix="/api/reports", tags=["学习报告"])
app.include_router(study.router, prefix="/api/study", tags=["学习记录"])


@app.get("/")
async def root():
    """API 首页"""
    return {
        "name": "智能英语学习系统 API",
        "version": "0.1.0",
        "status": "running",
        "endpoints": {
            "health": "/health",
            "docs": "/docs",
            "认证": "/api/auth/*",
            "课本": "/api/textbooks/*",
            "单词": "/api/words/*",
            "跟读": "/api/pronunciation/*",
            "口语": "/api/scenarios/*",
            "听力": "/api/listening/*",
            "作业": "/api/assessment/*",
            "报告": "/api/reports/*",
            "学习": "/api/study/*",
        }
    }


@app.get("/health")
async def health():
    return {"status": "ok"}

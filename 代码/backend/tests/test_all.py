"""
智能英语学习系统 — 后端测试套件

运行方式:
    cd backend
    pip install pytest httpx pytest-asyncio
    python -m pytest tests/ -v

测试类型:
    1. 冒烟测试 (smoke) — 服务是否活着
    2. 单元测试 (unit) — 各 API 是否正常
    3. 端到端测试 (e2e) — 完整业务流程
"""

import pytest
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


# ====================================================================
# 1. 冒烟测试 — 服务健康检查
# ====================================================================

class TestSmoke:
    """冒烟测试：确认服务启动正常"""

    def test_health_check(self):
        """服务健康检查"""
        response = client.get("/health")
        assert response.status_code == 200
        assert response.json() == {"status": "ok"}

    def test_app_title(self):
        """API 标题正确"""
        assert app.title == "智能英语学习系统 API"

    def test_app_version(self):
        """API 版本号"""
        assert app.version == "0.1.0"


# ====================================================================
# 2. 单元测试 — 各模块 API
# ====================================================================

class TestAuthAPI:
    """认证模块单元测试"""

    def test_send_sms(self):
        """发送验证码"""
        response = client.post("/api/auth/sms/send?phone=13800138000")
        assert response.status_code == 200
        data = response.json()
        assert data["message"] == "验证码已发送"

    def test_sms_login(self):
        """短信登录"""
        response = client.post("/api/auth/sms/login", json={
            "phone": "13800138000",
            "code": "123456",
        })
        assert response.status_code == 200
        data = response.json()
        assert "access_token" in data
        assert data["token_type"] == "bearer"

    def test_wechat_login(self):
        """微信登录"""
        response = client.post("/api/auth/wechat", json={
            "code": "mock_wechat_code",
        })
        assert response.status_code == 200
        data = response.json()
        assert data["user_id"] is not None


class TestTextbookAPI:
    """课本模块单元测试"""

    def test_list_textbooks(self):
        """获取课本列表"""
        response = client.get("/api/textbooks")
        assert response.status_code == 200
        data = response.json()
        assert data["total"] > 0
        assert len(data["items"]) > 0

    def test_get_textbook_detail(self):
        """获取课本详情"""
        response = client.get("/api/textbooks/pep_3a")
        assert response.status_code == 200
        data = response.json()
        assert data["name"] == "人教PEP 三年级上册"
        assert "units" in data
        assert len(data["units"]) > 0
        assert "lessons" in data["units"][0]
        assert "sentences" in data["units"][0]["lessons"][0]
        assert "words" in data["units"][0]["lessons"][0]

    def test_get_nonexistent_textbook(self):
        """获取不存在的课本返回 404"""
        response = client.get("/api/textbooks/nonexistent")
        assert response.status_code == 404


class TestPronunciationAPI:
    """跟读评测模块单元测试"""

    def test_evaluate_pronunciation(self):
        """提交口语评测（模拟音频文件）"""
        # 使用模拟数据测试
        response = client.post(
            "/api/pronunciation/evaluate",
            data={
                "reference_text": "This is a test sentence.",
                "lesson_id": "l1",
                "sentence_id": "s1",
            },
            files={"audio": ("test.wav", b"mock audio data", "audio/wav")},
        )
        assert response.status_code == 200
        data = response.json()
        assert "overall_score" in data
        assert 0 <= data["overall_score"] <= 100
        assert len(data["word_results"]) > 0
        assert "suggestion" in data

    def test_get_records(self):
        """获取评测记录"""
        response = client.get("/api/pronunciation/records/l1")
        assert response.status_code == 200
        assert "items" in response.json()


class TestStudyAPI:
    """学习记录模块单元测试"""

    def test_daily_tasks(self):
        """获取今日任务"""
        response = client.get("/api/study/tasks")
        assert response.status_code == 200
        data = response.json()
        assert data["total"] > 0
        assert len(data["items"]) > 0

    def test_checkin(self):
        """每日打卡"""
        response = client.post("/api/study/checkin", json={
            "user_id": "user_001",
            "date": "2026-06-16",
        })
        assert response.status_code == 200
        assert response.json()["message"] == "打卡成功"

    def test_checkin_calendar(self):
        """打卡日历"""
        response = client.get("/api/study/checkin/calendar?year=2026&month=6")
        assert response.status_code == 200
        data = response.json()
        assert "checked_days" in data
        assert data["continuous_days"] > 0


class TestScenariosAPI:
    """情景口语模块单元测试"""

    def test_list_scenarios(self):
        """获取场景列表"""
        response = client.get("/api/scenarios")
        assert response.status_code == 200
        data = response.json()
        assert data["total"] >= 3
        # 检查必备场景
        scene_ids = [s["id"] for s in data["items"]]
        assert "shopping" in scene_ids
        assert "restaurant" in scene_ids


class TestReportAPI:
    """学习报告模块单元测试"""

    def test_daily_report(self):
        """获取每日报告"""
        response = client.get("/api/reports/daily?user_id=user_001")
        assert response.status_code == 200
        data = response.json()
        assert "total_minutes" in data
        assert data["total_minutes"] > 0
        assert "module_minutes" in data


# ====================================================================
# 3. 端到端测试 — 完整业务流程
# ====================================================================

class TestE2EFlow:
    """端到端测试：模拟用户完整学习流程"""

    def test_e2e_login_to_study(self):
        """
        场景: 用户登录 → 查看课本 → 跟读评测 → 查看报告
        """
        # Step 1: 登录
        login_resp = client.post("/api/auth/sms/login", json={
            "phone": "13800138000",
            "code": "123456",
        })
        assert login_resp.status_code == 200
        token = login_resp.json()["access_token"]
        assert token is not None
        headers = {"Authorization": f"Bearer {token}"}

        # Step 2: 获取课本列表
        textbooks_resp = client.get("/api/textbooks")
        assert textbooks_resp.status_code == 200
        textbooks = textbooks_resp.json()["items"]
        assert len(textbooks) > 0

        # Step 3: 查看第一本课本详情
        textbook_id = textbooks[0]["id"]
        detail_resp = client.get(f"/api/textbooks/{textbook_id}")
        assert detail_resp.status_code == 200
        first_lesson = detail_resp.json()["units"][0]["lessons"][0]
        assert first_lesson["id"] is not None

        # Step 4: 获取今日学习任务
        tasks_resp = client.get("/api/study/tasks")
        assert tasks_resp.status_code == 200
        assert tasks_resp.json()["total"] > 0

        # Step 5: 进行口语评测
        eval_resp = client.post(
            "/api/pronunciation/evaluate",
            data={
                "reference_text": "Hello, I'm Mike.",
                "lesson_id": first_lesson["id"],
                "sentence_id": first_lesson["sentences"][0]["id"],
            },
            files={"audio": ("test.wav", b"mock audio data", "audio/wav")},
        )
        assert eval_resp.status_code == 200
        score = eval_resp.json()["overall_score"]
        assert 0 <= score <= 100

        # Step 6: 打卡
        checkin_resp = client.post("/api/study/checkin", json={
            "user_id": "user_001",
            "date": "2026-06-16",
        })
        assert checkin_resp.status_code == 200

        # Step 7: 查看学习报告
        report_resp = client.get("/api/reports/daily")
        assert report_resp.status_code == 200
        report = report_resp.json()
        assert report["total_minutes"] >= 0
        assert report["complete_tasks"] >= 0

    def test_e2e_pronunciation_workflow(self):
        """
        场景: 完整的跟读纠音流程
        选句子 → 录音 → 评测 → 查看结果
        """
        # 获取评测结果
        response = client.post(
            "/api/pronunciation/evaluate",
            data={
                "reference_text": "This is an apple.",
                "lesson_id": "l1",
                "sentence_id": "s1",
            },
            files={"audio": ("recording.wav", b"audio data", "audio/wav")},
        )
        assert response.status_code == 200
        result = response.json()

        # 验证评测结果的完整性
        assert result["overall_score"] > 0
        assert result["accuracy"] > 0
        assert result["fluency"] > 0
        assert result["completeness"] > 0
        assert result["intonation"] >= 0

        # 验证逐词结果
        assert len(result["word_results"]) > 0
        for word_result in result["word_results"]:
            assert "word" in word_result
            assert "status" in word_result
            assert word_result["status"] in ["correct", "error", "warning"]

        # 验证优化建议
        assert result["suggestion"] != ""

    def test_e2e_multi_module(self):
        """
        场景: 跨模块数据流转
        学课本 → 查单词 → 做听力 → 看报告
        """
        # 获取课本
        textbook = client.get("/api/textbooks/pep_3a").json()
        first_lesson = textbook["units"][0]["lessons"][0]

        # 课文中的单词应该存在
        assert len(first_lesson["words"]) > 0

        # 获取单词详情
        word_id = first_lesson["words"][0]["id"]
        word_detail = client.get(f"/api/words/{word_id}").json()
        assert word_detail["word"] is not None

        # 获取听力材料
        listening = client.get("/api/listening").json()
        assert "items" in listening

        # 获取报告
        report = client.get("/api/reports/daily").json()
        assert report is not None


class TestEdgeCases:
    """边界情况测试"""

    def test_empty_reference_text(self):
        """空参考文本"""
        response = client.post(
            "/api/pronunciation/evaluate",
            data={"reference_text": "", "lesson_id": "l1", "sentence_id": "s1"},
            files={"audio": ("test.wav", b"", "audio/wav")},
        )
        # 应该返回错误或默认结果
        assert response.status_code in (200, 422)

    def test_long_text(self):
        """超长文本"""
        long_text = "Hello " * 1000
        response = client.post(
            "/api/pronunciation/evaluate",
            data={"reference_text": long_text, "lesson_id": "l1", "sentence_id": "s1"},
            files={"audio": ("test.wav", b"x" * 1000000, "audio/wav")},
        )
        assert response.status_code == 200

    def test_concurrent_requests(self):
        """并发请求测试"""
        import concurrent.futures

        def make_request(_):
            return client.get("/api/textbooks")

        with concurrent.futures.ThreadPoolExecutor(max_workers=5) as executor:
            results = list(executor.map(make_request, range(10)))

        assert all(r.status_code == 200 for r in results)

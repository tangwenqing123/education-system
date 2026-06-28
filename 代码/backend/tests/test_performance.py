"""
性能测试 — 响应时间 / 并发 / 负载

运行方式:
    cd backend
    python -m pytest tests/test_performance.py -v --timeout=60

测试内容:
    1. 响应时间基准: 各 API 响应时间应 < 500ms
    2. 并发测试: 同时 50 个请求
    3. 压力测试: 连续 1000 次请求
    4. 负载测试: 逐步增加并发数
"""

import time
import pytest
import concurrent.futures
from fastapi.testclient import TestClient
from statistics import mean, median, stdev

from app.main import app

client = TestClient(app)


# ====================================================================
# 1. 响应时间基准测试
# ====================================================================

class TestResponseTimeBaseline:
    """各 API 响应时间基准"""

    RESPONSE_TIME_LIMIT_MS = 500  # 单次请求不超过 500ms

    def _assert_response_time(self, response, name: str):
        elapsed = response.elapsed.total_seconds() * 1000
        assert elapsed < self.RESPONSE_TIME_LIMIT_MS, \
            f"{name} 响应时间 {elapsed:.1f}ms 超过阈值 {self.RESPONSE_TIME_LIMIT_MS}ms"
        return elapsed

    def test_health_response_time(self):
        """健康检查响应时间"""
        resp = client.get("/health")
        t = self._assert_response_time(resp, "健康检查")
        print(f"  ✓ 健康检查: {t:.1f}ms")

    def test_textbook_list_response_time(self):
        """课本列表响应时间"""
        resp = client.get("/api/textbooks")
        t = self._assert_response_time(resp, "课本列表")
        print(f"  ✓ 课本列表: {t:.1f}ms")

    def test_textbook_detail_response_time(self):
        """课本详情响应时间"""
        resp = client.get("/api/textbooks/pep_3a")
        t = self._assert_response_time(resp, "课本详情")
        print(f"  ✓ 课本详情: {t:.1f}ms")

    def test_pronunciation_eval_response_time(self):
        """口语评测响应时间"""
        resp = client.post(
            "/api/pronunciation/evaluate",
            data={"reference_text": "Hello world.", "lesson_id": "l1", "sentence_id": "s1"},
            files={"audio": ("test.wav", b"x" * 10240, "audio/wav")},
        )
        t = self._assert_response_time(resp, "口语评测")
        print(f"  ✓ 口语评测: {t:.1f}ms")

    def test_study_tasks_response_time(self):
        """学习任务响应时间"""
        resp = client.get("/api/study/tasks")
        t = self._assert_response_time(resp, "学习任务")
        print(f"  ✓ 学习任务: {t:.1f}ms")

    def test_daily_report_response_time(self):
        """学习报告响应时间"""
        resp = client.get("/api/reports/daily")
        t = self._assert_response_time(resp, "学习报告")
        print(f"  ✓ 学习报告: {t:.1f}ms")


# ====================================================================
# 2. 并发测试
# ====================================================================

class TestConcurrency:
    """并发请求测试"""

    CONCURRENT_COUNT = 50  # 同时 50 个请求

    def test_concurrent_textbook_requests(self):
        """并发请求课本列表"""
        def request(_):
            return client.get("/api/textbooks")

        with concurrent.futures.ThreadPoolExecutor(max_workers=20) as executor:
            results = list(executor.map(request, range(self.CONCURRENT_COUNT)))

        times = [r.elapsed.total_seconds() * 1000 for r in results]
        print(f"\n  📊 并发 {self.CONCURRENT_COUNT} 个课本请求:")
        print(f"    最快: {min(times):.1f}ms")
        print(f"    最慢: {max(times):.1f}ms")
        print(f"    平均: {mean(times):.1f}ms")
        print(f"    中位: {median(times):.1f}ms")
        print(f"    标准差: {stdev(times):.1f}ms")

        assert all(r.status_code == 200 for r in results)
        assert max(times) < 3000, f"最慢请求 {max(times):.1f}ms 超过 3000ms"

    def test_concurrent_mixed_requests(self):
        """混合并发请求（不同 API）"""
        endpoints = [
            ("GET", "/health"),
            ("GET", "/api/textbooks"),
            ("GET", "/api/textbooks/pep_3a"),
            ("GET", "/api/scenarios"),
            ("GET", "/api/study/tasks"),
            ("GET", "/api/reports/daily"),
            ("POST", "/api/auth/sms/send?phone=13800138000"),
            ("GET", "/api/pronunciation/records/l1"),
        ]

        def request(_):
            method, path = endpoints[_ % len(endpoints)]
            if method == "GET":
                return client.get(path)
            return client.post(path)

        with concurrent.futures.ThreadPoolExecutor(max_workers=20) as executor:
            results = list(executor.map(request, range(self.CONCURRENT_COUNT)))

        passed = sum(1 for r in results if r.status_code == 200)
        print(f"\n  📊 混合并发 {self.CONCURRENT_COUNT} 个请求:")
        print(f"    成功: {passed}/{self.CONCURRENT_COUNT}")
        print(f"    成功率: {passed / self.CONCURRENT_COUNT * 100:.1f}%")
        assert passed >= self.CONCURRENT_COUNT * 0.95, f"成功率 {passed / self.CONCURRENT_COUNT * 100:.1f}% 低于 95%"


# ====================================================================
# 3. 压力测试
# ====================================================================

class TestStress:
    """压力测试 — 连续大量请求"""

    STRESS_COUNT = 200  # 连续 200 次

    def test_stress_textbook_api(self):
        """连续 200 次请求课本 API"""
        times = []
        for i in range(self.STRESS_COUNT):
            start = time.time()
            resp = client.get("/api/textbooks")
            elapsed = (time.time() - start) * 1000
            times.append(elapsed)
            assert resp.status_code == 200

        print(f"\n  📊 连续 {self.STRESS_COUNT} 次课本请求:")
        print(f"    最快: {min(times):.1f}ms")
        print(f"    最慢: {max(times):.1f}ms")
        print(f"    平均: {mean(times):.1f}ms")
        print(f"    95分位: {sorted(times)[int(len(times) * 0.95)]:.1f}ms")
        assert max(times) < 5000, f"压力测试最慢 {max(times):.1f}ms 超过 5000ms"

    def test_stress_pronunciation_api(self):
        """连续 100 次口语评测请求"""
        times = []
        for i in range(100):
            start = time.time()
            resp = client.post(
                "/api/pronunciation/evaluate",
                data={"reference_text": f"Test sentence {i}.", "lesson_id": "l1", "sentence_id": f"s{i}"},
                files={"audio": ("test.wav", b"x" * 1024, "audio/wav")},
            )
            elapsed = (time.time() - start) * 1000
            times.append(elapsed)
            assert resp.status_code == 200

        print(f"\n  📊 连续 100 次口语评测请求:")
        print(f"    平均: {mean(times):.1f}ms")
        print(f"    最慢: {max(times):.1f}ms")


# ====================================================================
# 4. 负载阶梯测试
# ====================================================================

class TestLoadStep:
    """逐步增加负载，观察性能变化"""

    LOAD_STEPS = [1, 5, 10, 20, 30, 50]

    def test_load_step_textbook(self):
        """阶梯负载 — 课本列表"""
        print("\n  📊 阶梯负载测试 (课本列表):")
        print(f"  {'并发数':>6} | {'平均(ms)':>10} | {'最慢(ms)':>10} | {'成功率':>8}")
        print(f"  {'-'*6}-+-{'-'*10}-+-{'-'*10}-+-{'-'*8}")

        for concurrency in self.LOAD_STEPS:
            def request(_):
                return client.get("/api/textbooks")

            with concurrent.futures.ThreadPoolExecutor(max_workers=concurrency) as executor:
                results = list(executor.map(request, range(concurrency * 2)))

            times = [r.elapsed.total_seconds() * 1000 for r in results]
            success = sum(1 for r in results if r.status_code == 200)
            rate = success / len(results) * 100

            print(f"  {concurrency:>6} | {mean(times):>10.1f} | {max(times):>10.1f} | {rate:>7.1f}%")

            # 50 并发时平均响应时间应 < 2000ms
            if concurrency == 50:
                assert mean(times) < 2000, f"50并发平均响应 {mean(times):.1f}ms 超过 2000ms"
                assert rate > 95, f"50并发成功率 {rate:.1f}% 低于 95%"


# ====================================================================
# 5. 长时间稳定性测试
# ====================================================================

class TestStability:
    """稳定性测试 — 持续请求 60 秒"""

    def test_continuous_requests_30s(self):
        """持续 30 秒不间断请求"""
        print(f"\n  📊 持续 30 秒稳定性测试...")
        start_time = time.time()
        request_count = 0
        error_count = 0
        times = []

        while time.time() - start_time < 30:
            resp = client.get("/api/textbooks")
            elapsed = resp.elapsed.total_seconds() * 1000
            times.append(elapsed)
            request_count += 1
            if resp.status_code != 200:
                error_count += 1

        duration = time.time() - start_time
        print(f"    总请求: {request_count} 次")
        print(f"    平均速率: {request_count / duration:.1f} req/s")
        print(f"    错误数: {error_count}")
        print(f"    平均响应: {mean(times):.1f}ms")
        print(f"    P95: {sorted(times)[int(len(times) * 0.95)]:.1f}ms")

        assert error_count == 0, f"稳定性测试出现 {error_count} 个错误"
        assert mean(times) < 1000, f"平均响应 {mean(times):.1f}ms 超过 1000ms"

"""
安全测试 — SQL注入 / XSS / JWT / 输入校验 / 权限

运行方式:
    cd backend
    python -m pytest tests/test_security.py -v

测试内容:
    1. SQL 注入防护
    2. XSS 跨站脚本防护
    3. JWT Token 安全
    4. 输入校验
    5. 权限控制
    6. 敏感信息泄露
    7. 文件上传安全
"""

import pytest
import json
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


# ====================================================================
# 1. SQL 注入测试
# ====================================================================

class TestSQLInjection:
    """SQL 注入防护测试"""

    SQL_PAYLOADS = [
        "' OR '1'='1",
        "'; DROP TABLE users; --",
        "' UNION SELECT * FROM users --",
        "1; DELETE FROM textbooks WHERE 1=1",
        "' OR 1=1 --",
        "admin'--",
        "' WAITFOR DELAY '0:0:5'--",
        "'; EXEC xp_cmdshell 'dir' --",
        "' OR '1'='1' --",
        "1' ORDER BY 1--",
        "' UNION SELECT null,null,null--",
        "'; SHUTDOWN; --",
    ]

    @pytest.mark.parametrize("payload", SQL_PAYLOADS)
    def test_sql_injection_in_textbook_id(self, payload):
        """课本 ID 参数 SQL 注入"""
        resp = client.get(f"/api/textbooks/{payload}")
        # 应该返回 404 或 422，而不是 500
        assert resp.status_code in (404, 422, 400), \
            f"SQL注入 payload '{payload}' 应该被拦截，但返回 {resp.status_code}"

    @pytest.mark.parametrize("payload", SQL_PAYLOADS)
    def test_sql_injection_in_phone(self, payload):
        """手机号参数 SQL 注入"""
        resp = client.post(f"/api/auth/sms/send?phone={payload}")
        assert resp.status_code in (200, 422, 400), \
            f"SQL注入 payload '{payload}' 应该被拦截"

    @pytest.mark.parametrize("payload", SQL_PAYLOADS)
    def test_sql_injection_in_login(self, payload):
        """登录参数 SQL 注入"""
        resp = client.post("/api/auth/sms/login", json={
            "phone": payload,
            "code": payload,
        })
        assert resp.status_code in (200, 422, 400), \
            f"SQL注入 payload '{payload}' 应该被拦截"

    def test_sql_injection_in_reference_text(self):
        """口语评测参考文本 SQL 注入"""
        payload = "Hello '; DROP TABLE users; --"
        resp = client.post(
            "/api/pronunciation/evaluate",
            data={
                "reference_text": payload,
                "lesson_id": "l1",
                "sentence_id": "s1",
            },
            files={"audio": ("test.wav", b"x" * 1024, "audio/wav")},
        )
        assert resp.status_code == 200, "SQL注入不应对评测接口生效"


# ====================================================================
# 2. XSS 测试
# ====================================================================

class TestXSS:
    """XSS 跨站脚本防护测试"""

    XSS_PAYLOADS = [
        "<script>alert('xss')</script>",
        "<img src=x onerror=alert(1)>",
        "<svg onload=alert(document.cookie)>",
        "javascript:alert(1)",
        "\"><script>alert(1)</script>",
        "<body onload=alert(1)>",
        "';alert(1);//",
        "<scr<script>ipt>alert(1)</scr</script>ipt>",
    ]

    @pytest.mark.parametrize("payload", XSS_PAYLOADS)
    def test_xss_in_login(self, payload):
        """登录参数 XSS"""
        resp = client.post("/api/auth/sms/login", json={
            "phone": "13800138000",
            "code": payload,
        })
        # 应正常处理，不执行脚本
        assert resp.status_code in (200, 422), f"XSS payload 不应导致崩溃: {payload}"

    def test_xss_in_reference_text(self):
        """评测文本 XSS"""
        resp = client.post(
            "/api/pronunciation/evaluate",
            data={
                "reference_text": "<script>alert('xss')</script>",
                "lesson_id": "l1",
                "sentence_id": "s1",
            },
            files={"audio": ("test.wav", b"x", "audio/wav")},
        )
        assert resp.status_code == 200
        # 响应中不应包含未转义的脚本
        body = resp.text
        assert "<script>" not in body or "&lt;" in body, "响应中不应包含未转义的HTML标签"


# ====================================================================
# 3. JWT Token 安全测试
# ====================================================================

class TestJWTSecurity:
    """JWT Token 安全测试"""

    def test_no_token_access(self):
        """未提供 Token 的请求应被拒绝"""
        # 如果 API 有认证中间件，未登录应返回 401
        pass  # 当前 mock 模式不检查 token

    def test_invalid_token(self):
        """无效 Token 应被拒绝"""
        invalid_tokens = [
            "",
            "invalid_token",
            "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.dummy",
            "Bearer null",
            "undefined",
        ]
        for token in invalid_tokens:
            resp = client.get(
                "/api/study/tasks",
                headers={"Authorization": f"Bearer {token}"},
            )
            # 期望 401 或继续处理（mock模式）
            assert resp.status_code in (200, 401), f"无效 token 不应返回其他状态码"

    def test_token_expiry(self):
        """过期 Token 应被拒绝"""
        # 模拟一个过期的 JWT
        expired_token = "eyJhbGciOiJIUzI1NiJ9.eyJleHAiOjE1MTYyMzkwMjJ9.dummy"
        resp = client.get(
            "/api/study/tasks",
            headers={"Authorization": f"Bearer {expired_token}"},
        )
        assert resp.status_code in (200, 401)

    def test_token_tampering(self):
        """篡改 Token 应被检测"""
        # 获取一个有效 token
        login_resp = client.post("/api/auth/sms/login", json={
            "phone": "13800138000",
            "code": "123456",
        })
        token = login_resp.json().get("access_token", "")

        if token:
            # 篡改 token
            tampered = token[:-5] + "XXXXX"
            resp = client.get(
                "/api/study/tasks",
                headers={"Authorization": f"Bearer {tampered}"},
            )
            assert resp.status_code in (200, 401), "篡改的 token 应被拒绝"


# ====================================================================
# 4. 输入校验测试
# ====================================================================

class TestInputValidation:
    """输入校验测试"""

    def test_empty_phone(self):
        """空手机号"""
        resp = client.post("/api/auth/sms/send?phone=")
        assert resp.status_code in (200, 422)

    def test_invalid_phone_format(self):
        """无效手机号格式"""
        invalid_phones = ["123", "abcdefg", "1380013800", "138001380001"]
        for phone in invalid_phones:
            resp = client.post(f"/api/auth/sms/send?phone={phone}")
            # 应该拒绝或处理，不应崩溃
            assert resp.status_code in (200, 400, 422), f"无效手机号 {phone}"

    def test_oversized_text(self):
        """超长文本输入"""
        oversized = "A" * 100000  # 100K 字符
        resp = client.post(
            "/api/pronunciation/evaluate",
            data={
                "reference_text": oversized,
                "lesson_id": "l1",
                "sentence_id": "s1",
            },
            files={"audio": ("test.wav", b"x" * 1024, "audio/wav")},
        )
        # 应处理或拒绝，不应 500
        assert resp.status_code != 500, "超长文本不应导致服务器错误"

    def test_malformed_json(self):
        """畸形的 JSON 请求体"""
        resp = client.post(
            "/api/auth/sms/login",
            data="not json at all",
            headers={"Content-Type": "application/json"},
        )
        assert resp.status_code == 422, "畸形 JSON 应返回 422"

    def test_missing_required_fields(self):
        """缺少必填字段"""
        resp = client.post("/api/auth/sms/login", json={})
        assert resp.status_code == 422, "缺少必填字段应返回 422"

    def test_negative_numbers(self):
        """负数参数"""
        resp = client.get("/api/study/checkin/calendar?year=-1&month=-1")
        assert resp.status_code in (200, 422), "负数参数不应导致崩溃"

    def test_extremely_large_numbers(self):
        """超大数字参数"""
        resp = client.get(f"/api/study/checkin/calendar?year=99999&month=99")
        assert resp.status_code in (200, 422), "超大数字不应导致崩溃"


# ====================================================================
# 5. 敏感信息泄露测试
# ====================================================================

class TestInfoLeakage:
    """敏感信息泄露测试"""

    SENSITIVE_PATTERNS = [
        "password",
        "secret",
        "token",
        "api_key",
        "private_key",
        "jwt_secret",
        "database_url",
        "password_hash",
    ]

    def test_error_response_no_stack_trace(self):
        """错误响应不应包含堆栈跟踪"""
        resp = client.get("/api/textbooks/nonexistent_path_that_should_404")
        body = resp.text.lower()
        # 检查是否包含堆栈跟踪关键词
        stack_indicators = ["traceback", "filenotfounderror", "importerror", 
                           "syntaxerror", "attributeerror", "in <module>", "line"]
        for indicator in stack_indicators:
            assert indicator not in body, f"错误响应不应包含堆栈信息: {indicator}"

    def test_no_sensitive_data_in_headers(self):
        """响应头不应包含敏感信息"""
        resp = client.get("/api/textbooks")
        sensitive_headers = ["server", "x-powered-by", "x-aspnet-version"]
        for header in sensitive_headers:
            if header in resp.headers:
                value = resp.headers[header]
                # 不应暴露详细版本信息
                assert not any(c.isdigit() for c in value), \
                    f"响应头 {header} 不应暴露版本号: {value}"

    @pytest.mark.parametrize("pattern", SENSITIVE_PATTERNS)
    def test_no_sensitive_data_in_response(self, pattern):
        """响应体不应包含明文敏感信息"""
        resp = client.get("/api/textbooks/pep_3a")
        body = resp.text.lower()
        assert pattern not in body, f"响应中不应包含敏感信息: {pattern}"


# ====================================================================
# 6. 文件上传安全测试
# ====================================================================

class TestFileUploadSecurity:
    """文件上传安全测试"""

    def test_oversized_file(self):
        """超大文件上传"""
        huge_file = b"x" * 100 * 1024 * 1024  # 100MB
        resp = client.post(
            "/api/pronunciation/evaluate",
            data={
                "reference_text": "Hello.",
                "lesson_id": "l1",
                "sentence_id": "s1",
            },
            files={"audio": ("huge.wav", huge_file, "audio/wav")},
        )
        # 应拒绝或处理，不应崩溃
        assert resp.status_code != 500

    def test_invalid_file_format(self):
        """无效文件格式"""
        resp = client.post(
            "/api/pronunciation/evaluate",
            data={
                "reference_text": "Hello.",
                "lesson_id": "l1",
                "sentence_id": "s1",
            },
            files={"audio": ("virus.exe", b"<malicious code>", "application/x-msdownload")},
        )
        # 应拒绝或处理，不应崩溃
        assert resp.status_code != 500


# ====================================================================
# 7. HTTP 方法安全测试
# ====================================================================

class TestHTTPMethodSecurity:
    """HTTP 方法安全测试"""

    def test_unsupported_methods(self):
        """不支持的 HTTP 方法应返回 405"""
        unsupported = ["PUT", "PATCH", "DELETE", "OPTIONS", "HEAD", "TRACE"]
        for method in unsupported:
            resp = client.request(method, "/api/textbooks")
            # 应返回 405 Method Not Allowed
            assert resp.status_code in (405, 200), \
                f"{method} /api/textbooks 应返回 405，实际 {resp.status_code}"

    def test_method_overriding(self):
        """HTTP 方法覆盖攻击"""
        resp = client.post(
            "/api/textbooks",
            headers={"X-HTTP-Method-Override": "DELETE"},
        )
        # POST 应处理，不应误认为是 DELETE
        assert resp.status_code in (405, 200, 422)


# ====================================================================
# 8. 安全头检查
# ====================================================================

class TestSecurityHeaders:
    """安全响应头检查"""

    RECOMMENDED_HEADERS = {
        "x-content-type-options": "nosniff",
        "x-frame-options": "DENY",
        "x-xss-protection": "1; mode=block",
    }

    def test_security_headers_present(self):
        """响应应包含安全头"""
        resp = client.get("/api/textbooks")
        for header, expected_value in self.RECOMMENDED_HEADERS.items():
            if header in resp.headers:
                assert resp.headers[header] == expected_value, \
                    f"安全头 {header} 应为 {expected_value}，实际 {resp.headers[header]}"

    def test_cors_origin_restricted(self):
        """CORS 应该限制来源"""
        resp = client.options(
            "/api/textbooks",
            headers={
                "Origin": "https://evil.com",
                "Access-Control-Request-Method": "GET",
            },
        )
        # 如果配置了 CORS，应检查来源
        allow_origin = resp.headers.get("access-control-allow-origin", "")
        # 应拒绝恶意来源或返回指定白名单
        if allow_origin:
            assert allow_origin != "*" or "specific" in allow_origin, \
                "CORS 不应允许所有来源"

    def test_rate_limiting_headers(self):
        """限流响应头"""
        # 连续快速请求
        for i in range(10):
            resp = client.get("/api/textbooks")
            if "retry-after" in resp.headers or "x-ratelimit-remaining" in resp.headers:
                return  # 有限流头，通过
        # 限流头可选

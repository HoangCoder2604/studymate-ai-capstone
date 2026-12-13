"""Unit and integration tests for StudyMate Gemini AI endpoints."""
from __future__ import annotations

import json
import sys
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import MagicMock

import pytest
from fastapi.testclient import TestClient
from google.genai import errors as genai_errors

BACKEND_DIR = Path(__file__).resolve().parent
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

import ai_routes  # noqa: E402
import note_images  # noqa: E402


def _parse_sse_events(body: str) -> list[dict]:
    events: list[dict] = []
    for block in body.strip().split("\n\n"):
        if not block.strip():
            continue
        assert block.startswith("data: "), f"Unexpected SSE frame: {block!r}"
        events.append(json.loads(block[len("data: ") :]))
    return events


def _sample_questions(count: int) -> list[dict]:
    return [
        {
            "id": f"q{i}",
            "text": f"Câu hỏi số {i} về vòng lặp Python?",
            "options": [
                f"Đáp án A.{i}",
                f"Đáp án B.{i}",
                f"Đáp án C.{i}",
                f"Đáp án D.{i}",
            ],
            "correctIndex": (i - 1) % 4,
            "explanation": f"Giải thích chi tiết cho câu {i}.",
        }
        for i in range(1, count + 1)
    ]


@pytest.fixture()
def client(monkeypatch: pytest.MonkeyPatch):
    monkeypatch.setenv("FIREBASE_PROJECT_ID", "studymate-ai-261209")
    monkeypatch.delenv("FIREBASE_AUTH_EMULATOR_HOST", raising=False)
    monkeypatch.delenv("FIRESTORE_EMULATOR_HOST", raising=False)

    mock_genai = MagicMock()
    mock_genai.__enter__.return_value = mock_genai
    note_images.app.dependency_overrides[note_images.account] = lambda: (
        "uid-test-1",
        "token-test-1",
    )
    note_images.app.dependency_overrides[ai_routes.get_genai_client] = (
        lambda: (lambda: mock_genai)
    )
    try:
        with TestClient(note_images.app) as test_client:
            yield test_client, mock_genai
    finally:
        note_images.app.dependency_overrides.clear()


@pytest.mark.parametrize(
    ("path", "payload"),
    [
        ("/v1/ai/quiz/stream", {"note_title": "A", "note_content": "B"}),
        ("/v1/ai/summary", {"note_title": "A", "note_content": "B"}),
        ("/v1/ai/chat", {"message": "Xin chào"}),
    ],
)
def test_ai_endpoints_require_bearer_token(
    monkeypatch: pytest.MonkeyPatch,
    path: str,
    payload: dict,
):
    monkeypatch.setenv("FIREBASE_PROJECT_ID", "studymate-ai-261209")
    note_images.app.dependency_overrides.clear()
    with TestClient(note_images.app) as raw_client:
        response = raw_client.post(path, json=payload)
    assert response.status_code == 401


def test_ai_endpoint_rejects_invalid_firebase_token(monkeypatch: pytest.MonkeyPatch):
    monkeypatch.setenv("FIREBASE_PROJECT_ID", "studymate-ai-261209")
    monkeypatch.delenv("FIREBASE_AUTH_EMULATOR_HOST", raising=False)
    monkeypatch.setattr(
        note_images.id_token,
        "verify_firebase_token",
        MagicMock(side_effect=ValueError("Bad token")),
    )
    note_images.app.dependency_overrides.clear()
    with TestClient(note_images.app) as raw_client:
        response = raw_client.post(
            "/v1/ai/chat",
            headers={"Authorization": "Bearer invalid-token"},
            json={"message": "Giải thích while"},
        )
    assert response.status_code == 401


def test_ai_endpoint_accepts_verified_firebase_token(monkeypatch: pytest.MonkeyPatch):
    monkeypatch.setenv("FIREBASE_PROJECT_ID", "studymate-ai-261209")
    monkeypatch.delenv("FIREBASE_AUTH_EMULATOR_HOST", raising=False)
    monkeypatch.setattr(
        note_images.id_token,
        "verify_firebase_token",
        MagicMock(
            return_value={
                "iss": "https://securetoken.google.com/studymate-ai-261209",
                "sub": "student-42",
            }
        ),
    )
    mock_genai = MagicMock()
    mock_genai.__enter__.return_value = mock_genai
    mock_genai.models.generate_content.return_value = SimpleNamespace(
        text="Vòng lặp while chạy khi điều kiện đúng."
    )
    note_images.app.dependency_overrides.clear()
    note_images.app.dependency_overrides[ai_routes.get_genai_client] = (
        lambda: (lambda: mock_genai)
    )
    try:
        with TestClient(note_images.app) as raw_client:
            response = raw_client.post(
                "/v1/ai/chat",
                headers={"Authorization": "Bearer valid-token"},
                json={"message": "while là gì?"},
            )
    finally:
        note_images.app.dependency_overrides.clear()

    assert response.status_code == 200
    assert response.json() == {"reply": "Vòng lặp while chạy khi điều kiện đúng."}


def test_quiz_stream_validation_errors(client):
    test_client, _ = client

    res_empty = test_client.post(
        "/v1/ai/quiz/stream",
        json={"note_title": "   ", "note_content": "Nội dung hợp lệ"},
    )
    assert res_empty.status_code == 400

    res_too_long = test_client.post(
        "/v1/ai/quiz/stream",
        json={"note_title": "Python", "note_content": "a" * 15_001},
    )
    assert res_too_long.status_code == 400

    res_bad_count = test_client.post(
        "/v1/ai/quiz/stream",
        json={"note_title": "Python", "note_content": "Vòng lặp", "count": 4},
    )
    assert res_bad_count.status_code == 400

    res_bad_diff = test_client.post(
        "/v1/ai/quiz/stream",
        json={
            "note_title": "Python",
            "note_content": "Vòng lặp",
            "count": 5,
            "difficulty": "impossible",
        },
    )
    assert res_bad_diff.status_code == 400


def test_quiz_stream_sse_success_and_flutter_schema(client):
    test_client, mock_genai = client
    questions = _sample_questions(5)
    mock_genai.models.generate_content.return_value = SimpleNamespace(
        text=json.dumps({"questions": questions}, ensure_ascii=False)
    )

    response = test_client.post(
        "/v1/ai/quiz/stream",
        json={
            "note_title": "Vòng lặp và câu điều kiện",
            "note_content": "Vòng lặp for duyệt qua iterable; while lặp theo điều kiện.",
            "key_takeaway": "Dùng for khi biết trước số lần lặp.",
            "subject_name": "Lập trình Python",
            "count": 5,
            "difficulty": "medium",
        },
    )

    assert response.status_code == 200
    assert response.headers["content-type"].startswith("text/event-stream")
    assert response.headers["cache-control"] == "no-cache"
    assert response.headers["x-accel-buffering"] == "no"

    events = _parse_sse_events(response.text)
    assert len(events) >= 4
    assert all(event["type"] == "log" for event in events[:-1])
    result_event = events[-1]
    assert result_event["type"] == "result"
    assert len(result_event["questions"]) == 5

    for item in result_event["questions"]:
        assert set(item.keys()) == {"id", "text", "options", "correctIndex", "explanation"}
        assert isinstance(item["id"], str) and item["id"]
        assert isinstance(item["text"], str) and item["text"]
        assert isinstance(item["options"], list) and len(item["options"]) == 4
        assert isinstance(item["correctIndex"], int) and 0 <= item["correctIndex"] <= 3
        assert isinstance(item["explanation"], str) and item["explanation"]

    call_kwargs = mock_genai.models.generate_content.call_args.kwargs
    assert call_kwargs["model"] == "gemini-3.5-flash-lite"
    assert call_kwargs["config"].response_mime_type == "application/json"
    assert call_kwargs["config"].response_schema is ai_routes.QuizGenerationSchema
    assert any(
        "gemini-3.5-flash-lite" in event.get("message", "")
        for event in events
        if event["type"] == "log"
    )


def test_quiz_stream_emits_error_event_on_gemini_failure(client):
    test_client, mock_genai = client
    mock_genai.models.generate_content.side_effect = genai_errors.APIError(
        503, {"error": {"message": "Upstream busy"}}, None
    )

    response = test_client.post(
        "/v1/ai/quiz/stream",
        json={
            "note_title": "Python",
            "note_content": "List và Tuple",
            "count": 5,
            "difficulty": "Dễ",
        },
    )

    assert response.status_code == 200
    events = _parse_sse_events(response.text)
    assert events[-1]["type"] == "error"
    assert events[-1]["message"] == "Gemini API error (503): Upstream busy"


def test_quiz_stream_emits_error_event_on_invalid_ai_json(client):
    test_client, mock_genai = client
    mock_genai.models.generate_content.return_value = SimpleNamespace(
        text='{"questions": [{"id": "q1"}]}'
    )

    response = test_client.post(
        "/v1/ai/quiz/stream",
        json={
            "note_title": "Python",
            "note_content": "List và Tuple",
            "count": 5,
            "difficulty": "Khó",
        },
    )

    assert response.status_code == 200
    events = _parse_sse_events(response.text)
    assert events[-1]["type"] == "error"


def test_summary_success_and_errors(client):
    test_client, mock_genai = client

    bad_req = test_client.post(
        "/v1/ai/summary",
        json={"note_title": "Python", "note_content": ""},
    )
    assert bad_req.status_code == 400

    mock_genai.models.generate_content.return_value = SimpleNamespace(
        text=json.dumps(
            {
                "summary": "Tóm tắt ngắn gọn về List và Tuple trong Python.",
                "bullet_points": [
                    "List dùng [] và có thể thay đổi (mutable).",
                    "Tuple dùng () và bất biến (immutable).",
                ],
            },
            ensure_ascii=False,
        )
    )
    ok_res = test_client.post(
        "/v1/ai/summary",
        json={
            "note_title": "List và Tuple",
            "note_content": "List mutable, Tuple immutable.",
        },
    )
    assert ok_res.status_code == 200
    assert ok_res.json() == {
        "summary": "Tóm tắt ngắn gọn về List và Tuple trong Python.",
        "bullet_points": [
            "List dùng [] và có thể thay đổi (mutable).",
            "Tuple dùng () và bất biến (immutable).",
        ],
    }

    mock_genai.models.generate_content.side_effect = TimeoutError("Timed out")
    timeout_res = test_client.post(
        "/v1/ai/summary",
        json={"note_title": "List", "note_content": "List mutable"},
    )
    assert timeout_res.status_code == 504

    if ai_routes.httpx2 is not None:
        mock_genai.models.generate_content.side_effect = ai_routes.httpx2.ReadTimeout(
            "Upstream read timeout"
        )
        httpx2_timeout_res = test_client.post(
            "/v1/ai/summary",
            json={"note_title": "List", "note_content": "List mutable"},
        )
        assert httpx2_timeout_res.status_code == 504


def test_chat_success_validation_and_gemini_error(client):
    test_client, mock_genai = client

    empty_res = test_client.post("/v1/ai/chat", json={"message": "   "})
    assert empty_res.status_code == 400

    mock_genai.models.generate_content.return_value = SimpleNamespace(
        text="Tuple bất biến nên tiết kiệm bộ nhớ hơn List."
    )
    ok_res = test_client.post(
        "/v1/ai/chat",
        json={
            "message": "Khi nào nên dùng Tuple?",
            "note_context": "List = mutable []; Tuple = immutable ().",
            "history": [
                {"role": "ai", "text": "Xin chào! Mình có thể giúp gì?"},
                {"role": "user", "text": "Mình đang học Python"},
            ],
        },
    )
    assert ok_res.status_code == 200
    assert ok_res.json() == {"reply": "Tuple bất biến nên tiết kiệm bộ nhớ hơn List."}
    call_kwargs = mock_genai.models.generate_content.call_args.kwargs
    contents_sent = call_kwargs["contents"]
    assert len(contents_sent) == 1
    assert contents_sent[0].role == "user"
    assert "Mình đang học Python" in contents_sent[0].parts[0].text
    assert "Khi nào nên dùng Tuple?" in contents_sent[0].parts[0].text
    assert "List = mutable []" in call_kwargs["config"].system_instruction

    mock_genai.models.generate_content.side_effect = genai_errors.APIError(
        500, {"error": {"message": "Internal error"}}, None
    )
    err_res = test_client.post("/v1/ai/chat", json={"message": "Hỏi lại"})
    assert err_res.status_code == 502
    assert err_res.json()["detail"] == "Gemini API error (500): Internal error"


def test_chat_history_normalization_merges_and_strips_leading_model(client):
    test_client, mock_genai = client
    mock_genai.models.generate_content.return_value = SimpleNamespace(
        text="Đã hiểu toàn bộ ngữ cảnh."
    )

    res = test_client.post(
        "/v1/ai/chat",
        json={
            "message": "Câu 4",
            "history": [
                {"role": "ai", "text": "Lời chào mặc định"},
                {"role": "model", "text": "Lời chào thứ 2"},
                {"role": "user", "text": "Câu 1"},
                {"role": "user", "text": "Câu 2"},
                {"role": "ai", "text": "Trả lời 1"},
                {"role": "assistant", "text": "Trả lời 2"},
                {"role": "user", "text": "Câu 3"},
            ],
        },
    )

    assert res.status_code == 200
    contents_sent = mock_genai.models.generate_content.call_args.kwargs["contents"]
    assert [(c.role, c.parts[0].text) for c in contents_sent] == [
        ("user", "Câu 1\n\nCâu 2"),
        ("model", "Trả lời 1\n\nTrả lời 2"),
        ("user", "Câu 3\n\nCâu 4"),
    ]


@pytest.mark.parametrize("error_code", [503, 429])
def test_model_fallback_on_503_and_429(
    client,
    monkeypatch: pytest.MonkeyPatch,
    error_code: int,
):
    sleep_calls: list[float] = []
    monkeypatch.setattr(ai_routes.time, "sleep", sleep_calls.append)
    assert ai_routes.GEMINI_MODELS == ("gemini-3.5-flash-lite", "gemini-3.5-flash-lite")

    test_client, mock_genai = client
    mock_genai.models.generate_content.side_effect = [
        genai_errors.APIError(error_code, {"error": {"message": "Busy"}}, None),
        SimpleNamespace(text="Phản hồi sau khi thử lại."),
    ]

    res = test_client.post("/v1/ai/chat", json={"message": "Thử retry"})

    assert res.status_code == 200
    assert res.json() == {"reply": "Phản hồi sau khi thử lại."}
    assert sleep_calls == [1.5]
    called_models = [
        call.kwargs["model"] for call in mock_genai.models.generate_content.call_args_list
    ]
    assert called_models == ["gemini-3.5-flash-lite", "gemini-3.5-flash-lite"]


def test_genai_client_stays_open_during_generate_content(
    monkeypatch: pytest.MonkeyPatch,
):
    monkeypatch.setenv("FIREBASE_PROJECT_ID", "studymate-ai-261209")
    monkeypatch.setenv("GEMINI_API_KEY", "test-gemini-key")

    events_order: list[str] = []

    class SpyClient:
        def __init__(self, **kwargs):
            events_order.append("init")
            self.closed = False
            self.models = self

        def __enter__(self):
            events_order.append("enter")
            return self

        def generate_content(self, **kwargs):
            assert not self.closed
            events_order.append("generate")
            return SimpleNamespace(text="Trả lời hợp lệ")

        def __exit__(self, *args):
            self.closed = True
            events_order.append("exit")

    monkeypatch.setattr(ai_routes.genai, "Client", SpyClient)
    note_images.app.dependency_overrides[note_images.account] = lambda: (
        "uid-test-1",
        "token-test-1",
    )
    note_images.app.dependency_overrides.pop(ai_routes.get_genai_client, None)
    try:
        with TestClient(note_images.app) as raw_client:
            res = raw_client.post("/v1/ai/chat", json={"message": "Kiểm tra client"})
    finally:
        note_images.app.dependency_overrides.clear()

    assert res.status_code == 200
    assert res.json() == {"reply": "Trả lời hợp lệ"}
    assert events_order == ["init", "enter", "generate", "exit"]


def test_missing_gemini_api_key_returns_503(monkeypatch: pytest.MonkeyPatch):
    monkeypatch.setenv("FIREBASE_PROJECT_ID", "studymate-ai-261209")
    monkeypatch.delenv("GEMINI_API_KEY", raising=False)
    note_images.app.dependency_overrides[note_images.account] = lambda: (
        "uid-test-1",
        "token-test-1",
    )
    note_images.app.dependency_overrides.pop(ai_routes.get_genai_client, None)
    try:
        with TestClient(note_images.app) as test_client:
            res = test_client.post("/v1/ai/chat", json={"message": "Xin chào"})
    finally:
        note_images.app.dependency_overrides.clear()

    assert res.status_code == 503


def test_cors_allows_localhost_and_127_preflight():
    with TestClient(note_images.app) as raw_client:
        for origin in ("http://localhost:54321", "http://127.0.0.1:8080"):
            res = raw_client.options(
                "/v1/ai/chat",
                headers={
                    "Origin": origin,
                    "Access-Control-Request-Method": "POST",
                    "Access-Control-Request-Headers": "Authorization, Content-Type",
                },
            )
            assert res.status_code == 200
            assert res.headers.get("access-control-allow-origin") == origin
            allowed_headers = res.headers.get("access-control-allow-headers", "").lower()
            assert "authorization" in allowed_headers
            assert "content-type" in allowed_headers


def test_clean_plain_text_strips_markdown_and_preserves_vietnamese():
    raw = (
        "### **Khái niệm vòng lặp**\n"
        "* Dùng `while` khi __chưa biết trước__ số lần lặp.\n"
        "* Lưu ý *điều kiện dừng* và phép tính 2 * 3 = 6.\n"
    )
    cleaned = ai_routes._clean_plain_text(raw)
    assert "**" not in cleaned
    assert "__" not in cleaned
    assert "`" not in cleaned
    assert "#" not in cleaned
    assert cleaned == (
        "Khái niệm vòng lặp\n"
        "- Dùng while khi chưa biết trước số lần lặp.\n"
        "- Lưu ý điều kiện dừng và phép tính 2 * 3 = 6."
    )


def test_chat_and_summary_return_clean_plain_text(client):
    test_client, mock_genai = client

    mock_genai.models.generate_content.return_value = SimpleNamespace(
        text="## **Giải thích nhanh**\n* **Bước 1:** Khởi tạo `i = 0`.\n* *Bước 2:* Kiểm tra điều kiện."
    )
    chat_res = test_client.post("/v1/ai/chat", json={"message": "Giải thích vòng lặp"})
    assert chat_res.status_code == 200
    reply = chat_res.json()["reply"]
    assert "**" not in reply
    assert reply == "Giải thích nhanh\n- Bước 1: Khởi tạo i = 0.\n- Bước 2: Kiểm tra điều kiện."

    sys_instruction = mock_genai.models.generate_content.call_args.kwargs["config"].system_instruction
    assert "không sử dụng cú pháp Markdown" in sys_instruction

    mock_genai.models.generate_content.return_value = SimpleNamespace(
        text=json.dumps(
            {
                "summary": "**Python** hỗ trợ hai vòng lặp __chính__.",
                "bullet_points": [
                    "* Dùng `for` để duyệt tuần tự.",
                    "**while** lặp theo điều kiện đúng.",
                ],
            },
            ensure_ascii=False,
        )
    )
    sum_res = test_client.post(
        "/v1/ai/summary",
        json={"note_title": "Vòng lặp", "note_content": "for và while trong Python"},
    )
    assert sum_res.status_code == 200
    assert sum_res.json() == {
        "summary": "Python hỗ trợ hai vòng lặp chính.",
        "bullet_points": [
            "- Dùng for để duyệt tuần tự.",
            "while lặp theo điều kiện đúng.",
        ],
    }


def test_chat_strips_asterisks_blockquotes_and_plus_bullets(client):
    test_client, mock_genai = client
    mock_genai.models.generate_content.return_value = SimpleNamespace(
        text=(
            "Giải thích về **ảo giác** AI:\n"
            "* **Phản ứng:** kiểm tra nguồn tin.\n"
            "+ Xác minh lại *\"trích dẫn\"* và _thuật ngữ_ trước khi dùng.\n"
            "***Lưu ý thêm:** đọc kỹ ngữ cảnh.\n"
            "> trích dẫn mẫu trong tài liệu"
        )
    )

    res = test_client.post("/v1/ai/chat", json={"message": "Ảo giác AI là gì?"})

    assert res.status_code == 200
    reply = res.json()["reply"]
    assert "*" not in reply
    assert ">" not in reply
    assert reply == (
        "Giải thích về ảo giác AI:\n"
        "- Phản ứng: kiểm tra nguồn tin.\n"
        "- Xác minh lại \"trích dẫn\" và thuật ngữ trước khi dùng.\n"
        "Lưu ý thêm: đọc kỹ ngữ cảnh.\n"
        "trích dẫn mẫu trong tài liệu"
    )

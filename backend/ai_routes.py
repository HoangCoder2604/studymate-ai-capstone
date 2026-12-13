"""Gemini AI endpoints for StudyMate."""
from __future__ import annotations

import json
import os
import re
import time
from collections.abc import AsyncIterator, Callable
from typing import Any

import httpx
from fastapi import APIRouter, Depends, HTTPException
from fastapi.responses import StreamingResponse
from google import genai
from google.genai import errors as genai_errors
from google.genai import types as genai_types
from pydantic import BaseModel, Field, ValidationError
from starlette.concurrency import run_in_threadpool

try:
    import httpx2
except ImportError:  # pragma: no cover - optional internal dep of google-genai
    httpx2 = None  # type: ignore[assignment]

GEMINI_MODEL = "gemini-3.5-flash-lite"
GEMINI_MODELS = (GEMINI_MODEL, GEMINI_MODEL)
GEMINI_RETRY_DELAY_SECONDS = 1.5
GEMINI_TIMEOUT_MS = 45_000
MAX_NOTE_TITLE_CHARS = 300
MAX_NOTE_CONTENT_CHARS = 15_000
MAX_SHORT_TEXT_CHARS = 500
MAX_CHAT_MESSAGE_CHARS = 4_000
MAX_CHAT_HISTORY_ITEMS = 20

DIFFICULTY_LABELS = {
    "easy": "Dễ",
    "dễ": "Dễ",
    "de": "Dễ",
    "medium": "Trung bình",
    "trung bình": "Trung bình",
    "trung binh": "Trung bình",
    "hard": "Khó",
    "khó": "Khó",
    "kho": "Khó",
}


class QuizStreamRequest(BaseModel):
    """Request payload for streaming quiz generation."""

    note_title: str
    note_content: str
    key_takeaway: str | None = None
    subject_name: str | None = None
    count: int = 5
    difficulty: str = "Trung bình"


class QuizQuestionSchema(BaseModel):
    """Quiz question schema matching Flutter's QuestionModel JSON format."""

    id: str = Field(description="Mã câu hỏi, ví dụ: q1, q2")
    text: str = Field(description="Nội dung câu hỏi trắc nghiệm bằng tiếng Việt")
    options: list[str] = Field(
        min_length=4,
        max_length=4,
        description="Mảng đúng 4 phương án trả lời A, B, C, D",
    )
    correctIndex: int = Field(
        ge=0,
        le=3,
        description="Chỉ số đáp án đúng trong mảng options (0 đến 3)",
    )
    explanation: str = Field(
        description="Giải thích chi tiết vì sao đáp án đó đúng bằng tiếng Việt",
    )


class QuizGenerationSchema(BaseModel):
    """Structured Gemini output wrapper for quiz generation."""

    questions: list[QuizQuestionSchema]


class SummaryRequest(BaseModel):
    """Request payload for note summarization."""

    note_title: str
    note_content: str


class SummaryResponse(BaseModel):
    """Structured summary output returned to Flutter."""

    summary: str = Field(description="Tóm tắt ngắn gọn nội dung ghi chú bằng tiếng Việt")
    bullet_points: list[str] = Field(
        min_length=1,
        description="Danh sách các ý chính quan trọng nhất bằng tiếng Việt",
    )


class ChatHistoryItem(BaseModel):
    """Single conversation turn from Flutter chat history."""

    role: str
    text: str | None = None
    content: str | None = None


class ChatRequest(BaseModel):
    """Request payload for AI Tutor chat."""

    message: str
    note_context: str | None = None
    history: list[ChatHistoryItem] | None = None


class ChatResponse(BaseModel):
    """Response payload for AI Tutor chat."""

    reply: str


def _require_text(value: str, field_label: str, max_chars: int) -> str:
    cleaned = value.strip()
    if not cleaned:
        raise HTTPException(400, f"{field_label} must not be empty")
    if len(cleaned) > max_chars:
        raise HTTPException(400, f"{field_label} exceeds {max_chars} characters")
    return cleaned


def _optional_text(value: str | None, field_label: str, max_chars: int) -> str | None:
    if value is None:
        return None
    cleaned = value.strip()
    if not cleaned:
        return None
    if len(cleaned) > max_chars:
        raise HTTPException(400, f"{field_label} exceeds {max_chars} characters")
    return cleaned


def _normalize_difficulty(value: str) -> str:
    cleaned = value.strip().lower()
    label = DIFFICULTY_LABELS.get(cleaned)
    if label is None:
        raise HTTPException(
            400,
            "difficulty must be one of: Dễ, Trung bình, Khó, easy, medium, hard",
        )
    return label


def _sse_event(payload: dict[str, Any]) -> str:
    return f"data: {json.dumps(payload, ensure_ascii=False)}\n\n"


def get_gemini_api_key() -> str:
    """Validate and return GEMINI_API_KEY from environment."""
    api_key = os.getenv("GEMINI_API_KEY", "").strip()
    if not api_key:
        raise HTTPException(503, "AI service is not configured")
    return api_key


def get_genai_client(
    api_key: str = Depends(get_gemini_api_key),
) -> Callable[[], genai.Client]:
    """Return a factory creating a fresh Gemini client inside a `with` block."""
    def _create_client() -> genai.Client:
        return genai.Client(
            api_key=api_key,
            http_options=genai_types.HttpOptions(timeout=GEMINI_TIMEOUT_MS),
        )

    return _create_client


def _is_timeout_error(exc: Exception) -> bool:
    if isinstance(exc, (TimeoutError, httpx.TimeoutException)):
        return True
    if httpx2 is not None and isinstance(exc, httpx2.TimeoutException):
        return True
    return isinstance(exc, genai_errors.APIError) and getattr(exc, "code", None) in (408, 504)


def _call_gemini_sync(
    client_provider: Callable[[], genai.Client] | genai.Client,
    contents: str | list[genai_types.Content],
    config: genai_types.GenerateContentConfig,
) -> str:
    client = client_provider() if callable(client_provider) else client_provider
    with client as active_client:
        last_error: Exception | None = None
        for index, model_name in enumerate(GEMINI_MODELS):
            try:
                response = active_client.models.generate_content(
                    model=model_name,
                    contents=contents,
                    config=config,
                )
                text = (getattr(response, "text", None) or "").strip()
                if not text:
                    raise ValueError("Empty response from Gemini")
                return text
            except genai_errors.APIError as exc:
                last_error = exc
                if getattr(exc, "code", None) in (429, 503) and index < len(GEMINI_MODELS) - 1:
                    time.sleep(GEMINI_RETRY_DELAY_SECONDS)
                    continue
                raise
        assert last_error is not None
        raise last_error


async def _run_gemini(
    client_provider: Callable[[], genai.Client] | genai.Client,
    contents: str | list[genai_types.Content],
    config: genai_types.GenerateContentConfig,
) -> str:
    try:
        return await run_in_threadpool(_call_gemini_sync, client_provider, contents, config)
    except Exception as exc:
        if _is_timeout_error(exc):
            raise HTTPException(504, "Gemini API request timed out") from None
        if isinstance(exc, genai_errors.APIError):
            detail = exc.message or exc.status or str(exc)
            raise HTTPException(502, f"Gemini API error ({exc.code}): {detail}") from None
        if isinstance(exc, (httpx.HTTPError, ValueError)) or (
            httpx2 is not None and isinstance(exc, httpx2.HTTPError)
        ):
            raise HTTPException(502, f"Gemini API error: {exc}") from None
        raise HTTPException(502, f"AI service error: {exc}") from None


def _build_quiz_prompt(
    title: str,
    content: str,
    key_takeaway: str | None,
    subject_name: str | None,
    count: int,
    difficulty: str,
) -> str:
    subject_line = f"Môn học: {subject_name}\n" if subject_name else ""
    takeaway_line = f"Ý chính cốt lõi: {key_takeaway}\n" if key_takeaway else ""
    return (
        "Bạn là trợ lý giảng dạy đại học chuyên nghiệp. Hãy tạo bộ câu hỏi trắc nghiệm "
        "bằng tiếng Việt dựa trên ghi chú học tập sau.\n"
        f"{subject_line}"
        f"Tiêu đề ghi chú: {title}\n"
        f"{takeaway_line}"
        f"Số lượng câu hỏi bắt buộc: đúng {count} câu.\n"
        f"Độ khó: {difficulty}.\n\n"
        "Yêu cầu nghiêm ngặt:\n"
        "- Trả về JSON đúng schema với danh sách `questions` gồm đúng "
        f"{count} phần tử.\n"
        "- Mỗi câu có `id` dạng q1, q2, ..., `text` là câu hỏi rõ ràng, `options` gồm đúng "
        "4 phương án khác nhau, `correctIndex` là số nguyên từ 0 đến 3 chỉ vị trí đáp án đúng, "
        "và `explanation` giải thích ngắn gọn, chính xác.\n\n"
        f"Nội dung ghi chú:\n{content}"
    )


def _validate_quiz_payload(raw_json: str, expected_count: int) -> list[dict[str, Any]]:
    parsed = QuizGenerationSchema.model_validate_json(raw_json)
    if not parsed.questions:
        raise ValueError("No questions returned")
    questions: list[dict[str, Any]] = []
    for index, question in enumerate(parsed.questions[:expected_count], start=1):
        text = question.text.strip()
        explanation = question.explanation.strip()
        options = [opt.strip() for opt in question.options]
        if not text or not explanation or len(options) != 4 or any(not opt for opt in options):
            raise ValueError("Invalid question fields")
        questions.append(
            {
                "id": question.id.strip() or f"q{index}",
                "text": text,
                "options": options,
                "correctIndex": question.correctIndex,
                "explanation": explanation,
            }
        )
    if len(questions) != expected_count:
        raise ValueError(f"Expected {expected_count} questions, got {len(questions)}")
    return questions


def _build_summary_prompt(title: str, content: str) -> str:
    return (
        "Bạn là trợ lý học tập thông minh. Hãy tóm tắt ghi chú dưới đây bằng tiếng Việt "
        "ngắn gọn, súc tích, dễ ôn thi.\n"
        f"Tiêu đề: {title}\n\n"
        "Trả về JSON đúng schema gồm `summary` (1 đoạn tóm tắt tổng quan) và "
        "`bullet_points` (3 đến 6 ý chính cốt lõi).\n\n"
        f"Nội dung ghi chú:\n{content}"
    )


def _clean_plain_text(text: str) -> str:
    """Strip leftover Markdown formatting while keeping natural Vietnamese layout."""
    cleaned = re.sub(r"(?m)^\s*[\*_]{3,}\s*$", "", text)
    cleaned = cleaned.replace("**", "").replace("__", "").replace("`", "")
    cleaned = re.sub(r"(?m)^\s*>\s*", "", cleaned)
    cleaned = re.sub(r"(?m)^\s*#{1,6}\s+", "", cleaned)
    cleaned = re.sub(r"(?m)^\s*[\*\+]\s+", "- ", cleaned)
    cleaned = re.sub(r"\*([^*\n]+)\*", r"\1", cleaned)
    cleaned = re.sub(r"(?<!\w)_([^_\n]+)_(?!\w)", r"\1", cleaned)
    # Remove any stray unmatched Markdown asterisks attached to words/punctuation
    # while keeping spaced multiplication operators such as "2 * 3 = 6".
    cleaned = re.sub(r"(?<!\s)\*|\*(?!\s)", "", cleaned)
    cleaned = re.sub(r"\n{3,}", "\n\n", cleaned)
    return cleaned.strip()


def _build_chat_system_instruction(note_context: str | None) -> str:
    base = (
        "Bạn là Gia sư AI StudyMate thân thiện, gần gũi và chuyên nghiệp. Hãy giải đáp "
        "câu hỏi của sinh viên bằng tiếng Việt tự nhiên, chia đoạn ngắn gọn, dùng gạch "
        "đầu dòng '- ' hoặc đánh số '1., 2.' rõ ràng và có ví dụ nếu cần. Tuyệt đối "
        "không sử dụng cú pháp Markdown như **, *, >, #, ` trong câu trả lời."
    )
    if note_context:
        return f"{base}\n\nNgữ cảnh ghi chú liên quan:\n{note_context}"
    return base


def _build_chat_contents(
    message: str,
    history: list[ChatHistoryItem] | None,
) -> list[genai_types.Content]:
    normalized: list[dict[str, str]] = []
    if history:
        for item in history[-MAX_CHAT_HISTORY_ITEMS:]:
            turn_text = (item.text or item.content or "").strip()
            if not turn_text:
                continue
            turn_text = turn_text[:MAX_CHAT_MESSAGE_CHARS]
            raw_role = item.role.strip().lower()
            role = "model" if raw_role in {"ai", "assistant", "model"} else "user"
            # Gemini requires conversations to start with a user turn and alternate roles.
            if not normalized and role == "model":
                continue
            if normalized and normalized[-1]["role"] == role:
                normalized[-1]["text"] = f"{normalized[-1]['text']}\n\n{turn_text}"
            else:
                normalized.append({"role": role, "text": turn_text})

    if normalized and normalized[-1]["role"] == "user":
        normalized[-1]["text"] = f"{normalized[-1]['text']}\n\n{message}"
    else:
        normalized.append({"role": "user", "text": message})

    return [
        genai_types.Content(
            role=turn["role"],
            parts=[genai_types.Part.from_text(text=turn["text"])],
        )
        for turn in normalized
    ]


def create_ai_router(verify_account: Callable[..., Any]) -> APIRouter:
    """Create the authenticated AI router reusing the Firebase auth dependency."""
    router = APIRouter(prefix="/v1/ai", tags=["ai"])

    @router.post("/quiz/stream")
    async def stream_quiz(
        payload: QuizStreamRequest,
        _identity: tuple[str, str] = Depends(verify_account),
        client: genai.Client = Depends(get_genai_client),
    ) -> StreamingResponse:
        title = _require_text(payload.note_title, "note_title", MAX_NOTE_TITLE_CHARS)
        content = _require_text(payload.note_content, "note_content", MAX_NOTE_CONTENT_CHARS)
        key_takeaway = _optional_text(payload.key_takeaway, "key_takeaway", MAX_SHORT_TEXT_CHARS)
        subject_name = _optional_text(payload.subject_name, "subject_name", MAX_SHORT_TEXT_CHARS)
        if not 5 <= payload.count <= 10:
            raise HTTPException(400, "count must be between 5 and 10")
        difficulty = _normalize_difficulty(payload.difficulty)

        prompt = _build_quiz_prompt(
            title=title,
            content=content,
            key_takeaway=key_takeaway,
            subject_name=subject_name,
            count=payload.count,
            difficulty=difficulty,
        )
        config = genai_types.GenerateContentConfig(
            response_mime_type="application/json",
            response_schema=QuizGenerationSchema,
            temperature=0.4,
        )

        async def event_stream() -> AsyncIterator[str]:
            yield _sse_event(
                {"type": "log", "message": "Đã xác thực tài khoản và tiếp nhận nội dung ghi chú..."}
            )
            yield _sse_event(
                {
                    "type": "log",
                    "message": f'Đang trích xuất ngữ cảnh từ "{title}" (Độ khó: {difficulty})...',
                }
            )
            yield _sse_event(
                {
                    "type": "log",
                    "message": f"Đang gọi Gemini ({GEMINI_MODEL}) để sinh {payload.count} câu hỏi...",
                }
            )
            try:
                raw_json = await _run_gemini(client, prompt, config)
                questions = _validate_quiz_payload(raw_json, payload.count)
            except HTTPException as exc:
                yield _sse_event({"type": "error", "message": str(exc.detail)})
                return
            except (ValidationError, json.JSONDecodeError, ValueError):
                yield _sse_event(
                    {
                        "type": "error",
                        "message": "Dữ liệu câu hỏi trả về từ AI không đúng định dạng.",
                    }
                )
                return

            yield _sse_event(
                {
                    "type": "log",
                    "message": f"Hoàn tất {len(questions)} câu hỏi chuẩn JSON Schema!",
                }
            )
            yield _sse_event({"type": "result", "questions": questions})

        return StreamingResponse(
            event_stream(),
            media_type="text/event-stream",
            headers={
                "Cache-Control": "no-cache",
                "X-Accel-Buffering": "no",
            },
        )

    @router.post("/summary", response_model=SummaryResponse)
    async def summarize_note(
        payload: SummaryRequest,
        _identity: tuple[str, str] = Depends(verify_account),
        client: genai.Client = Depends(get_genai_client),
    ) -> SummaryResponse:
        title = _require_text(payload.note_title, "note_title", MAX_NOTE_TITLE_CHARS)
        content = _require_text(payload.note_content, "note_content", MAX_NOTE_CONTENT_CHARS)
        prompt = _build_summary_prompt(title, content)
        config = genai_types.GenerateContentConfig(
            response_mime_type="application/json",
            response_schema=SummaryResponse,
            temperature=0.3,
        )
        raw_json = await _run_gemini(client, prompt, config)
        try:
            parsed = SummaryResponse.model_validate_json(raw_json)
        except (ValidationError, json.JSONDecodeError):
            raise HTTPException(502, "Gemini returned an invalid summary payload") from None

        summary = _clean_plain_text(parsed.summary)
        bullets = [
            cleaned_point
            for point in parsed.bullet_points
            if (cleaned_point := _clean_plain_text(point))
        ]
        if not summary or not bullets:
            raise HTTPException(502, "Gemini returned an empty summary")
        return SummaryResponse(summary=summary, bullet_points=bullets)

    @router.post("/chat", response_model=ChatResponse)
    async def tutor_chat(
        payload: ChatRequest,
        _identity: tuple[str, str] = Depends(verify_account),
        client: genai.Client = Depends(get_genai_client),
    ) -> ChatResponse:
        message = _require_text(payload.message, "message", MAX_CHAT_MESSAGE_CHARS)
        note_context = _optional_text(
            payload.note_context, "note_context", MAX_NOTE_CONTENT_CHARS
        )
        contents = _build_chat_contents(message, payload.history)
        config = genai_types.GenerateContentConfig(
            system_instruction=_build_chat_system_instruction(note_context),
            temperature=0.5,
        )
        raw_reply = await _run_gemini(client, contents, config)
        reply = _clean_plain_text(raw_reply)
        return ChatResponse(reply=reply)

    return router

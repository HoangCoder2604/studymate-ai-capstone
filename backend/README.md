# StudyMate Backend API (Ảnh ghi chú & Gemini AI)

Dịch vụ FastAPI thống nhất của StudyMate gồm hai nhóm chức năng:
1. **Cổng ảnh ghi chú (`note_images.py`)**: Xác minh Firebase ID token, kiểm tra quyền sở hữu ghi chú trên Firestore và tải lên/trả về ảnh `authenticated` trên Cloudinary (`studymate/notes`).
2. **Dịch vụ AI (`ai_routes.py`)**: Tích hợp Google Gemini (`gemini-3.5-flash-lite` qua `google-genai`) để tạo câu hỏi trắc nghiệm (SSE Streaming), tóm tắt ghi chú và Gia sư AI Chat. Mọi endpoint AI đều bắt buộc xác thực `Authorization: Bearer <Firebase ID Token>`.

## Cấu hình & Cài đặt cục bộ

1. Mở **Settings → API Keys** trong Cloudinary Console để lấy **Cloud Name**, **API Key**, **API Secret** (nếu dùng tính năng ảnh ghi chú).
2. Lấy **Gemini API Key** từ Google AI Studio (`https://aistudio.google.com/apikey`).
3. Sao chép `backend/.env.example` thành `backend/.env` (tệp `backend/.env` đã được Git bỏ qua, tuyệt đối không commit key lên repo):
   ```sh
   cp backend/.env.example backend/.env
   ```
   Điền đầy đủ `FIREBASE_PROJECT_ID=studymate-ai-261209`, `GEMINI_API_KEY=...` và các biến Cloudinary (`CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`). Cấu hình `ATTACHMENT_WEB_ORIGIN` bằng origin của bản Web nếu chạy Flutter Web.
4. Từ thư mục gốc dự án, cài đặt các gói Python:
   ```sh
   python -m pip install -r backend/requirements.txt
   ```
5. Chạy server FastAPI cục bộ bằng `uvicorn`:
   ```sh
   python -m uvicorn note_images:app --app-dir backend --host 127.0.0.1 --port 8787 --env-file backend/.env
   ```
   Nếu máy chủ (như Render) cấp biến môi trường trực tiếp, bỏ tham số `--env-file`.
6. Chạy unit/integration test cho module AI:
   ```sh
   python -m pytest backend/test_ai.py -v
   ```

## Dịch vụ Render của StudyMate

Dịch vụ `studymate-note-images` chạy trên Render Free tại Singapore (`render.yaml`). Kiểm tra trạng thái qua `https://studymate-note-images.onrender.com/healthz`. Render có thể mất khoảng một phút để khởi động lại dịch vụ sau khi không có truy cập. App tiếp tục thử tải ảnh từ hàng đợi khi dịch vụ sẵn sàng.

Trong Render Dashboard → **Environment**, khai báo biến bí mật `GEMINI_API_KEY` (đã định nghĩa `sync: false` trong `render.yaml`).

Build APK từ thư mục gốc dự án với cấu hình URL của nhóm:

```sh
flutter build apk --release --dart-define-from-file=config/production.json
```

## Thử cục bộ với Firebase Emulator

Chạy Firebase Auth và Firestore Emulator với project ID `demo-studymate`. Đặt `FIREBASE_PROJECT_ID=demo-studymate`, `FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099`, `FIRESTORE_EMULATOR_HOST=127.0.0.1:8080`, `GEMINI_API_KEY=...` và `ATTACHMENT_TEST_DIR` vào một thư mục dữ liệu tạm. Chạy backend trên `127.0.0.1` và build debug với `FIREBASE_EMULATOR_HOST` cùng `NOTE_IMAGE_API_URL`.

---

## Đặc tả API AI (`/v1/ai/*`)

Tất cả endpoint dưới đây đều yêu cầu header:
```http
Authorization: Bearer <Firebase ID Token>
Content-Type: application/json
```
- Thiếu hoặc token không hợp lệ → `401 Unauthorized`
- Input rỗng / vượt quá giới hạn (`note_content` tối đa `15.000` ký tự, `count` ngoài `5..10`, `difficulty` không hợp lệ) → `400 Bad Request`
- Chưa cấu hình `GEMINI_API_KEY` → `503 Service Unavailable`
- Lỗi từ Gemini API → `502 Bad Gateway`; Quá thời gian chờ (timeout) → `504 Gateway Timeout`

### 1. `POST /v1/ai/quiz/stream` (SSE Streaming)

Sinh bộ câu hỏi trắc nghiệm tiếng Việt khớp với `QuestionModel` phía Flutter và phát tiến trình qua `text/event-stream` (`Cache-Control: no-cache`, `X-Accel-Buffering: no`).

**Request JSON:**
```json
{
  "note_title": "Vòng lặp và câu điều kiện",
  "note_content": "Vòng lặp for dùng để duyệt qua iterable...",
  "key_takeaway": "Dùng for khi biết trước số lần lặp.",
  "subject_name": "Lập trình Python",
  "count": 5,
  "difficulty": "Trung bình"
}
```
- `difficulty` chấp nhận: `"Dễ"`, `"Trung bình"`, `"Khó"`, `"easy"`, `"medium"`, `"hard"`.
- `count`: số nguyên từ `5` đến `10`.

**Response SSE (`data: <json>\n\n`):**
1. Các event tiến trình:
   ```json
   {"type": "log", "message": "Đang gọi Gemini (gemini-3.5-flash-lite) để sinh 5 câu hỏi..."}
   ```
2. Event kết quả cuối cùng (khớp schema `questionsJson` trong `StudyRepository` & `study_sync_import.dart`):
   ```json
   {
     "type": "result",
     "questions": [
       {
         "id": "q1",
         "text": "Nội dung câu hỏi...",
         "options": ["Phương án A", "Phương án B", "Phương án C", "Phương án D"],
         "correctIndex": 0,
         "explanation": "Giải thích chi tiết..."
       }
     ]
   }
   ```
3. Event lỗi (nếu Gemini lỗi/timeout trong lúc stream):
   ```json
   {"type": "error", "message": "Gemini API request failed"}
   ```

### 2. `POST /v1/ai/summary`

Tóm tắt ghi chú học tập bằng tiếng Việt.

**Request JSON:**
```json
{
  "note_title": "List và Tuple trong Python",
  "note_content": "List là cấu trúc dữ liệu mutable..."
}
```

**Response JSON (`200 OK`):**
```json
{
  "summary": "Đoạn tóm tắt ngắn gọn nội dung ghi chú...",
  "bullet_points": [
    "Ý chính 1",
    "Ý chính 2"
  ]
}
```

### 3. `POST /v1/ai/chat`

Gia sư AI giải đáp thắc mắc của sinh viên theo ngữ cảnh ghi chú và lịch sử hội thoại.

**Request JSON:**
```json
{
  "message": "Khi nào nên dùng Tuple thay cho List?",
  "note_context": "List = mutable []; Tuple = immutable ().",
  "history": [
    {"role": "ai", "text": "Xin chào! Mình có thể giúp gì?"},
    {"role": "user", "text": "Mình đang ôn phần Python"}
  ]
}
```

**Response JSON (`200 OK`):**
```json
{
  "reply": "Bạn nên dùng Tuple khi dữ liệu cố định không cần chỉnh sửa..."
}
```

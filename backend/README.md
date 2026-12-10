# API ảnh ghi chú StudyMate

API xác minh Firebase ID token, rồi kiểm tra ghi chú theo UID của người đăng nhập. Tệp ảnh được tải lên Cloudinary dưới dạng `authenticated` trong thư mục `studymate/notes`. API trả dữ liệu ảnh sau khi xác minh quyền xem. Firestore lưu mã ảnh và ghi chú liên quan.

## Cấu hình thật

1. Mở **Settings → API Keys** trong Cloudinary Console. Lấy **Cloud Name**, **API Key** và **API Secret** từ cùng một môi trường Cloudinary đang dùng chế độ Dynamic folders.
2. Sao chép `backend/.env.example` thành `backend/.env` hoặc khai báo các giá trị tương ứng trong phần Secrets của máy chủ. Điền `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY` và `CLOUDINARY_API_SECRET`. Giữ `FIREBASE_PROJECT_ID` khớp với dự án Firebase mà app sử dụng. Tệp `backend/.env` đã được Git bỏ qua. Chỉ backend giữ API Secret.
3. Từ thư mục gốc dự án, cài gói bằng `python -m pip install -r backend/requirements.txt`. Chạy backend bằng `python -m uvicorn note_images:app --app-dir backend --host 127.0.0.1 --port 8787 --env-file backend/.env` và chuyển tiếp địa chỉ này qua HTTPS. Nếu máy chủ cấp biến môi trường trực tiếp, bỏ tham số `--env-file`. Cấu hình `ATTACHMENT_WEB_ORIGIN` bằng origin của bản Web nếu dùng Web.
4. Triển khai `firestore.rules` vào đúng dự án Firebase và build Flutter với `--dart-define=NOTE_IMAGE_API_URL=https://dia-chi-api`. Nếu dùng địa chỉ HTTPS tạm để kiểm thử, build lại app khi chuyển sang địa chỉ cố định.

Tạo một ghi chú thử, đính kèm ảnh rồi đợi trạng thái đồng bộ. Trong Cloudinary Media Library, mở `studymate/notes` và kiểm tra ảnh có kiểu phân phối **Authenticated**. Đăng nhập cùng tài khoản trên một thiết bị sạch để thử tải ảnh. Thử tải ảnh qua API bằng tài khoản khác và một phiên chưa đăng nhập để kiểm tra quyền xem.

## Dịch vụ Render của StudyMate

Dịch vụ `studymate-note-images` chạy trên Render Free tại Singapore. Kiểm tra trạng thái qua `https://studymate-note-images.onrender.com/healthz`. Render có thể mất khoảng một phút để khởi động lại dịch vụ sau khi không có truy cập. App tiếp tục thử tải ảnh từ hàng đợi khi dịch vụ sẵn sàng.

Build APK từ thư mục gốc dự án với cấu hình URL của nhóm.

```sh
flutter build apk --release --dart-define-from-file=config/production.json
```

## Thử cục bộ

Chạy Firebase Auth và Firestore Emulator với project ID `demo-studymate`. Đặt `FIREBASE_PROJECT_ID=demo-studymate`, `FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099`, `FIRESTORE_EMULATOR_HOST=127.0.0.1:8080` và `ATTACHMENT_TEST_DIR` vào một thư mục dữ liệu tạm. Chạy backend trên `127.0.0.1` và build debug với `FIREBASE_EMULATOR_HOST` cùng `NOTE_IMAGE_API_URL`. Chế độ này lưu ảnh thử vào thư mục `studymate/notes` trong kho tạm.

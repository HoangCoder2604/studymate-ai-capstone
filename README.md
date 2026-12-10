# StudyMate AI  - Full Frontend 

## 1. Cách cập nhật Logo App trên điện thoại Android (thay logo Flutter mặc định)
Trong gói này đã tạo sẵn file ảnh `assets/icon/app_icon.png` và cấu hình `flutter_launcher_icons`. Bạn chỉ cần chạy 2 lệnh sau trong terminal:
```bash
flutter pub get
dart run flutter_launcher_icons
```
Sau đó chạy lại `flutter run`, icon **StudyMate AI** sẽ xuất hiện ngay trên màn hình chính điện thoại.

## 2. Các luồng & màn hình mới được bổ sung từ 50+ frames Figma
- **Onboarding Cá nhân hóa (3 bước)**: Chọn mục tiêu học tập -> Chọn lĩnh vực quan tâm -> Xác thực Email.
- **Auth đầy đủ**: Đăng nhập, Đăng ký, Quên mật khẩu (đặt lại mật khẩu an toàn).
- **Dashboard & Tiện ích**: Tìm kiếm toàn cục (Global Search), Trung tâm thông báo, Lịch học tuần, Nhiệm vụ hôm nay, Đồng hồ tập trung Pomodoro + Tổng kết phiên học.
- **Quản lý Môn học & Ghi chú nâng cao**: Chi tiết môn học, Chi tiết bài học, Trình chỉnh sửa ghi chú nâng cao (thêm/sửa/xóa thực sự qua Riverpod StateNotifier), Thư viện ghi chú.
- **AI Studio toàn diện**: AI tạo câu hỏi trắc nghiệm (tùy chỉnh chủ đề, số câu, độ khó, thời gian), Streaming trực tiếp, AI Tutor Chat, AI Answer Detail, AI Study Summary.
- **Quiz nâng cao**: Hướng dẫn trước khi làm bài -> Làm bài (có Tạm dừng bài trắc nghiệm) -> Hoàn thành & Giải thích chi tiết.
- **Flashcard & Từ vựng học thuật**: Chi tiết bộ thẻ -> Thẻ đang học (lật 3D) -> Đánh giá mức độ ghi nhớ (Quên / Khó / Tốt / Dễ - Spaced Repetition) -> Tạo thẻ mới -> Từ vựng học thuật & Luyện từ vựng.
- **Thống kê & Cá nhân**: Phân tích theo môn, Thành tích học tập (huy hiệu), Hồ sơ, Chỉnh sửa hồ sơ, Cài đặt & Quyền riêng tư, Giao diện & Ngôn ngữ.

## 3. Bàn giao phần Firebase, Database và Offline-First

- Firebase Authentication quản lý tài khoản. Drift lưu dữ liệu học tập theo tài khoản trên thiết bị và giữ hàng đợi đồng bộ hai chiều với Firestore. Khi hai thiết bị sửa cùng ghi chú, người dùng có thể xem và xử lý bản xung đột.
- Nhóm dùng **Cloudinary thay cho Firebase Storage** để lưu ảnh ghi chú trong `studymate/notes`. Firestore lưu thông tin đính kèm. Backend xác thực tài khoản sở hữu ghi chú trước khi tải hoặc trả ảnh. Xem [hướng dẫn cấu hình backend](backend/README.md).
- SharedPreferences lưu lựa chọn ngôn ngữ và nhắc học trên thiết bị. Tiến độ từng môn được tính từ kết quả quiz đã lưu.

Chạy `flutter test` để kiểm tra mã. Build APK Release với cấu hình HTTPS hiện có bằng `flutter build apk --release --dart-define-from-file=config/production.json`. APK Release đã được cài sạch và kiểm thử đăng nhập, mở lại dữ liệu ngoại tuyến và đồng bộ lại trên máy ảo Android 34.

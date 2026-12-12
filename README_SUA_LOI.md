# HƯỚNG DẪN KHÔI PHỤC LỖI HIỂN THỊ TIẾNG VIỆT (MOJIBAKE)

## Nguyên nhân
Trong PowerShell 5.1 (mặc định trên Windows), lệnh `Get-Content` đọc file không có BOM theo chuẩn hệ thống (Windows-1252) rồi `Set-Content -Encoding UTF8` ghi đè lại, khiến các ký tự tiếng Việt UTF-8 bị mã hóa kép thành dạng `Xin chÃ o`, `HÃ nh Ä'á»™ng`.

## Cách sửa tự động
1. Giải nén file `fix_utf8_encoding.ps1` vào thư mục gốc dự án:
   `E:\Visual Studio 2017\Templates\ItemTemplates\JavaScript\sass\js\studymate_ai`
2. Mở terminal tại thư mục đó và chạy:
   `powershell -ExecutionPolicy Bypass -File .\fix_utf8_encoding.ps1`
3. Chạy lại ứng dụng:
   `flutter run --dart-define-from-file=config/production.json`

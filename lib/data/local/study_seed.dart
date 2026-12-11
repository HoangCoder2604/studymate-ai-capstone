part of 'study_database.dart';

Future<void> _insertStudyScheduleSeed(StudyDatabase db) {
  return db.batch((batch) {
    batch.insertAll(db.localStudySessions, [
      LocalStudySessionsCompanion.insert(
        id: 'weekly-python',
        title: 'Lập trình Python & Cấu trúc dữ liệu',
        weekdayMask: 0x07,
        startMinute: 20 * 60,
        endMinute: 21 * 60 + 30,
        details: const Value('Luyện Quiz AI & Flashcard'),
      ),
      LocalStudySessionsCompanion.insert(
        id: 'weekly-math-english',
        title: 'Toán cao cấp & Tiếng Anh học thuật',
        weekdayMask: 0x78,
        startMinute: 19 * 60 + 30,
        endMinute: 21 * 60,
        details: const Value('Tóm tắt tài liệu & Từ vựng'),
      ),
    ]);
  });
}

Future<void> _insertFlashcardSeed(StudyDatabase db) {
  return db.batch((batch) {
    batch.insertAll(db.localFlashcards, [
      LocalFlashcardsCompanion.insert(
        id: 'fc1',
        deckName: 'Lập trình Python',
        front: 'List và Tuple khác nhau thế nào?',
        back:
            'List linh hoạt (mutable), có thể thêm/sửa/xóa. Tuple bất biến (immutable).',
        example: 'my_list = [1, 2] | my_tuple = (1, 2)',
      ),
      LocalFlashcardsCompanion.insert(
        id: 'fc2',
        deckName: 'Kiến trúc Offline-First',
        front: 'Sync Queue hoạt động ra sao?',
        back:
            'Hàng đợi lưu các thay đổi cục bộ để gửi lên máy chủ khi có mạng.',
        example: 'Sửa ghi chú khi mất mạng rồi đồng bộ khi kết nối trở lại.',
      ),
      LocalFlashcardsCompanion.insert(
        id: 'fc3',
        deckName: 'Cấu trúc dữ liệu',
        front: 'Độ phức tạp của Binary Search?',
        back: 'O(log n) trên mảng đã được sắp xếp tăng dần hoặc giảm dần.',
        example: '1,000 phần tử chỉ cần tối đa 10 bước tìm kiếm.',
      ),
    ]);
  });
}

Future<void> _insertStudySeed(StudyDatabase db) async {
  final now = DateTime.now();
  await db.batch((batch) {
    batch.insertAll(db.localSubjects, [
      LocalSubjectsCompanion.insert(
        id: 'py',
        name: 'Lập trình Python',
        description: 'Cú pháp cơ bản, vòng lặp, cấu trúc dữ liệu & OOP',
        progressText: '12 ghi chú • 85% hoàn thành',
        mastery: 0.85,
      ),
      LocalSubjectsCompanion.insert(
        id: 'math',
        name: 'Toán cao cấp',
        description: 'Giải tích, đại số tuyến tính & xác suất thống kê',
        progressText: '8 ghi chú • 72% hoàn thành',
        mastery: 0.72,
      ),
      LocalSubjectsCompanion.insert(
        id: 'dsa',
        name: 'Cấu trúc dữ liệu',
        description: 'Cây nhị phân, đồ thị, thuật toán sắp xếp & tìm kiếm',
        progressText: '15 ghi chú • 90% hoàn thành',
        mastery: 0.90,
      ),
      LocalSubjectsCompanion.insert(
        id: 'eng',
        name: 'Tiếng Anh',
        description: 'Từ vựng học thuật, ngữ pháp & đọc hiểu IELTS',
        progressText: '10 ghi chú • 68% hoàn thành',
        mastery: 0.68,
      ),
    ]);
    batch.insertAll(db.localNotes, [
      LocalNotesCompanion.insert(
        id: 'n1',
        subjectId: 'py',
        title: 'Vòng lặp và câu điều kiện',
        content:
            'Vòng lặp for dùng để duyệt qua các phần tử của chuỗi, danh sách (list), tuple hoặc range(). '
            'Vòng lặp while tiếp tục thực thi khối lệnh chừng nào điều kiện kiểm tra còn đúng (True). '
            'Lệnh break thoát ngay khỏi vòng lặp, trong khi continue bỏ qua lần lặp hiện tại.',
        keyTakeaway:
            'Dùng for khi biết trước số lần lặp; dùng while khi lặp theo điều kiện.',
        updatedAtMicros: now
            .subtract(const Duration(hours: 2))
            .microsecondsSinceEpoch,
      ),
      LocalNotesCompanion.insert(
        id: 'n2',
        subjectId: 'py',
        title: 'List và Tuple trong Python',
        content:
            'List là cấu trúc dữ liệu linh hoạt (mutable), cho phép thêm, sửa, xóa phần tử bằng ngoặc vuông []. '
            'Tuple là bất biến (immutable), dùng ngoặc tròn () và tối ưu bộ nhớ hơn.',
        keyTakeaway: 'List = mutable []; Tuple = immutable ().',
        updatedAtMicros: now
            .subtract(const Duration(days: 1))
            .microsecondsSinceEpoch,
      ),
      LocalNotesCompanion.insert(
        id: 'n3',
        subjectId: 'dsa',
        title: 'Độ phức tạp thuật toán Big-O',
        content:
            'Big-O đánh giá tốc độ tăng trưởng thời gian chạy theo kích thước đầu vào n. '
            'Tìm kiếm nhị phân có độ phức tạp O(log n), sắp xếp nhanh trung bình O(n log n).',
        keyTakeaway: 'O(1) < O(log n) < O(n) < O(n log n) < O(n²).',
        updatedAtMicros: now
            .subtract(const Duration(days: 2))
            .microsecondsSinceEpoch,
      ),
    ]);
  });
}

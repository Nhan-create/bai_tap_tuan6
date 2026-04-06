# Yêu cầu Bài tập 2 (Trang 15) - Ứng dụng Todo List

## 1. Bối cảnh dự án (Context)
Xây dựng ứng dụng quản lý công việc (Todo App) sử dụng Flutter, tích hợp cơ sở dữ liệu SQLite để lưu trữ cục bộ và Provider để quản lý trạng thái.

## 2. Công nghệ sử dụng (Tech Stack)
- Framework: Flutter
- Database: sqflite, path_provider
- State Management: Provider (ChangeNotifier)
- Kiến trúc: DatabaseHelper (Singleton) -> Provider -> UI (Consumer)

## 3. Cấu trúc dữ liệu (Model Todo)
Mô hình `Todo` cần có các thuộc tính sau:
- `id`: INTEGER (Khóa chính, tự tăng)
- `title`: TEXT (Tên công việc)
- `content`: TEXT (Nội dung chi tiết)
- `isCompleted`: INTEGER (Trạng thái: 0 - Chưa xong, 1 - Hoàn thành)

## 4. Chức năng chi tiết (Requirements)
- **Màn hình chính (Todo List):**
    - Hiển thị danh sách các công việc dưới dạng Card.
    - Mỗi Card gồm: Tiêu đề, Trạng thái (Text), Checkbox để đánh dấu hoàn thành, và Icon Xóa (màu đỏ).
    - Có nút FloatingActionButton (+) để chuyển sang màn hình thêm mới.
- **Màn hình thêm mới (Add New Todo):**
    - Có TextField cho Title và Content.
    - Icon Check (Lưu) trên AppBar để xác nhận lưu vào SQLite.
    - Sau khi lưu, quay về màn hình chính và cập nhật danh sách ngay lập tức.
- **Logic trạng thái:**
    - Khi tích vào Checkbox, trạng thái `isCompleted` trong DB phải được cập nhật.
    - Sử dụng `notifyListeners()` trong Provider để giao diện phản ứng ngay khi dữ liệu thay đổi.

## 5. Quy tắc thực thi (Strict Rules)
- KHÔNG ĐƯỢC chú thích mã (no comments in code).
- Sử dụng DatabaseHelper theo đúng mẫu Singleton đã học ở bài SinhVien.
- Đảm bảo tách biệt logic (Provider) và giao diện (UI).
# LUỒNG LOGIC NGHIỆP VỤ (BUSINESS LOGIC FLOW) - TODO APP

## 1. Kiến trúc luồng dữ liệu (Data Flow)
Dữ liệu phải đi theo chu trình khép kín để đảm bảo tính đồng bộ:
[Giao diện] -> [Gọi hàm Provider] -> [Thực thi SQLite] -> [Cập nhật danh sách trong Provider] -> [notifyListeners] -> [Giao diện cập nhật]

## 2. Chi tiết Logic Model (Todo Model)
- Cần hàm `copyWith`: Để cập nhật nhanh trạng thái `isCompleted` mà không làm thay đổi các trường khác của đối tượng.
- Chuyển đổi Boolean: Vì SQLite không có kiểu Boolean, logic phải tự chuyển đổi:
    - `isCompleted == true`  => lưu vào DB là `1`
    - `isCompleted == false` => lưu vào DB là `0`

## 3. Logic tại DatabaseHelper (Data Layer)
- **Hàm Create:** Sử dụng `conflictAlgorithm: ConflictAlgorithm.replace`.
- **Hàm Read:** Sắp xếp danh sách trả về theo `id DESC` (công việc mới nhất hiện lên đầu).
- **Hàm Update Status:** Viết một hàm riêng để chỉ cập nhật cột `isCompleted` dựa trên `id`, tránh update toàn bộ bảng.

## 4. Logic tại Provider (State Management)
- **Biến trạng thái:** `List<Todo> _todos = []`.
- **Hàm loadTodos:**
    - Phải gọi `await` để lấy dữ liệu từ DB.
    - Gán vào `_todos` và gọi `notifyListeners()`.
- **Hàm toggleStatus(Todo todo):**
    - Đảo ngược giá trị `isCompleted`.
    - Gọi hàm update của DatabaseHelper.
    - Gọi lại `loadTodos()` để làm tươi dữ liệu.

## 5. Logic tại UI (Presentation Layer)
- **Sử dụng Consumer:** Chỉ bao bọc (wrap) phần `ListView`, không bao bọc toàn bộ màn hình để tối ưu hiệu suất (Performance).
- **Xử lý trống:** Nếu `_todos.isEmpty`, hiển thị Widget `Center(child: Text("Không có công việc nào"))`.
- **Xử lý xóa:** Trước khi xóa, phải hiển thị `AlertDialog` để xác nhận với người dùng.

## 6. Ràng buộc kỹ thuật (Strict Rules)
- KHÔNG ĐƯỢC chú thích mã (no comments in code).
- Các hàm Database phải nằm trong khối `try-catch` để tránh crash ứng dụng.
- Tên biến phải đặt theo quy tắc `camelCase`.
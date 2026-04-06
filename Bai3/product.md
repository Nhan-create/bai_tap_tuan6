# YÊU CẦU 

## 1. Mục tiêu dự án
Xây dựng ứng dụng quản lý kho sản phẩm quy mô nhỏ. Ứng dụng phải xử lý được dữ liệu số (giá, số lượng) và tính toán tổng giá trị tồn kho bằng cách kết hợp SQLite và Provider.

## 2. Cấu trúc dữ liệu (Model: Product)
Mô hình `Product` bao gồm các trường dữ liệu sau:
- `id`: INTEGER (PRIMARY KEY AUTOINCREMENT)
- `name`: TEXT (Tên sản phẩm - Không được để trống)
- `price`: REAL (Giá bán)
- `quantity`: INTEGER (Số lượng tồn kho)
- `description`: TEXT (Mô tả chi tiết)

## 3. Kiến trúc hệ thống
- **Database Layer:** Lớp `DatabaseHelper` quản lý tạo bảng `products` và các truy vấn CRUD.
- **State Management:** `ProductProvider` quản lý danh sách sản phẩm, xử lý logic lọc (filter) và tính toán tổng tiền.
- **UI Layer:** Tách biệt màn hình danh sách và màn hình biểu mẫu (Form).

## 4. Mô tả Giao diện (Interface Implementation)

### A. Màn hình Danh sách (Product List Screen)
- **AppBar:** Tiêu đề "Kho Sản Phẩm" và một nút icon thống kê tổng giá trị.
- **Body:** - Phía trên là thanh tìm kiếm nhanh theo tên sản phẩm.
    - Danh sách sản phẩm hiển thị bằng `ListView.builder`.
    - Mỗi item là một `Card` gồm:
        - `Leading`: Icon hoặc mã ID của sản phẩm.
        - `Title`: Tên sản phẩm (In đậm).
        - `Subtitle`: Hiển thị "Giá: $price - SL: $quantity".
        - `Trailing`: Nút xóa (Icon Delete đỏ).
- **FloatingActionButton:** Dấu "+" để mở màn hình thêm sản phẩm.

### B. Màn hình Thêm/Sửa (Add/Edit Screen)
- Sử dụng `Form` với các `TextFormField` có kiểm tra tính hợp lệ (Validator):
    - Tên sản phẩm: Không được để trống.
    - Giá & Số lượng: Phải là số dương.
- Nút "Lưu Sản Phẩm" ở cuối trang hoặc trên AppBar.

## 5. Luồng xử lý Logic trọng tâm
- **Tính toán:** Provider phải có một getter `totalValue` để tính tổng (price * quantity) của tất cả sản phẩm.
- **Cập nhật:** Khi nhấn vào một Card sản phẩm ở màn hình danh sách, ứng dụng phải chuyển sang màn hình Form và điền sẵn dữ liệu để chỉnh sửa.
- **Thông báo:** Sử dụng `ScaffoldMessenger` để hiển thị thông báo khi Thêm/Xóa thành công.

## 6. Quy tắc thực thi (Strict Rules)
- KHÔNG ĐƯỢC chú thích mã (no comments in code).
- Tuân thủ quy tắc đặt tên camelCase cho biến và PascalCase cho Class.
- Sử dụng `Consumer` hoặc `Selector` của Provider để tối ưu hiệu suất render UI.
- Mọi thao tác Database phải là bất đồng bộ (async/await).
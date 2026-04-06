# ĐẶC TẢ YÊU CẦU: ỨNG DỤNG QUẢN LÝ SẢN PHẨM (BÀI 3)

## 1. Bối cảnh dự án
Xây dựng ứng dụng quản lý danh mục sản phẩm sử dụng Flutter. Ứng dụng kết hợp cơ sở dữ liệu SQLite để lưu trữ cục bộ và Provider để xử lý trạng thái.

## 2. Cấu trúc Đối tượng (Model: SanPham)
Tạo lớp `SanPham` tuân thủ nghiêm ngặt các cấu trúc sau:

### Thuộc tính:
- `ma`: Chuỗi hoặc Số nguyên (Khóa chính/Mã sản phẩm).
- `ten`: Chuỗi (Tên sản phẩm).
- `gia`: Số thực (Đơn giá sản phẩm).
- `giamGia`: Số thực (Mức giảm giá).

### Phương thức:
- `tinhThueNhapKhau()`: Hàm xử lý logic tính toán, trả về 10% của thuộc tính `gia`.
- `xuatThongTin()`: Hàm trả về một chuỗi (hoặc Map) chứa đầy đủ các thông tin theo định dạng: Mã sản phẩm, Tên sản phẩm, Đơn giá, Giảm giá, và Thuế nhập khẩu (lấy từ hàm `tinhThueNhapKhau`).

## 3. Kiến trúc Dữ liệu & Trạng thái
- **Database Layer (`DatabaseHelper`):** Xây dựng bảng `sanphams` với các cột tương ứng. Cung cấp các lệnh Insert, Query, Delete.
- **State Management (`SanPhamProvider`):** Quản lý mảng danh sách `SanPham`. Lắng nghe và cập nhật UI khi có thao tác thêm mới hoặc xóa thông qua cơ chế của `ChangeNotifier`.

## 4. Cấu trúc Giao diện (UI Implementation)

### A. Màn hình Danh sách Sản phẩm (Main Screen)
- **Cấu trúc:** Sử dụng `Scaffold` với `AppBar` mang tiêu đề "Quản lý Sản phẩm".
- **Danh sách:** Dùng `ListView.builder` kết hợp `Consumer` để render danh sách.
- **Thẻ hiển thị (Card):** Mỗi sản phẩm hiển thị `ten` và `gia`. Có nút icon Thùng rác để xóa sản phẩm.
- **Tương tác:** Nhấn (Tap) vào một sản phẩm sẽ hiển thị một `AlertDialog` hoặc `BottomSheet` gọi hàm `xuatThongTin()` để in toàn bộ 5 trường dữ liệu ra màn hình.
- **Thêm mới:** `FloatingActionButton` mở màn hình hoặc form nhập liệu.

### B. Màn hình/Form Thêm Sản Phẩm (Add Screen)
- Bao gồm 4 `TextField` tương ứng với 4 thuộc tính (Mã, Tên, Giá, Giảm giá).
- Bàn phím số (keyboardType: TextInputType.number) được áp dụng cho trường Giá và Giảm giá.
- Nút "Thêm sản phẩm" để khởi tạo đối tượng `SanPham` mới, lưu vào DB và quay lại màn hình chính.

## 5. Quy tắc Thực thi Cốt lõi (Core Constraints)
- TUYỆT ĐỐI KHÔNG ĐƯỢC CHÚ THÍCH MÃ (no comments in code).
- Tách biệt rõ ràng 3 thư mục: `model`, `database`, `provider` và `view`.1
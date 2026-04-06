# PRODUCT REQUIREMENTS & ARCHITECTURE SPECIFICATION (PRD)
**Project:** Personal Expense Tracker (Bài tập 4)
**Target:** Flutter Mobile App (iOS/Android)
**Architecture:** Provider Pattern + SQLite (Local First)

---

## 1. ARCHITECTURAL PATTERN & DATA FLOW
Hệ thống tuân thủ nghiêm ngặt luồng dữ liệu một chiều (Unidirectional Data Flow):
`UI (View) -> Provider (State/Intent) -> DatabaseHelper (Data Layer) -> Provider (State Update) -> UI (Rebuild)`
- **Tách biệt mối quan tâm (Separation of Concerns):** UI tuyệt đối không gọi trực tiếp DatabaseHelper. Mọi giao tiếp DB phải đi qua Provider.

## 2. DATA CONTRACTS (MÔ HÌNH DỮ LIỆU)
Lớp `ChiTieu` phải tuân thủ chặt chẽ các kiểu dữ liệu và ràng buộc sau:

| Thuộc tính | Kiểu dữ liệu (Dart) | Kiểu DB (SQLite) | Ràng buộc (Constraints) |
| :--- | :--- | :--- | :--- |
| `id` | `int?` | `INTEGER PRIMARY KEY AUTOINCREMENT` | Nullable khi tạo mới, Non-null khi fetch từ DB. |
| `noiDung` | `String` | `TEXT NOT NULL` | Không được rỗng (length > 0). |
| `soTien` | `double` | `REAL NOT NULL` | Phải lớn hơn 0. |
| `ghiChu` | `String` | `TEXT` | Cho phép rỗng (Empty string fallback). |

**Lưu ý Serialization:** Hàm `toMap()` và `fromMap()` phải xử lý an toàn kiểu dữ liệu, đặc biệt ép kiểu an toàn cho `soTien` từ DB (`num` sang `double`).

## 3. STATE MANAGEMENT (PROVIDER CORE)
Lớp `ChiTieuProvider` quản lý trạng thái đồng bộ và bất đồng bộ:
- **State Properties:**
    - `List<ChiTieu> _danhSach = []`
    - `bool _isLoading = false` (Để handle trạng thái loading khi init DB).
- **Computed (Getter):**
    - `double get tongChiTieu` -> Hàm reduce/fold mảng `_danhSach` trả về tổng `soTien`. Phải tính toán trên RAM, không query lại DB bằng `SUM()`.
- **Mutations (Async):**
    - `loadData()`: `await` dữ liệu từ DB, gán vào `_danhSach`, gọi `notifyListeners()`.
    - `addChiTieu(ChiTieu)`: `await insert`, sau đó gọi lại `loadData()` (hoặc append local state).
    - `deleteChiTieu(int id)`: `await delete`, loại bỏ phần tử khỏi `_danhSach` qua `removeWhere`, gọi `notifyListeners()`.

## 4. UI/UX & PERFORMANCE SPECIFICATIONS

### 4.1. Màn hình Dashboard (`DashboardScreen`)
- **Render Engine:** Buộc phải sử dụng `ListView.builder` kết hợp `Consumer<ChiTieuProvider>` (chỉ bao bọc phần ListView và Card Tổng tiền, không bọc toàn bộ Scaffold).
- **Design Tokens (Material 3):**
    - Spacing: Sử dụng `8.0`, `16.0`, `24.0`.
    - Text: Tiền tệ hiển thị với `TextStyle(fontFeatures: [FontFeature.tabularFigures()])`. Format số tiền dạng tiền tệ (ví dụ: `10,000`).
- **Edge Cases & Graceful Degradation:**
    - *Empty State:* Nếu `_danhSach.isEmpty`, hiển thị UI Placeholder (Ví dụ: `Icon(Icons.receipt_long)` opacity thấp + Text "Chưa có dữ liệu").
    - *Swipe to Delete:* Sử dụng `Dismissible` với `background` màu đỏ và icon Xóa căn phải. Yêu cầu có `confirmDismiss` (Hiển thị Dialog xác nhận trước khi thực sự xóa).

### 4.2. Form Nhập liệu (`AddExpenseSheet`)
- **Hiển thị:** Dùng `showModalBottomSheet` với `isScrollControlled: true` và `Padding` bọc bằng `MediaQuery.of(context).viewInsets.bottom` để bàn phím không che lấp Form.
- **Input Validation:**
    - `Form` widget với `GlobalKey<FormState>`.
    - Input "Số tiền": Bắt buộc `keyboardType: const TextInputType.numberWithOptions(decimal: true)`. Cấm nhập ký tự đặc biệt bằng `inputFormatters`.
- **Keyboard UX:** Input "Nội dung" được gán `autofocus: true`.

## 5. STRICT EXECUTION RULES (SYSTEM INSTRUCTIONS)
Bất kỳ mã nguồn nào được tạo ra từ file này phải tuân thủ TẤT CẢ các quy tắc sau:
1. **NO COMMENTS:** Tuyệt đối KHÔNG viết chú thích (comments) trong toàn bộ mã nguồn Dart.
2. **NULL SAFETY:** Viết code null-safe hoàn toàn. Không sử dụng toán tử `!` (bang operator) một cách liều lĩnh trừ khi chắc chắn 100%. Sử dụng late binding đúng cách.
3. **FOLDER STRUCTURE:** Mã nguồn phải được phân tách thành các file riêng biệt: `models/chi_tieu.dart`, `database/db_helper.dart`, `providers/chitieu_provider.dart`, `views/dashboard_screen.dart`.
4. **WIDGET OPTIMIZATION:** Mọi Widget không có state phải được khai báo với từ khóa `const`.
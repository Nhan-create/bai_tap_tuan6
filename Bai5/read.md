# PROMPT: Xây dựng chức năng Đăng nhập & Đăng ký — Flutter + SQLite + Provider

> **Mục đích:** Dùng prompt này để yêu cầu AI (Claude Code, Cursor, Copilot...) sinh code chất lượng cao, không "vibe coding".

---

## 1. BỐI CẢNH DỰ ÁN (Context)

Đây là bài thực hành trong môn **Lập trình di động** (Flutter).  
Ứng dụng đã có sẵn cấu trúc từ các bài trước với:
- SQLite qua package `sqflite` (CRUD đã hoạt động với bảng `sinhviens`)
- Provider pattern (`ChangeNotifierProvider`) để quản lý state
- DatabaseHelper dùng **Singleton pattern**

Bài này yêu cầu **bổ sung thêm** chức năng Đăng nhập / Đăng ký vào dự án hiện tại.

---

## 2. TECH STACK & PHIÊN BẢN

```yaml
# pubspec.yaml - dependencies bắt buộc
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.0.0
  path_provider: ^2.0.2
  provider: ^6.0.5
  crypto: ^3.0.3        # Dùng SHA256 hash password
```

- **Flutter SDK:** stable channel (>=3.x)
- **Dart:** >=3.0.0
- **Target:** Android API 21+ / iOS 12+
- **Kiến trúc:** Model → DatabaseHelper → Provider → UI (không dùng setState trực tiếp)

---

## 3. CẤU TRÚC THƯ MỤC

```
lib/
├── main.dart                          # Entry point, wrap MultiProvider
├── database/
│   └── db_helper.dart                 # Singleton DatabaseHelper (ĐÃ CÓ - cần mở rộng)
├── model/
│   ├── sinhvien.dart                  # Model SinhVien (ĐÃ CÓ)
│   └── user.dart                      # ✅ MỚI: Model User
├── provider/
│   ├── sinhvien_provider.dart         # Provider SinhVien (ĐÃ CÓ)
│   └── user_provider.dart             # ✅ MỚI: Provider User
└── view/
    ├── v_sinhvien.dart                # Màn hình QLSV (ĐÃ CÓ)
    └── login_screen.dart              # ✅ MỚI: Màn hình Login/Register
```

---

## 4. YÊU CẦU CHI TIẾT TỪNG FILE

### 4.1. `lib/model/user.dart`

```
Class User:
  - id: int? (PRIMARY KEY, AUTOINCREMENT)
  - email: String (UNIQUE, NOT NULL)  
  - password: String (NOT NULL) — lưu dạng SHA256 hash, KHÔNG lưu plaintext
  
  Methods:
  - toMap() → Map<String, dynamic>
  - factory User.fromMap(Map<String, dynamic>) → User
```

### 4.2. `lib/database/db_helper.dart` — MỞ RỘNG (không phá code cũ)

Thêm vào DatabaseHelper hiện tại:

```
Bảng mới trong onCreate (hoặc onUpgrade nếu DB đã tồn tại):
  CREATE TABLE users(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL
  )

Phương thức mới:
  - insertUser(User user) → Future<int>
    + Dùng ConflictAlgorithm.abort để bắt lỗi email trùng
    + Trả về id nếu thành công, throw exception nếu trùng email
    
  - getUserByEmail(String email) → Future<User?>
    + Query WHERE email = ?, trả về User hoặc null
    
  - loginUser(String email, String passwordHash) → Future<User?>
    + Query WHERE email = ? AND password = ?
    + Trả về User nếu khớp, null nếu sai

⚠️ QUAN TRỌNG: 
  - Nếu database version đang = 1, tăng lên version = 2 
  - Thêm onUpgrade callback để tạo bảng users cho user đã cài app
  - KHÔNG xóa hoặc sửa bảng sinhviens
```

### 4.3. `lib/provider/user_provider.dart`

```
Class UserProvider extends ChangeNotifier:
  
  Properties:
  - _isLoading: bool = false
  - _errorMessage: String? = null
  - _currentUser: User? = null
  
  Getters cho tất cả properties trên.
  
  Methods:
  - register(String email, String password) → Future<bool>
    + Validate email format (RegExp)
    + Validate password >= 6 ký tự
    + Hash password bằng SHA256 trước khi lưu
    + Gọi DatabaseHelper.insertUser()
    + Try-catch: nếu email trùng → set errorMessage, return false
    + Thành công → return true
    + Gọi notifyListeners() khi thay đổi state
    
  - login(String email, String password) → Future<bool>  
    + Validate input không rỗng
    + Hash password → gọi DatabaseHelper.loginUser()
    + Nếu khớp → set _currentUser, return true
    + Sai → set errorMessage "Email hoặc mật khẩu không đúng", return false
    + Gọi notifyListeners() khi thay đổi state
    
  - clearError() → void
    + Reset _errorMessage = null, notifyListeners()
```

### 4.4. `lib/view/login_screen.dart`

```
Giao diện (theo mẫu trong đề bài):
  - TextField "Email" — InputDecoration, keyboardType: emailAddress
  - TextField "Password" — obscureText: true
  - Row chứa 2 button: "Sign in" (ElevatedButton) và "Register" (ElevatedButton)
  
Hành vi:
  - Sign in:
    + Gọi userProvider.login(email, password)
    + Thành công → SnackBar "Đăng nhập thành công" + navigate sang màn hình QLSV
    + Thất bại → SnackBar hiển thị errorMessage
    
  - Register:
    + Gọi userProvider.register(email, password)  
    + Thành công → SnackBar "Đăng ký thành công, vui lòng đăng nhập"
    + Email trùng → SnackBar "Email đã tồn tại"
    + Validation fail → SnackBar hiển thị lỗi cụ thể
    
  - Khi _isLoading = true → hiển thị CircularProgressIndicator, disable 2 button
  
Dùng Consumer<UserProvider> hoặc context.watch<UserProvider>() để lắng nghe state.
```

### 4.5. `lib/main.dart` — CẬP NHẬT

```dart
// Wrap MultiProvider với cả SinhVienProvider và UserProvider
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => SinhVienProvider()),
    ChangeNotifierProvider(create: (_) => UserProvider()),
  ],
  child: MaterialApp(
    home: LoginScreen(),  // Đổi home thành LoginScreen
  ),
)
```

---

## 5. RÀNG BUỘC & QUY TẮC (Constraints)

| # | Quy tắc | Lý do |
|---|---------|-------|
| 1 | KHÔNG lưu password dạng plaintext | Bảo mật cơ bản |
| 2 | KHÔNG dùng `setState()` trực tiếp trong UI | Đề bài yêu cầu dùng Provider |
| 3 | KHÔNG hardcode chuỗi SQL ở UI layer | Tách biệt concern: UI → Provider → DB |
| 4 | KHÔNG xóa/sửa code cũ (sinhvien) | Chỉ mở rộng, không phá vỡ chức năng cũ |
| 5 | Mỗi phương thức async phải có try-catch | Xử lý lỗi database gracefully |
| 6 | Validate input ở Provider, KHÔNG ở UI | Single responsibility |
| 7 | Email validate bằng RegExp | `r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$'` |

---

## 6. LUỒNG HOẠT ĐỘNG (Flow)

```
[Mở app] → LoginScreen
    │
    ├── Nhấn "Register"
    │   └── UserProvider.register(email, hash(password))
    │       ├── Email chưa tồn tại → INSERT → SnackBar "Đăng ký thành công"
    │       └── Email đã tồn tại → SnackBar "Email đã tồn tại"
    │
    └── Nhấn "Sign in"
        └── UserProvider.login(email, hash(password))
            ├── Khớp → Navigator.pushReplacement → SinhVienListScreen
            └── Sai → SnackBar "Email hoặc mật khẩu không đúng"
```

---

## 7. VÍ DỤ CODE HASH PASSWORD (để AI tham khảo)

```dart
import 'dart:convert';
import 'package:crypto/crypto.dart';

String hashPassword(String password) {
  var bytes = utf8.encode(password);
  var digest = sha256.convert(bytes);
  return digest.toString();
}
```

---

## 8. TIÊU CHÍ HOÀN THÀNH (Definition of Done)

- [ ] Đăng ký tài khoản mới thành công, dữ liệu lưu vào SQLite
- [ ] Đăng ký email trùng → báo lỗi, không crash
- [ ] Đăng nhập đúng → chuyển sang màn hình QLSV
- [ ] Đăng nhập sai → báo lỗi rõ ràng
- [ ] Để trống email/password → báo validate
- [ ] Email sai format → báo lỗi
- [ ] Password < 6 ký tự → báo lỗi
- [ ] Code cũ (QLSV) vẫn hoạt động bình thường
- [ ] Không có warning/error khi `flutter analyze`

---

## 9. KHÔNG LÀM NHỮNG ĐIỀU SAU

- ❌ Không dùng Firebase Auth (bài này dùng SQLite local)
- ❌ Không tạo màn hình Register riêng (dùng chung 1 màn hình theo đề)
- ❌ Không dùng GetX, Riverpod, Bloc (đề yêu cầu Provider)
- ❌ Không thêm package ngoài danh sách ở mục 2
- ❌ Không tạo splash screen hay onboarding

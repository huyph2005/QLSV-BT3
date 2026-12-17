# Quản lý sinh viên (PHP thuần + Bootstrap 5 + MySQL)

## Mở nhanh trên Windows 10/11 x64

Sau khi clone, nhấp đúp **MO-QLSV.cmd** ở thư mục gốc. Lần đầu chương trình giải nén [QLSV-Windows.zip](./QLSV-Windows.zip), tạo dữ liệu mẫu rồi mở trang đăng nhập trong trình duyệt. Nếu có VS Code, chương trình cũng mở thư mục mã nguồn đang chạy. Nếu chỉ tải ZIP, hãy giải nén rồi nhấp đúp **MO-QLSV.cmd** bên trong.

Có thể thực hiện cả việc clone và mở dự án bằng một lệnh trong CMD hoặc PowerShell 7.

```shell
git clone https://github.com/huyph2005/QLSV-BT3.git && .\QLSV-BT3\MO-QLSV.cmd
```

- Đăng nhập quản trị với `admin` / `admin123`. Tài khoản sinh viên mẫu là `B23DCCN001` / `123456`.
- Giữ cửa sổ QLSV mở khi dùng. Nhấn Ctrl+C hoặc đóng cửa sổ đó để dừng. Mở lại bằng cùng tệp CMD.
- Dữ liệu nằm ở `QLSV-Windows/data/qlsv.sqlite`. Hãy sao lưu khi đã dừng ứng dụng. Những lần chạy sau giữ nguyên thư mục đã giải nén, kể cả sau khi git pull.
- Bản Windows dùng PHP 8.4.28 và SQLite cục bộ, có sẵn giao diện ngoại tuyến. Không cần XAMPP hoặc import SQL. Nếu thiếu VCRUNTIME140.dll, cài [Microsoft Visual C++ Redistributable x64](https://aka.ms/vs/17/release/vc_redist.x64.exe).
- Chỉ dùng để thực hành trên máy cá nhân. Gửi email cần mạng và cấu hình riêng qua hai biến môi trường `QLSV_SMTP_USER`, `QLSV_SMTP_PASS`.
- Mã chạy trực tiếp nằm ở `QLSV-Windows/app/`. Có thể tạo lại ZIP từ mã gốc bằng `./desktop/build.ps1` trên PowerShell 7. Khi cần kiểm thử không mở cửa sổ, đặt `QLSV_HEADLESS=1`.

## Cài đặt bản MySQL gốc với XAMPP
1. Clone vào thư mục của XAMPP và tạo file cấu hình:
   ```powershell
   cd C:\xampp\htdocs
   git clone https://github.com/huyph2005/QLSV-BT3.git qlsv
   cd qlsv
   copy config.example.php config.php
   ```
2. Sửa `config.php`: `DB_PORT` (file mẫu để `3307`, MySQL của XAMPP mặc định là `3306`), `DB_USER`, `DB_PASS`.
3. Bật Apache và MySQL, rồi import `database.sql` bằng phpMyAdmin (tạo CSDL `qlsv_db` + dữ liệu mẫu).
   **Lưu ý:** file này xóa CSDL `qlsv_db` cũ trước khi tạo lại, nên dữ liệu cũ trong đó sẽ mất.
4. Mở http://localhost/qlsv và đăng nhập bằng tài khoản mẫu bên dưới.
5. (Tùy chọn) Gửi mail: điền `SMTP_USER`, `SMTP_PASS` trong `config.php`.

`config.php` không được đưa lên git vì chứa mật khẩu, nên mỗi máy tự tạo từ `config.example.php`.

## Tài khoản mẫu
| Tài khoản | Mật khẩu | Ghi chú |
|---|---|---|
| admin | admin123 | Quản trị |
| Mọi sinh viên: tên đăng nhập là mã SV, ví dụ B23DCCN001 | 123456 | Bắt buộc đổi mật khẩu lần đầu |

## Chức năng
- **Admin**: tổng quan; thêm, sửa, xóa lớp, môn học, sinh viên; tìm kiếm sinh viên bằng AJAX;
  nhập điểm theo lớp; quản lý tài khoản; gửi bảng điểm qua email.
- **Sinh viên**: xem hồ sơ, bảng điểm (hệ 10, chữ, hệ 4), GPA tích lũy; cập nhật số điện thoại, địa chỉ; đổi mật khẩu.
- Font: Be Vietnam Pro (sans-serif).
- `diem_tong` là cột tự sinh: 10% chuyên cần + 30% giữa kỳ + 60% cuối kỳ.

## Cấu trúc
Mỗi module một file. File nào cũng có 3 khối: xử lý form, lấy dữ liệu, in giao diện.
```
config.example.php    file cấu hình mẫu, sao chép thành config.php
config.php            cấu hình CSDL, SMTP (không đưa lên git)
includes/init.php     session, kết nối CSDL, hàm q(), e(), flash(), quy đổi điểm, kiểm tra đăng nhập
includes/header.php, footer.php   menu và phần chân trang
includes/mailer.php   gửi mail SMTP
login, logout, doi_mat_khau, index
lop, monhoc, taikhoan  thêm, sửa, xóa ngay trên 1 trang
sinhvien              danh sách, form, xóa và AJAX (?ajax=1)
sinhvien_xem          hồ sơ + bảng điểm
diem                  nhập điểm theo lớp
email                 gửi bảng điểm + nhật ký
```

CREATE TABLE lop (
    ma_lop TEXT PRIMARY KEY COLLATE NOCASE NOT NULL,
    ten_lop TEXT NOT NULL, nganh TEXT NOT NULL, nam_nhap_hoc INTEGER NOT NULL
) STRICT;
CREATE TABLE sinhvien (
    ma_sv TEXT PRIMARY KEY COLLATE NOCASE NOT NULL,
    ho_ten TEXT NOT NULL, ngay_sinh TEXT,
    gioi_tinh TEXT NOT NULL DEFAULT 'Nam' CHECK (gioi_tinh IN ('Nam','Nữ','Khác')),
    email TEXT COLLATE NOCASE UNIQUE, so_dt TEXT, dia_chi TEXT,
    ma_lop TEXT COLLATE NOCASE NOT NULL REFERENCES lop(ma_lop) ON DELETE RESTRICT ON UPDATE CASCADE
) STRICT;
CREATE INDEX idx_sinhvien_lop ON sinhvien(ma_lop);
CREATE TABLE mon_hoc (
    ma_mh TEXT PRIMARY KEY COLLATE NOCASE NOT NULL, ten_mh TEXT NOT NULL,
    so_tin_chi INTEGER NOT NULL DEFAULT 3 CHECK (so_tin_chi BETWEEN 1 AND 10)
) STRICT;
CREATE TABLE diem (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ma_sv TEXT COLLATE NOCASE NOT NULL REFERENCES sinhvien(ma_sv) ON DELETE CASCADE ON UPDATE CASCADE,
    ma_mh TEXT COLLATE NOCASE NOT NULL REFERENCES mon_hoc(ma_mh) ON DELETE RESTRICT ON UPDATE CASCADE,
    hoc_ky TEXT COLLATE NOCASE NOT NULL,
    diem_chuyen_can REAL CHECK (diem_chuyen_can BETWEEN 0 AND 10),
    diem_giua_ky REAL CHECK (diem_giua_ky BETWEEN 0 AND 10),
    diem_cuoi_ky REAL CHECK (diem_cuoi_ky BETWEEN 0 AND 10),
    diem_tong REAL AS (ROUND((diem_chuyen_can + 3 * diem_giua_ky + 6 * diem_cuoi_ky) / 10.0, 2)) STORED,
    UNIQUE (ma_sv, ma_mh, hoc_ky)
) STRICT;
CREATE INDEX idx_diem_mh ON diem(ma_mh);
CREATE TABLE taikhoan (
    id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT NOT NULL COLLATE NOCASE UNIQUE,
    password TEXT NOT NULL, role TEXT NOT NULL DEFAULT 'sinhvien' CHECK (role IN ('admin','sinhvien')),
    ma_sv TEXT COLLATE NOCASE UNIQUE REFERENCES sinhvien(ma_sv) ON DELETE CASCADE ON UPDATE CASCADE,
    doi_mat_khau INTEGER NOT NULL DEFAULT 1,
    created_at TEXT NOT NULL DEFAULT (datetime('now','localtime'))
) STRICT;
CREATE TABLE email_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ma_sv TEXT COLLATE NOCASE REFERENCES sinhvien(ma_sv) ON DELETE CASCADE ON UPDATE CASCADE,
    email TEXT NOT NULL, tieu_de TEXT NOT NULL, hoc_ky TEXT,
    trang_thai TEXT NOT NULL CHECK (trang_thai IN ('thanh_cong','that_bai')),
    loi TEXT, gui_boi TEXT, created_at TEXT NOT NULL DEFAULT (datetime('now','localtime'))
) STRICT;
CREATE INDEX idx_email_log_sv ON email_log(ma_sv);

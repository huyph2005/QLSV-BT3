<?php
// Chuyển bản sao vào thư mục đóng gói, giữ nguyên bản MySQL.
if (PHP_SAPI !== 'cli') exit;
$root = dirname(__DIR__);
$dest = $argv[1];
$seed = file_get_contents("$root/database.sql");
$seed = substr($seed, strpos($seed, 'INSERT INTO lop'));
if (!str_starts_with($seed, 'INSERT INTO lop') || preg_match('/\b(DROP|ALTER|CREATE|DELETE)\b/i', $seed)) {
    throw new RuntimeException('Check demo data in database.sql');
}
file_put_contents("$dest/demo.sql", $seed);
$pages = ['diem','doi_mat_khau','email','index','login','logout','lop','monhoc','sinhvien',
          'sinhvien_xem','taikhoan','includes/header','includes/footer','includes/mailer','includes/init'];
foreach ($pages as $name) {
    $text = file_get_contents("$root/$name.php");
    if ($name === 'includes/init') {
        $text = <<<'INIT'
<?php
require_once dirname(__DIR__, 2) . '/portable.php';
date_default_timezone_set('Asia/Ho_Chi_Minh');
session_start();
$conn = open_database();

INIT
            . substr($text, strpos($text, '// ---------- Tiện ích'));
    }
    $text = strtr($text, [
        'mysqli_sql_exception' => 'PDOException',
        '$conn->begin_transaction();' => '$conn->beginTransaction();',
        '$conn->rollback();' => 'if ($conn->inTransaction()) $conn->rollBack();',
        'ON DUPLICATE KEY UPDATE' => 'ON CONFLICT(ma_sv, ma_mh, hoc_ky) DO UPDATE SET',
        'VALUES(diem_chuyen_can)' => 'excluded.diem_chuyen_can',
        'VALUES(diem_giua_ky)' => 'excluded.diem_giua_ky',
        'VALUES(diem_cuoi_ky)' => 'excluded.diem_cuoi_ky',
        '* 100 / COUNT(' => '* 100.0 / COUNT(',
        'https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/' => 'assets/vendor/',
        'https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/' => 'assets/vendor/',
        'https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/' => 'assets/vendor/',
        'config.php' => 'biến môi trường QLSV_SMTP_USER và QLSV_SMTP_PASS',
    ]);
    $text = preg_replace('~^\h*<link href="https://fonts.googleapis.com/.*$~m', '', $text);
    file_put_contents("$dest/app/$name.php", $text);
}

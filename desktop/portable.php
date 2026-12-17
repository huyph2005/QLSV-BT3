<?php
const APP_NAME = 'Quản lý sinh viên';
const DEFAULT_PASSWORD = '123456';
const SMTP_HOST = 'smtp.gmail.com';
const SMTP_PORT = 587;
const SMTP_SECURE = 'tls';
const SMTP_FROM_NAME = APP_NAME;
define('SMTP_USER', getenv('QLSV_SMTP_USER') ?: '');
define('SMTP_PASS', getenv('QLSV_SMTP_PASS') ?: '');

function open_database(): PDO
{
    $db = new PDO('sqlite:' . __DIR__ . '/data/qlsv.sqlite');
    $db->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
    $db->exec('PRAGMA foreign_keys = ON');
    $db->exec('PRAGMA busy_timeout = 5000');
    return $db;
}

function q($sql, $params = [])
{
    global $conn;
    $stmt = $conn->prepare($sql);
    $stmt->execute($params);
    return $stmt;
}

function q_all($sql, $params = [])
{
    return q($sql, $params)->fetchAll();
}

function q_one($sql, $params = [])
{
    return q($sql, $params)->fetch() ?: null;
}

function thong_bao_loi($ex)
{
    $message = $ex->getMessage();
    if (str_contains($message, 'UNIQUE constraint')) return 'Mã, email hoặc tên đăng nhập đã tồn tại.';
    if (str_contains($message, 'FOREIGN KEY constraint')) return 'Vui lòng kiểm tra dữ liệu liên quan.';
    if (str_contains($message, 'CHECK constraint')) return 'Giá trị không hợp lệ. Kiểm tra điểm hoặc số tín chỉ.';
    error_log($message);
    return 'Lỗi cơ sở dữ liệu. Vui lòng xem cửa sổ QLSV.';
}

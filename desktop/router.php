<?php
// Chỉ phục vụ các trang và tài nguyên công khai trên địa chỉ cục bộ.
$host = '127.0.0.1:' . $_SERVER['SERVER_PORT'];
if (($_SERVER['HTTP_HOST'] ?? '') !== $host ||
    (isset($_SERVER['HTTP_ORIGIN']) && $_SERVER['HTTP_ORIGIN'] !== 'http://' . $host) ||
    ($_SERVER['HTTP_SEC_FETCH_SITE'] ?? '') === 'cross-site') {
    http_response_code(403);
    exit;
}
$path = explode('?', $_SERVER['REQUEST_URI'], 2)[0];
if ($path === '/' || preg_match('~^/[a-z_]+\.php$~D', $path)
    || preg_match('~^/assets/(?:[a-zA-Z0-9_-]+/)*[a-zA-Z0-9_.-]+\.(?:css|js|jpg|woff2?)$~D', $path)) {
    return false;
}
http_response_code(404);
echo '404';

<?php
if (PHP_SAPI !== 'cli') exit;
require __DIR__ . '/portable.php';
if (!is_dir('data/sessions') && !mkdir('data/sessions', 0700, true)) {
    throw new RuntimeException('Khong the tao thu muc du lieu.');
}
$db = open_database();
$db->beginTransaction();
if (!$db->query("SELECT COUNT(*) FROM sqlite_master WHERE type='table'")->fetchColumn()) {
    $db->exec(file_get_contents('schema.sql'));
    $db->exec(file_get_contents('demo.sql'));
    $db->exec('PRAGMA user_version = 1');
}
if ((int)$db->query('PRAGMA user_version')->fetchColumn() !== 1) {
    throw new RuntimeException('Du lieu khong dung phien ban. Hay sao luu data/qlsv.sqlite.');
}
$db->commit();
$db = null;

// Windows tự chọn một cổng chưa sử dụng trên máy này.
$socket = stream_socket_server('tcp://127.0.0.1:0');
$address = stream_socket_get_name($socket, false);
fclose($socket);
$url = 'http://' . $address . '/login.php';
$server = proc_open([
    PHP_BINARY, '-n', '-d', 'extension_dir=runtime/ext', '-d', 'extension=pdo_sqlite',
    '-d', 'extension=mbstring', '-d', 'extension=openssl', '-d', 'display_errors=0',
    '-d', 'log_errors=1', '-d', 'session.save_path=' . __DIR__ . '/data/sessions',
    '-d', 'session.name=QLSV' . substr(sha1(__DIR__), 0, 12),
    '-d', 'session.cookie_httponly=1', '-d', 'session.cookie_samesite=Lax',
    '-d', 'session.use_strict_mode=1', '-S', $address, '-t', 'app', 'router.php'
], [0 => STDIN, 1 => STDOUT, 2 => STDERR], $pipes);
if (!is_resource($server)) throw new RuntimeException('Khong khoi dong duoc PHP.');
try {
    $context = stream_context_create(['http' => ['timeout' => 1]]);
    for ($attempt = 0; $attempt < 50; $attempt++) {
        usleep(100000);
        if (!proc_get_status($server)['running']) break;
        $page = @file_get_contents($url, false, $context);
        if ($page && str_contains($page, 'name="username"')) {
            echo "\nQLSV: $url\nTai khoan mau: admin / admin123\n";
            echo "Giu cua so nay khi su dung. Nhan Ctrl+C de dung.\n\n";
            if (!getenv('QLSV_HEADLESS')) {
                $launch = <<<'PS'
Start-Process $env:QLSV_URL
$code = Get-Command code.cmd -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($code) {
    & $code.Source .
} else {
    foreach ($base in @("$env:LOCALAPPDATA\Programs", $env:ProgramFiles)) {
        $exe = Join-Path $base 'Microsoft VS Code\Code.exe'
        if (Test-Path -LiteralPath $exe) {
            Start-Process -FilePath $exe -ArgumentList '.'
            break
        }
    }
}
PS;
                putenv('QLSV_URL=' . $url);
                $opener = proc_open(['powershell.exe', '-NoProfile', '-NonInteractive', '-Command', $launch],
                    [0 => STDIN, 1 => STDOUT, 2 => STDERR], $handles);
                if (is_resource($opener)) proc_close($opener);
            }
            proc_close($server);
            exit(0);
        }
    }
    throw new RuntimeException('Khong mo duoc trang dang nhap.');
} finally {
    if (is_resource($server)) {
        proc_terminate($server);
        proc_close($server);
    }
}

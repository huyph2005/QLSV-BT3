# PowerShell 7. Chỉ dùng khi cần tạo lại ZIP sau khi sửa mã nguồn.
param([string]$Cache = (Join-Path $env:TEMP 'QLSV-build'))
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$out = Join-Path $Cache ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path "$out/app/includes","$out/runtime/ext","$out/app/assets/vendor/fonts" | Out-Null

function Get-PackageFile($file, $url, $hash) {
    if (!(Test-Path -LiteralPath $file)) { Invoke-WebRequest $url -OutFile $file }
    if ((Get-FileHash -LiteralPath $file).Hash -ne $hash) { throw "SHA256 mismatch: $file" }
}
Get-PackageFile "$Cache/php.zip" 'https://windows.php.net/downloads/releases/php-8.4.28-nts-Win32-vs17-x64.zip' 'c1f9280588b7b6ad7b518969022f0b0175f106fab9d0639ad0e4ce7cd47ac1ed'
$php = [IO.Compression.ZipFile]::OpenRead("$Cache/php.zip")
try {
    foreach ($name in @('php.exe','php8.dll','libsqlite3.dll','libssl-3-x64.dll','libcrypto-3-x64.dll',
        'license.txt','readme-redist-bins.txt','ext/php_pdo_sqlite.dll','ext/php_mbstring.dll','ext/php_openssl.dll')) {
        [IO.Compression.ZipFileExtensions]::ExtractToFile($php.GetEntry($name),"$out/runtime/$name")
    }
} finally { $php.Dispose() }
$files = @{
    'bootstrap.min.css'=@('bootstrap@5.3.3/dist/css/bootstrap.min.css','3C8F27E6009CCFD710A905E6DCF12D0EE3C6F2AC7DA05B0572D3E0D12E736FC8')
    'bootstrap.bundle.min.js'=@('bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js','0833B2E9C3A26C258476C46266E6877FC75218625162E0460BE9A3A098A61C6C')
    'bootstrap.LICENSE'=@('bootstrap@5.3.3/LICENSE','8C14611AE41AC6FD543C13349F22188EB12C69B3E59105C5ECA3925A8E4ECA3E')
    'bootstrap-icons.min.css'=@('bootstrap-icons@1.11.3/font/bootstrap-icons.min.css','F643D6FE7E679F9DE3E16311600C5EF5CD6B098F7A3A8828FCC29255D2B33E62')
    'fonts/bootstrap-icons.woff2'=@('bootstrap-icons@1.11.3/font/fonts/bootstrap-icons.woff2','476ADF42B40325098FCFA8B36AB3E769186BB4F6CE6A249753E2E1A9C22BF99E')
    'fonts/bootstrap-icons.woff'=@('bootstrap-icons@1.11.3/font/fonts/bootstrap-icons.woff','BB1DE989B83970F6F4E54DE1CD974C5CBA55B73582DA5E1B225A6D0EDF029483')
    'bootstrap-icons.LICENSE'=@('bootstrap-icons@1.11.3/LICENSE','0FB3E11BD57E896C5A512AFD64864D28A37DE45D19835016C87CA1AD19EAD969')
}
[IO.Directory]::CreateDirectory("$Cache/vendor/fonts") | Out-Null
foreach ($name in $files.Keys) {
    Get-PackageFile "$Cache/vendor/$name" ("https://cdn.jsdelivr.net/npm/"+$files[$name][0]) $files[$name][1]
    Copy-Item -LiteralPath "$Cache/vendor/$name" -Destination "$out/app/assets/vendor/$name"
}
Copy-Item -LiteralPath "$root/assets/img" -Destination "$out/app/assets" -Recurse
foreach ($file in 'router.php','portable.php','start.php','schema.sql','HUONG-DAN.txt') {
    Copy-Item -LiteralPath "$PSScriptRoot/$file" -Destination $out
}
Copy-Item -LiteralPath "$root/MO-QLSV.cmd" -Destination $out
& "$out/runtime/php.exe" -n "$PSScriptRoot/prepare.php" $out
if ($LASTEXITCODE -ne 0) { throw 'Cannot prepare app' }
foreach ($file in Get-ChildItem $out -Filter *.php -Recurse) {
    & "$out/runtime/php.exe" -n -l $file.FullName | Out-Null
    if ($LASTEXITCODE -ne 0) { throw $file.FullName }
}
[IO.Compression.ZipFile]::CreateFromDirectory($out, "$out.zip")
Copy-Item -LiteralPath "$out.zip" -Destination "$root/QLSV-Windows.zip"
Get-FileHash "$root/QLSV-Windows.zip"

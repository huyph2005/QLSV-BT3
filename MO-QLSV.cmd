@echo off
setlocal
pushd "%~dp0" || exit /b 1
title QLSV - Windows
if exist "runtime\php.exe" goto run
if exist "QLSV-Windows\MO-QLSV.cmd" goto extracted
if not exist "QLSV-Windows.zip" goto fail
echo Dang giai nen QLSV...
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; Add-Type -AssemblyName System.IO.Compression.FileSystem; $tmp=Join-Path $PWD ('qlsv-'+[guid]::NewGuid()); [IO.Compression.ZipFile]::ExtractToDirectory((Join-Path $PWD 'QLSV-Windows.zip'),$tmp); [IO.Directory]::Move($tmp,(Join-Path $PWD 'QLSV-Windows'))"
if errorlevel 1 goto fail
:extracted
cd QLSV-Windows || goto fail
:run
if not exist "runtime\php.exe" goto fail
if not exist "start.php" goto fail
runtime\php.exe -n -d extension_dir=runtime/ext -d extension=pdo_sqlite start.php
if errorlevel 1 goto fail
popd
exit /b 0
:fail
echo Khong the mo QLSV. Hay kiem tra thu muc ghi duoc, file ZIP va Visual C++ Redistributable x64.
pause
popd
exit /b 1

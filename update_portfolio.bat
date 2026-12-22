@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
set "SRC=%~dp0.."

if not exist "%SRC%\lab_portfolio2.html" goto nosrc
if not exist "%SRC%\lab_portfolio2_files\" goto nosrc

copy /y "%SRC%\lab_portfolio2.html" "index.html" >nul
if errorlevel 1 goto fail

robocopy "%SRC%\lab_portfolio2_files" "lab_portfolio2_files" /MIR /XF logo_claude.svg preview.py /XD __pycache__ /R:2 /W:1 /NJH /NJS /NDL /NP
if errorlevel 8 goto fail

git add -A
if errorlevel 1 goto fail

git diff --cached --quiet
if not errorlevel 1 goto push

for /f "delims=" %%t in ('powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm:ss'"') do set "NOW=%%t"
git commit -q -m "update %NOW%"
if errorlevel 1 goto fail

:push
git push -u origin main
if errorlevel 1 goto fail

echo.
echo 公開側に反映しました
echo.
pause
exit /b 0

:nosrc
echo.
echo 元の lab_portfolio2.html か lab_portfolio2_files が見つかりません。何も変更していません。
echo.
pause
exit /b 1

:fail
echo.
echo 途中で止まりました。公開側には反映されていません。上のメッセージを確認してください。
echo.
pause
exit /b 1

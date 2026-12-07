@echo off
chcp 65001 >nul
setlocal
title Установка конспектов МГТУ им. Носова

set "REPO_URL=https://github.com/OstapRedneb/MGTU_Nosov_notes.git"
set "TARGET=%USERPROFILE%\Documents\MGTU_Nosov_notes"
set "DL_DIR=%TEMP%\mgtu_notes_setup"

echo ==================================================
echo    Установка Obsidian и конспектов МГТУ им. Носова
echo ==================================================
echo.

set "HAS_WINGET="
where winget >nul 2>nul
if not errorlevel 1 set "HAS_WINGET=1"

rem ---------------- 1. Git ----------------
call :find_git
if defined GIT goto git_ok
echo [1/3] Git не найден, устанавливаю...
if not defined HAS_WINGET goto git_direct
winget install --id Git.Git -e --source winget --silent --accept-package-agreements --accept-source-agreements
call :find_git
if defined GIT goto git_ok
:git_direct
echo       Скачиваю установщик Git с GitHub...
call :download "git-for-windows/git" "-64-bit\.exe$" "%DL_DIR%\git-setup.exe"
if errorlevel 1 goto git_manual
echo       Устанавливаю Git, это займёт минуту...
"%DL_DIR%\git-setup.exe" /VERYSILENT /NORESTART /SP- /CURRENTUSER /SUPPRESSMSGBOXES
call :find_git
if defined GIT goto git_ok
:git_manual
echo.
echo Не получилось установить Git автоматически.
echo Сейчас откроется сайт: скачайте установщик, везде нажимайте Next,
echo а потом запустите этот файл ещё раз.
start "" "https://git-scm.com/download/win"
pause
exit /b 1
:git_ok
echo [1/3] Git: OK

rem ---------------- 2. Obsidian ----------------
call :find_obsidian
if defined OBSIDIAN goto obs_ok
echo [2/3] Obsidian не найден, устанавливаю...
if not defined HAS_WINGET goto obs_direct
winget install --id Obsidian.Obsidian -e --source winget --silent --accept-package-agreements --accept-source-agreements
call :find_obsidian
if defined OBSIDIAN goto obs_ok
:obs_direct
echo       Скачиваю установщик Obsidian с GitHub...
call :download "obsidianmd/obsidian-releases" "Obsidian-[0-9.]+\.exe$" "%DL_DIR%\obsidian-setup.exe"
if errorlevel 1 goto obs_manual
echo       Устанавливаю Obsidian...
"%DL_DIR%\obsidian-setup.exe" /S
call :find_obsidian
if defined OBSIDIAN goto obs_ok
:obs_manual
echo.
echo Не получилось установить Obsidian автоматически.
echo Сейчас откроется сайт: скачайте и установите Obsidian,
echo потом вернитесь в это окно и нажмите любую клавишу.
start "" "https://obsidian.md/download"
pause >nul
call :find_obsidian
:obs_ok
echo [2/3] Obsidian: OK
rd /s /q "%DL_DIR%" >nul 2>nul

rem ---------------- 3. Конспекты ----------------
if exist "%TARGET%\.git" goto update
if exist "%TARGET%" goto not_git
echo [3/3] Скачиваю конспекты в %TARGET%
"%GIT%" clone "%REPO_URL%" "%TARGET%"
if errorlevel 1 goto clone_fail
goto identity

:update
echo [3/3] Конспекты уже скачаны, обновляю...
"%GIT%" -C "%TARGET%" pull --ff-only
if errorlevel 1 echo Обновить не получилось, скорее всего у вас есть свои правки. Ничего страшного.
goto identity

:not_git
echo.
echo Папка %TARGET% уже существует, но это не копия репозитория.
echo Переименуйте или удалите её и запустите этот файл ещё раз.
pause
exit /b 1

:clone_fail
echo.
echo Не удалось скачать конспекты. Проверьте интернет и попробуйте ещё раз.
pause
exit /b 1

:identity
rem Без имени и почты Git не даст сохранять изменения из Obsidian
"%GIT%" config --global user.name >nul 2>nul || "%GIT%" -C "%TARGET%" config user.name "%USERNAME%"
"%GIT%" config --global user.email >nul 2>nul || "%GIT%" -C "%TARGET%" config user.email "%USERNAME%@users.noreply.github.com"

powershell -NoProfile -Command "Set-Clipboard -Value $env:TARGET" >nul 2>nul

echo.
echo ==================================================
echo   Готово! Конспекты лежат здесь:
echo   %TARGET%
echo   Путь уже скопирован в буфер обмена.
echo ==================================================
echo.
echo Что сделать в Obsidian:
echo   1. Нажмите «Открыть папку как хранилище» / Open folder as vault.
echo   2. В окне выбора папки щёлкните в адресную строку, нажмите Ctrl+V и Enter,
echo      затем «Выбор папки».
echo   3. На вопрос про плагины нажмите «Доверять автору и включить плагины».
echo.
echo Чтобы потом получить новые конспекты: в Obsidian Ctrl+P, наберите pull, выберите «Git: Pull».
echo Или просто запустите этот файл ещё раз.
echo.
if defined OBSIDIAN start "" "%OBSIDIAN%"
pause
exit /b 0

rem ================= помощники =================
:find_git
set "GIT="
for /f "delims=" %%G in ('where git 2^>nul') do if not defined GIT set "GIT=%%G"
if not defined GIT if exist "%ProgramFiles%\Git\cmd\git.exe" set "GIT=%ProgramFiles%\Git\cmd\git.exe"
if not defined GIT if exist "%LOCALAPPDATA%\Programs\Git\cmd\git.exe" set "GIT=%LOCALAPPDATA%\Programs\Git\cmd\git.exe"
exit /b 0

:find_obsidian
set "OBSIDIAN="
if exist "%LOCALAPPDATA%\Programs\Obsidian\Obsidian.exe" set "OBSIDIAN=%LOCALAPPDATA%\Programs\Obsidian\Obsidian.exe"
if not defined OBSIDIAN if exist "%ProgramFiles%\Obsidian\Obsidian.exe" set "OBSIDIAN=%ProgramFiles%\Obsidian\Obsidian.exe"
exit /b 0

rem Скачивает последний релиз с GitHub без winget: download "владелец/репо" "регулярка имени файла" "куда сохранить"
:download
set "DL_REPO=%~1"
set "DL_PATTERN=%~2"
set "DL_OUT=%~3"
if not exist "%DL_DIR%" mkdir "%DL_DIR%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $r=Invoke-RestMethod -UseBasicParsing ('https://api.github.com/repos/'+$env:DL_REPO+'/releases/latest'); $a=$r.assets | Where-Object { $_.name -match $env:DL_PATTERN } | Select-Object -First 1; if (-not $a) { exit 1 }; Invoke-WebRequest -UseBasicParsing $a.browser_download_url -OutFile $env:DL_OUT"
exit /b %errorlevel%

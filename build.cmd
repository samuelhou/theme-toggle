@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

rem 用 Windows 自带的 .NET Framework 编译器构建 ToggleTheme.exe
rem 用法：build.cmd            构建后暂停
rem       build.cmd /nopause  构建后不暂停（给 CI 用）

set "RC=1"
set "ROOT=%~dp0"
set "CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" goto nocsc

echo Compiler: "%CSC%"
if exist "%ROOT%ToggleTheme.exe" del /f /q "%ROOT%ToggleTheme.exe" >nul 2>&1
if exist "%ROOT%ToggleTheme.exe" (
    echo [ERROR] ToggleTheme.exe is in use. Close it, or unpin it from the taskbar and retry.
    goto end
)

"%CSC%" /nologo /target:winexe /optimize+ /platform:anycpu ^
    /win32icon:"%ROOT%assets\app.ico" ^
    /out:"%ROOT%ToggleTheme.exe" ^
    "%ROOT%src\ToggleTheme.cs"
if errorlevel 1 goto failed

echo.
echo [OK] Built: %ROOT%ToggleTheme.exe
set "RC=0"
goto end

:nocsc
echo [ERROR] csc.exe not found (.NET Framework 4.x compiler missing).
echo         Fallback: double-click ToggleTheme-silent.vbs (runs ToggleTheme.ps1).
goto end

:failed
echo [ERROR] Build failed, see messages above.
goto end

:end
if /i not "%~1"=="/nopause" pause
exit /b %RC%

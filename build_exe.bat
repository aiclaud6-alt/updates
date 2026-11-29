@echo off
setlocal enabledelayedexpansion

echo Checking for a real Python installation...

set PYERR=1
set PYVER=
for /f "delims=" %%v in ('python --version 2^>^&1') do set PYVER=%%v
set PYERR=%ERRORLEVEL%

echo %PYVER% | findstr /I "Microsoft Store" >nul
set STORE_STUB=%ERRORLEVEL%

if not "%PYERR%"=="0" goto :nopython
if "%STORE_STUB%"=="0" goto :nopython

echo Found: %PYVER%
goto :havepython

:nopython
echo.
echo ============================================================
echo   Python was not found. What you have on PATH is Windows'
echo   fake python.exe stub (it just prints a Store-install
echo   message), not a real Python - that's why last time this
echo   script printed "Done" without actually building anything.
echo.
echo   Fix:
echo     1. Install Python from https://www.python.org/downloads/
echo        During setup, check "Add python.exe to PATH".
echo     2. Settings ^> Apps ^> Advanced app settings ^>
echo        App execution aliases ^> turn OFF "python.exe" and
echo        "python3.exe".
echo     3. Close this window, open a NEW Command Prompt, and
echo        run build_exe.bat again.
echo ============================================================
pause
exit /b 1

:havepython
echo.
echo Installing/upgrading PyInstaller...
python -m pip install --upgrade pyinstaller
if errorlevel 1 (
    echo.
    echo pip install failed - see the error above.
    pause
    exit /b 1
)

echo.
echo Building the exe...
python -m PyInstaller --onefile --windowed --icon=app_icon.ico ^
  --add-data "app_icon.ico;." ^
  --add-data "logo_icon.png;." ^
  --add-data "logo_splash.png;." ^
  --add-data "logo_toolbar.png;." ^
  --name LyreAutoClickerTool ghidra_larp.py
if errorlevel 1 (
    echo.
    echo PyInstaller failed - see the error above.
    pause
    exit /b 1
)

if not exist "dist\LyreAutoClickerTool.exe" (
    echo.
    echo Build command finished but dist\LyreAutoClickerTool.exe
    echo doesn't exist - something went wrong above.
    pause
    exit /b 1
)

echo.
echo Done for real this time. Find the exe at dist\LyreAutoClickerTool.exe
pause

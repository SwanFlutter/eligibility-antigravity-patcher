@echo off
setlocal EnableExtensions
title Antigravity Fixer
cd /d "%~dp0"

if not exist "manager.py" (
    echo manager.py was not found next to this launcher.
    echo Keep fixer.bat in the project folder.
    pause
    exit /b 1
)

rem --- locate Python 3 (prefer a local virtual environment) ---
set "PY="
if exist ".venv\Scripts\python.exe" set "PY=.venv\Scripts\python.exe"
if not defined PY (
    py -3 --version >nul 2>&1
    if not errorlevel 1 set "PY=py -3"
)
if not defined PY (
    python --version >nul 2>&1
    if not errorlevel 1 set "PY=python"
)
if not defined PY (
    echo Python 3 was not found in PATH.
    echo Install it from https://www.python.org/downloads/ and try again.
    pause
    exit /b 1
)

:menu
cls
echo ==================================================
echo    Antigravity Fixer
echo ==================================================
echo    1. Activate   - patch the apps
echo    2. Remove     - restore the original files
echo    3. Status     - show the current patch state
echo    4. Accounts   - profiles and quotas
echo    5. Interactive menu  (needs rich + questionary)
echo    6. Restart as administrator
echo    0. Exit
echo.
set "OPT="
set /p "OPT=Choose an option: "
if "%OPT%"=="1" goto patch
if "%OPT%"=="2" goto restore
if "%OPT%"=="3" goto status
if "%OPT%"=="4" goto accounts
if "%OPT%"=="5" goto interactive
if "%OPT%"=="6" goto elevate
if "%OPT%"=="0" goto end
goto menu

:patch
cls
echo Patching the Antigravity apps...
echo.
%PY% manager.py patch
set "RC=%ERRORLEVEL%"
echo.
if "%RC%"=="0" (echo Finished successfully.) else (echo Finished with exit code %RC%.)
pause
goto menu

:restore
cls
echo Restoring the original files...
echo.
%PY% manager.py restore
set "RC=%ERRORLEVEL%"
echo.
if "%RC%"=="0" (echo Finished successfully.) else (echo Finished with exit code %RC%.)
pause
goto menu

:status
cls
%PY% manager.py status
echo.
pause
goto menu

:interactive
cls
%PY% manager.py menu
pause
goto menu

:elevate
echo Restarting this launcher with administrator rights...
powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
exit /b 0

:accounts
set "SCOPE="
set "A1="
cls
echo Account profiles
echo.
echo    1. CLI + Manager + Extension
echo    2. IDE
echo    0. Back
echo.
set /p "A1=Choose a scope: "
if "%A1%"=="1" set "SCOPE=cli-manager"
if "%A1%"=="2" set "SCOPE=ide"
if "%A1%"=="0" goto menu
if not defined SCOPE goto accounts
goto accounts_action

:accounts_action
set "A2="
set "AARGS="
cls
echo Account profiles  -  %SCOPE%
echo.
echo    1. List saved profiles
echo    2. Show current login
echo    3. Show usage / quota
echo    4. Save current login as...
echo    5. Switch to a profile...
echo    6. Rename a profile...
echo    7. Sign out locally
echo    8. Remove a profile...
echo    0. Back
echo.
set /p "A2=Choose an action: "
if "%A2%"=="1" set "AARGS=list"
if "%A2%"=="2" set "AARGS=current"
if "%A2%"=="3" set "AARGS=usage"
if "%A2%"=="7" set "AARGS=logout"
if defined AARGS goto accounts_run
if "%A2%"=="4" goto accounts_save
if "%A2%"=="5" goto accounts_use
if "%A2%"=="6" goto accounts_rename
if "%A2%"=="8" goto accounts_rm
if "%A2%"=="0" goto accounts
goto accounts_action

:accounts_run
%PY% manager.py accounts %SCOPE% %AARGS%
echo.
pause
goto accounts_action

:accounts_save
set "NAME="
set /p "NAME=Name for the current login: "
if defined NAME %PY% manager.py accounts %SCOPE% save "%NAME%"
echo.
pause
goto accounts_action

:accounts_use
set "NAME="
set /p "NAME=Profile to switch to: "
if defined NAME %PY% manager.py accounts %SCOPE% use "%NAME%"
echo.
pause
goto accounts_action

:accounts_rename
set "OLD="
set "NEW="
set /p "OLD=Current profile name: "
set /p "NEW=New profile name: "
if defined OLD if defined NEW %PY% manager.py accounts %SCOPE% rename "%OLD%" "%NEW%"
echo.
pause
goto accounts_action

:accounts_rm
set "NAME="
set /p "NAME=Profile to remove: "
if defined NAME %PY% manager.py accounts %SCOPE% rm "%NAME%"
echo.
pause
goto accounts_action

:end
endlocal
exit /b 0

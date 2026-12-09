@echo off
setlocal
cd /d "%~dp0"
title Agora - captures automatiques
set DEV=emulator-5554

echo.
echo === Agora : captures automatiques pour le rapport ===
echo.

echo [1/6] Attente de l'emulateur %DEV%...
adb start-server >nul 2>&1
adb -s %DEV% wait-for-device
:boot
adb -s %DEV% shell getprop sys.boot_completed 2>nul | findstr /b "1" >nul || (timeout /t 2 >nul & goto boot)
echo       Emulateur pret.

echo [2/6] Verification de env.json (cle Gemini)...
if not exist env.json (
  echo       ERREUR : env.json introuvable dans %CD%
  echo       Copiez env.example.json en env.json et collez votre cle.
  pause
  exit /b 1
)

echo [3/6] Recuperation du dernier code...
git pull
if errorlevel 1 (
  echo       ERREUR pendant git pull.
  pause
  exit /b 1
)

echo [4/6] Installation des dependances...
call flutter pub get
if errorlevel 1 (
  pause
  exit /b 1
)

echo [5/6] Preparation de l'emulateur et du dossier...
adb -s %DEV% shell settings put global verifier_verify_adb_installs 0 >nul 2>&1
adb -s %DEV% shell settings put global package_verifier_enable 0 >nul 2>&1
if not exist docs\screenshots mkdir docs\screenshots
del /q docs\screenshots\*.png >nul 2>&1

echo [6/6] Captures en cours (2 a 3 minutes). Ne touchez pas l'emulateur.
call flutter drive --driver=test_driver/integration_test.dart --target=integration_test/screenshots_test.dart -d %DEV% --dart-define-from-file=env.json
set RESULT=%ERRORLEVEL%

echo.
set COUNT=0
for /f %%c in ('dir /b docs\screenshots\*.png 2^>nul ^| find /c /v ""') do set COUNT=%%c
echo %COUNT% captures sur 17 dans docs\screenshots :
dir /b docs\screenshots\*.png 2>nul
echo.
if "%RESULT%"=="0" (
  echo Termine.
) else (
  echo Echec : copiez les 20 dernieres lignes ci-dessus et envoyez-les a Claude.
)
start "" explorer "%CD%\docs\screenshots"
pause

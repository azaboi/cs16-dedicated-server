@echo off
title Counter-Strike 1.6 Dedicated Server - azaboi [Online 1000 FPS]
color 0A
cls

echo ======================================================================
echo           COUNTER-STRIKE 1.6 DEDICATED SERVER [ONLINE]
echo                     Muallif va Admin: azaboi
echo ======================================================================
echo.

:: 1. Eski yoki osilib qolgan HLDS serverlarni tozalash
taskkill /f /im hlds.exe >nul 2>&1

:: 2. Agar CS 1.6 o'yini ochiq bo'lsa, u 27015 portini band qilib qo'yadi.
:: Shuning uchun avval o'yinni yopib, serverni yoqamiz, keyin o'yinga kirasiz!
tasklist /fi "imagename eq cs.exe" 2>nul | findstr /i "cs.exe" >nul
if not errorlevel 1 (
    echo [DIQQAT] CS 1.6 o'yini ochiq turgani uchun 27015 porti band edi!
    echo Portni bo'shatish uchun CS 1.6 o'yini yopilmoqda...
    taskkill /f /im cs.exe >nul 2>&1
    timeout /t 2 >nul
    echo Port bo'shatildi!
    echo.
)

tasklist /fi "imagename eq hl.exe" 2>nul | findstr /i "hl.exe" >nul
if not errorlevel 1 (
    taskkill /f /im hl.exe >nul 2>&1
    timeout /t 1 >nul
)

echo Tarmoq va IP manzillar tekshirilmoqda, kuting...
echo.

set "PUBLIC_IP=84.54.71.137"
set "LOCAL_IP=192.168.1.5"

for /f "usebackq tokens=*" %%i in (`powershell -NoProfile -Command "try { (Invoke-RestMethod -Uri 'https://api.ipify.org' -TimeoutSec 3).Trim() } catch { '84.54.71.137' }"`) do set "PUBLIC_IP=%%i"
for /f "usebackq tokens=*" %%i in (`powershell -NoProfile -Command "(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } | Select-Object -First 1).IPAddress"`) do set "LOCAL_IP=%%i"

cls
echo ======================================================================
echo           COUNTER-STRIKE 1.6 DEDICATED SERVER [ONLINE 1000 FPS]
echo                     Server Egasi: azaboi
echo ======================================================================
echo.
echo   [!] INTERNETDAGI OSHNANGIZ / DO'STLARINGIZ UCHUN IP:
echo       ----------------------------------------------------
echo       connect %PUBLIC_IP%:27015
echo       ----------------------------------------------------
echo.
echo   [!] O'ZINGIZ YOKI UYDAGI WI-FI DAGILAR UCHUN IP:
echo       ----------------------------------------------------
echo       connect %LOCAL_IP%:27015
echo       ----------------------------------------------------
echo.
echo   [+] QANDAY O'YINGA KIRASIZ?
echo       1. Server oynasi ochiq tursin (yopmang!).
echo       2. Endi CS 1.6 o'yinini bemalol oching.
echo       3. Konsol (~) tugmasini bosing va yozing:
echo          setinfo _pw 2006
echo          name azaboi
echo          connect %LOCAL_IP%:27015
echo.
echo   [+] OSHNANGIZ QANDAY KIRADI?
echo       Oshnangiz CS 1.6 konsolida (~) yozadi:
echo       connect %PUBLIC_IP%:27015
echo.
echo   [+] O'yinga kirgach Admin Menyu: amxmodmenu
echo ======================================================================
echo.
echo Server ishga tushmoqda... (Serverni to'xtatish uchun: quit)
echo.

cd /d "%~dp0hlds" 2>nul || cd /d "%~dp0"

start /high hlds.exe -console -game cstrike +port 27015 +maxplayers 32 +map de_dust2 +sv_lan 0 -pingboost 2 -sys_ticrate 1000 -autoupdate

pause

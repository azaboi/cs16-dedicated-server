@echo off
title CS 1.6 Dedicated Server - azaboi [Radmin VPN 1000 FPS]
color 0A
cls

echo ======================================================================
echo           COUNTER-STRIKE 1.6 DEDICATED SERVER [RADMIN VPN]
echo              Server Egasi: azaboi  ^|  Non-Steam + VIP Menu
echo ======================================================================
echo.

:: 1. Eski HLDS serverlarni tozalash
taskkill /f /im hlds.exe >nul 2>&1

:: Eski FastDL HTTP serverni tozalash (port 27016)
for /f "tokens=5" %%a in ('netstat -aon ^| findstr :27016 ^| findstr LISTENING') do taskkill /f /pid %%a >nul 2>&1

:: 2. CS 1.6 ochiq bo'lsa portni band qiladi — yopish
tasklist /fi "imagename eq cs.exe" 2>nul | findstr /i "cs.exe" >nul
if not errorlevel 1 (
    echo [!] CS 1.6 ochiq turgan ekan! Port bo'shatish uchun yopilmoqda...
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

set "RADMIN_IP=26.255.220.126"
set "LOCAL_IP=192.168.1.5"

cls
echo ======================================================================
echo           COUNTER-STRIKE 1.6 DEDICATED SERVER [RADMIN VPN]
echo            Server Egasi: azaboi  ^|  Non-Steam + VIP Menu
echo ======================================================================
echo.
echo   [!] DO'STLAR / OSHNALAR ULANISHI UCHUN (RADMIN VPN):
echo       ----------------------------------------------------
echo       connect %RADMIN_IP%:27015
echo       ----------------------------------------------------
echo       (Do'stlaringiz Radmin VPN dagi tarmog'ingizga qo'shilib,
echo        CS 1.6 konsolida shu manzilni yozadilar!)
echo.
echo   [!] O'ZINGIZ ULANISHINGIZ UCHUN:
echo       ----------------------------------------------------
echo       connect %RADMIN_IP%:27015   YOKI   connect 127.0.0.1:27015
echo       ----------------------------------------------------
echo.
echo   -----------------------------------------------------------
echo   O'YINGA KIRISH:
echo     1. Bu server oynasini yopmang!
echo     2. "KIRISH_OYINGA.bat" ni bosing yoki CS 1.6 ni oching
echo     3. Konsolda (~) yozing:
echo        setinfo _pw changeme
echo        name azaboi
echo        connect %RADMIN_IP%:27015
echo.
echo   [E] tugmasi    = Parashyut (Hamma uchun: ~3 soniyada silliq tushish)
echo   [Probel]       = Double/Multi Jump (Havoda qo'shimcha sakrash)
echo   [4] tugmasi    = Standart granatalar: Superconductor HE, Flashbang, Smoke
echo   [5] tugmasi    = Maxsus moslamalar: Heart (+50 HP), Molotov (Olov), C4 (/5 menyusi)
echo   [Kill Sound]   = First Blood, Double Kill, Triple, Monster, Godlike, Headshot!
echo   [Kill Chat]    = O'lim xabarlari, Tab franglar va mayit animatsiyasi
echo   [Win Music]    = Raund g'alabasi epik musiqalari (CT / TT)
echo   [Kartalar]     = de_dust2_2x2, de_dust2_2x2_xmas, awp_lego_2, $2000$, aim_pistols, fy_snow...
echo   [VIP Nabor]    = Faqat azaboi (Admin): 100%% No-Recoil + Zero Spread
echo   [Premium/Gold] = Do'stlar uchun: +10%% Dmg, 30%% Yaxshilangan Recoil & Spray
echo   [Avto O'q]     = Qurol bo'lsa magazin va barcha o'qlar FULL to'ldiriladi
echo   [FastDL]       = HTTP Tezkor Yuklash faol (Fayllar 0.5 soniyada yuklanadi!)
echo   /tiger         = AWP Tiger Fury (Sher na'rasi va olovli quvvat)
echo   /piss          = Hojat chiqarish (Piss oqimi va ko'lmak animatsiyasi)
echo   [VIP Menyu]    = /vip (chatda)
echo   Admin Menyu    = /menu (chatda)
echo   Yordam Menyu   = /help yoki /yordam (chatda)
echo   -----------------------------------------------------------
echo.
echo Server va FastDL ishga tushmoqda, kuting...
echo.

:: 3. FastDL HTTP Serverni ishga tushirish (port 27016 orqali internet tezligida yuklash)
start "CS 1.6 FastDL Server [HTTP]" /min python -m http.server 27016 --directory "%~dp0hlds"

cd /d "%~dp0hlds"

start /high hlds.exe -console -game cstrike +port 27015 +maxplayers 16 +map de_dust2 +sv_lan 0 -insecure -nomaster -pingboost 2 -sys_ticrate 1000

echo.
echo ======================================================================
echo SERVER ISHGA TUSHDI! (Radmin IP: %RADMIN_IP%:27015)
echo Bu oynani o'yin vaqtida yopmang.
echo ======================================================================
echo.
pause

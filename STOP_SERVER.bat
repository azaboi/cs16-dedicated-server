@echo off
title CS 1.6 Serverni to'xtatish
color 0C
echo Barcha ochiq HLDS server jarayonlari to'xtatilmoqda...
taskkill /f /im hlds.exe >nul 2>&1

:: FastDL HTTP serverni to'xtatish
for /f "tokens=5" %%a in ('netstat -aon ^| findstr :27016 ^| findstr LISTENING') do taskkill /f /pid %%a >nul 2>&1

echo Tayyor! Server va FastDL to'xtatildi, barcha portlar bo'shatildi.
timeout /t 2 >nul

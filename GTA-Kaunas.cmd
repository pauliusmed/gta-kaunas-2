@echo off
chcp 65001 >nul
title GTA Kaunas 2 - lietuviu kalba
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0GTA-Kaunas.ps1" %*

@echo off
title Editor de herois - Soulstones
cd /d "%~dp0"
python tools\editor_herois.py
if errorlevel 1 pause

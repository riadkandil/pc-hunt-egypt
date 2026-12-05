@echo off
rem Daily PC Hunt scrape (run hidden by the Windows task "PC Hunt daily scrape" via run_hidden.vbs), then export the
rem website and deploy it to Cloudflare Pages (https://pc-hunt-egypt.pages.dev).
rem Log: data\logs\<date>.log, console output: data\logs\task.out
cd /d "%~dp0"
set PY="%LOCALAPPDATA%\Microsoft\WindowsApps\python.exe"
echo ==== %date% %time% start >> "data\logs\task.out"
%PY% -X utf8 -m pchunt.scrape >> "data\logs\task.out" 2>&1
%PY% -X utf8 -m pchunt.export_site >> "data\logs\task.out" 2>&1 || goto :fail
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy_pages.ps1" >> "data\logs\task.out" 2>&1 || goto :fail
echo ==== %date% %time% published >> "data\logs\task.out"
exit /b 0
:fail
echo ==== %date% %time% export or deploy FAILED >> "data\logs\task.out"
exit /b 1

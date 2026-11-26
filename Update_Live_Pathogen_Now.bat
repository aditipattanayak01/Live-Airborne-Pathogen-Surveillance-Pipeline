@echo off
echo ========================================================
echo  FETCHING LIVE BIO-ATMOSPHERIC PATHOGEN TELEMETRY...
echo ========================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\fetch_live_pathogen_risk.ps1"
echo.
echo [DONE] Live viral aerosol risk data saved! Now click 'Refresh' in Power BI!
echo ========================================================
pause

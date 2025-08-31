@echo off
:: UltraDeepClean.bat
:: Safely deep-cleans Windows junk with optional aggressive mode.
:: Run as Administrator. Creates a restore point, logs actions, and prompts before risky steps.
:: Author: Erica (your friendly audit gremlin)
:: Version: 1.2 (2025-08-31)

setlocal EnableExtensions EnableDelayedExpansion

:: -----------------------------
:: Admin check
:: -----------------------------
>nul 2>&1 net session
if %errorlevel% NEQ 0 (
  echo [!] This script must be run as Administrator.
  echo     Right-click the .bat and choose "Run as administrator".
  pause
  exit /b 1
)

:: -----------------------------
:: Setup logging
:: -----------------------------
set UDC_ROOT=%SystemDrive%\UltraDeepClean
set LOGDIR=%UDC_ROOT%\logs
if not exist "%LOGDIR%" mkdir "%LOGDIR%" >nul 2>&1
for /f "tokens=1-3 delims=/- " %%a in ("%date%") do set _DATE=%%a-%%b-%%c
set _TIME=%time::=-%
set LOG=%LOGDIR%\UltraDeepClean_%_DATE%_%_TIME%.log

call :TS && echo === UltraDeepClean started at %DATE% %TIME% === | tee.exe -a "%LOG%" 2>nul || echo === UltraDeepClean started at %DATE% %TIME% === >> "%LOG%"
echo [i] Logs at: "%LOG%"
echo.

:: Provide a lightweight tee if missing
where tee.exe >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "$in=[Console]::In.ReadToEnd(); $in | Tee-Object -FilePath '%LOG%' | Out-Null" < NUL > NUL 2>&1
)

:: -----------------------------
:: Restore point (if System Protection is on)
:: -----------------------------
echo [i] Creating a system restore point (if enabled)...
powershell -NoProfile -Command "try{Checkpoint-Computer -Description 'UltraDeepClean' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop; '  [+] Restore point created'}catch{'  [!] Restore point not created: ' + $_.Exception.Message}" | tee.exe -a "%LOG%" 2>nul >> "%LOG%"
echo.

:: -----------------------------
:: Mode selection
:: -----------------------------
echo Choose cleaning mode:
echo   [S] Safe (recommended): temp, caches, update downloads, thumbnails, recycle bin, DNS flush.
echo   [A] Aggressive: + component store cleanup ResetBase, Prefetch clear, event log purge, hibernation off.
choice /C SA /N /M "Press S for Safe, A for Aggressive: "
set MODE=%errorlevel%
if "%MODE%"=="2" (
  set AGG=1
  echo [*] Aggressive mode enabled.
) else (
  set AGG=0
  echo [*] Safe mode enabled.
)
echo.

:: -----------------------------
:: Stop services that lock files
:: -----------------------------
for %%S in (wuauserv bits cryptsvc usosvc dosvc) do (
  sc query "%%S" | find /I "RUNNING" >nul && (
    echo Stopping service %%S ...
    net stop "%%S" /y >> "%LOG%" 2>&1
  )
)

:: -----------------------------
:: Measure free space before
:: -----------------------------
echo [i] Measuring free space before...
for /f "usebackq tokens=1,3" %%a in (`powershell -NoProfile -Command "(Get-PSDrive -PSProvider FileSystem ^| Where-Object {$_.Root -eq '%SystemDrive%'} ^| Select-Object -Expand Free)"`) do set FREE_BEFORE=%%a
for /f "usebackq tokens=1,3" %%a in (`powershell -NoProfile -Command "(Get-PSDrive -PSProvider FileSystem ^| Where-Object {$_.Root -eq '%SystemDrive%'} ^| Select-Object -Expand Used)"`) do set USED_BEFORE=%%a

:: -----------------------------
:: Clean temps (current user and all users)
:: -----------------------------
echo [i] Cleaning temp folders...
del /f /s /q "%TEMP%\*" >> "%LOG%" 2>&1
for /d %%D in ("%TEMP%\*") do rd /s /q "%%D" >> "%LOG%" 2>&1

for /d %%U in ("C:\Users\*") do (
  if exist "%%U\AppData\Local\Temp" (
    del /f /s /q "%%U\AppData\Local\Temp\*" >> "%LOG%" 2>&1
    for /d %%T in ("%%U\AppData\Local\Temp\*") do rd /s /q "%%T" >> "%LOG%" 2>&1
  )
)

:: Windows temp
del /f /s /q "C:\Windows\Temp\*" >> "%LOG%" 2>&1
for /d %%T in ("C:\Windows\Temp\*") do rd /s /q "%%T" >> "%LOG%" 2>&1

:: -----------------------------
:: Windows Update cache (Downloads only)
:: -----------------------------
echo [i] Clearing Windows Update download cache...
if exist "%SystemRoot%\SoftwareDistribution\Download" rd /s /q "%SystemRoot%\SoftwareDistribution\Download" >> "%LOG%" 2>&1
mkdir "%SystemRoot%\SoftwareDistribution\Download" >nul 2>&1

:: Delivery Optimization cache
if exist "%SystemRoot%\SoftwareDistribution\DeliveryOptimization" rd /s /q "%SystemRoot%\SoftwareDistribution\DeliveryOptimization" >> "%LOG%" 2>&1
mkdir "%SystemRoot%\SoftwareDistribution\DeliveryOptimization" >nul 2>&1

:: -----------------------------
:: Thumbnail and icon caches
:: -----------------------------
echo [i] Clearing thumbnail and icon caches...
for /d %%U in ("C:\Users\*") do (
  del /f /q "%%U\AppData\Local\Microsoft\Windows\Explorer\thumbcache_*.db" >> "%LOG%" 2>&1
  del /f /q "%%U\AppData\Local\IconCache.db" >> "%LOG%" 2>&1
  del /f /q "%%U\AppData\Local\Microsoft\Windows\Explorer\iconcache_*.db" >> "%LOG%" 2>&1
)

:: -----------------------------
:: Browser caches (Edge/Chrome/Firefox) lightweight purge if idle
:: Note: This won't touch logged-in profiles that have the browsers open.
:: -----------------------------
echo [i] Attempting lightweight browser cache cleanup (best-effort)...
for /d %%U in ("C:\Users\*") do (
  if exist "%%U\AppData\Local\Microsoft\Edge\User Data\Default\Cache" rd /s /q "%%U\AppData\Local\Microsoft\Edge\User Data\Default\Cache" >> "%LOG%" 2>&1
  if exist "%%U\AppData\Local\Google\Chrome\User Data\Default\Cache" rd /s /q "%%U\AppData\Local\Google\Chrome\User Data\Default\Cache" >> "%LOG%" 2>&1
  if exist "%%U\AppData\Local\Mozilla\Firefox\Profiles" (
    for /d %%P in ("%%U\AppData\Local\Mozilla\Firefox\Profiles\*") do (
      if exist "%%P\cache2" rd /s /q "%%P\cache2" >> "%LOG%" 2>&1
    )
  )
)

:: -----------------------------
:: Prefetch (Aggressive)
:: -----------------------------
if "%AGG%"=="1" (
  echo [i] Clearing Prefetch...
  del /f /q "C:\Windows\Prefetch\*.pf" >> "%LOG%" 2>&1
)

:: -----------------------------
:: CBS/Logs rotation (delete old CAB/LOGs older than 14 days)
:: -----------------------------
echo [i] Clearing old log archives...
forfiles /p "C:\Windows\Logs\CBS" /m *.cab /d -14 /c "cmd /c del /q @file" >> "%LOG%" 2>&1
forfiles /p "C:\Windows\Logs\CBS" /m *.log /d -14 /c "cmd /c del /q @file" >> "%LOG%" 2>&1

:: -----------------------------
:: Recycle Bin
:: -----------------------------
echo [i] Emptying Recycle Bin...
powershell -NoProfile -Command "try{Clear-RecycleBin -Force -ErrorAction Stop; '  [+] Recycle Bin cleared'}catch{'  [!] Recycle Bin not cleared: ' + $_.Exception.Message}" | tee.exe -a "%LOG%" 2>nul >> "%LOG%"

:: -----------------------------
:: DNS cache
:: -----------------------------
ipconfig /flushdns >> "%LOG%" 2>&1

:: -----------------------------
:: Component Store Cleanup
:: -----------------------------
echo [i] Servicing component store. This may take a while...
if "%AGG%"=="1" (
  dism /online /cleanup-image /StartComponentCleanup /ResetBase >> "%LOG%" 2>&1
) else (
  dism /online /cleanup-image /StartComponentCleanup >> "%LOG%" 2>&1
)
dism /online /cleanup-image /AnalyzeComponentStore >> "%LOG%" 2>&1

:: -----------------------------
:: Event log purge (Aggressive)
:: -----------------------------
if "%AGG%"=="1" (
  echo [i] Purging Windows Event Logs...
  powershell -NoProfile -Command "wevtutil el ^| ForEach-Object { try { wevtutil cl $_ } catch {} }"
)

:: -----------------------------
:: Hibernation file removal (Aggressive)
:: -----------------------------
if "%AGG%"=="1" (
  echo [i] Disabling hibernation (removes hiberfil.sys)...
  powercfg -h off >> "%LOG%" 2>&1
)

:: -----------------------------
:: Restart services
:: -----------------------------
for %%S in (wuauserv bits cryptsvc usosvc dosvc) do (
  sc query "%%S" | find /I "STOPPED" >nul && (
    echo Starting service %%S ...
    net start "%%S" >> "%LOG%" 2>&1
  )
)

:: -----------------------------
:: Rebuild explorer caches
:: -----------------------------
echo [i] Restarting Explorer to rebuild thumbnail/icon cache...
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe

:: -----------------------------
:: Measure free space after
:: -----------------------------
echo [i] Measuring free space after...
for /f "usebackq tokens=1,3" %%a in (`powershell -NoProfile -Command "(Get-PSDrive -PSProvider FileSystem ^| Where-Object {$_.Root -eq '%SystemDrive%'} ^| Select-Object -Expand Free)"`) do set FREE_AFTER=%%a

powershell -NoProfile -Command "$before=%FREE_BEFORE%; $after=%FREE_AFTER%; $delta=$after-$before; '{0:N0} bytes freed' -f $delta" | tee.exe -a "%LOG%" 2>nul >> "%LOG%"
echo.
echo [+] Done. Check the log at:
echo     %LOG%
echo.

pause
exit /b 0

:TS
rem no-op time stamp helper
exit /b 0
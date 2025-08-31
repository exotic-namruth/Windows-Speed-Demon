@echo off
:: ╔══════════════════════════════════════════════════════════════╗
:: ║                Windows Laptop Deep Cleaner 2025             ║
:: ║                                                              ║
:: ║  🚀 TURBO-BOOST YOUR SLOW LAPTOP 🚀                         ║
:: ║                                                              ║
:: ║  💻 Developed by: NAMRUTH                                    ║
:: ║  ⚡ Version: 2.0 EXTREME EDITION                             ║
:: ║  📅 Build Date: 2023-05-21                                  ║
:: ║                                                              ║
:: ║  ⚠️  Run as Administrator for maximum power!                 ║
:: ╚══════════════════════════════════════════════════════════════╝

setlocal EnableExtensions EnableDelayedExpansion

:: Color coding for better visibility
set "RED=[91m"
set "GREEN=[92m"
set "YELLOW=[93m"
set "BLUE=[94m"
set "CYAN=[96m"
set "NC=[0m"

:: -----------------------------
:: Admin check with style
:: -----------------------------
>nul 2>&1 net session
if %errorlevel% NEQ 0 (
  echo %RED%[!] ADMIN REQUIRED%NC%
  echo     Right-click this .bat file and choose "Run as administrator"
  echo     This script needs admin rights to clean system files properly.
  pause
  exit /b 1
)

echo.
echo %CYAN%╔════════════════════════════════════════════════════════════════╗%NC%
echo %CYAN%║                                                                ║%NC%
echo %CYAN%║    🚀 WINDOWS LAPTOP TURBO CLEANER 🚀                         ║%NC%
echo %CYAN%║                                                                ║%NC%
echo %CYAN%║    💻 Coded by: NAMRUTH - The Performance Wizard              ║%NC%
echo %CYAN%║    ⚡ Mission: Transform your snail into a racing horse!       ║%NC%
echo %CYAN%║                                                                ║%NC%
echo %CYAN%╚════════════════════════════════════════════════════════════════╝%NC%
echo.
echo %YELLOW%⚡ INITIALIZING TURBO BOOST SEQUENCE... ⚡%NC%
timeout /t 2 >nul
echo.

:: -----------------------------
:: Setup enhanced logging
:: -----------------------------
set UDC_ROOT=%SystemDrive%\WindowsCleaner
set LOGDIR=%UDC_ROOT%\logs
if not exist "%LOGDIR%" mkdir "%LOGDIR%" >nul 2>&1

for /f "tokens=1-3 delims=/- " %%a in ("%date%") do set _DATE=%%c-%%a-%%b
set _TIME=%time::=-%
set _TIME=%_TIME: =0%
set LOG=%LOGDIR%\DeepClean_%_DATE%_%_TIME%.log

echo %GREEN%[i] Starting cleanup session...%NC%
echo === Windows Deep Clean started at %DATE% %TIME% === >> "%LOG%"
echo [i] Log file: %LOG%
echo.

:: -----------------------------
:: System info gathering
:: -----------------------------
echo %BLUE%[i] Gathering system information...%NC%
echo === SYSTEM INFO === >> "%LOG%"
systeminfo | findstr /C:"OS Name" /C:"Total Physical Memory" /C:"Available Physical Memory" >> "%LOG%"
echo. >> "%LOG%"

:: -----------------------------
:: Create restore point
:: -----------------------------
echo %BLUE%[i] Creating system restore point...%NC%
powershell -NoProfile -Command "try{Checkpoint-Computer -Description 'Pre-DeepClean Backup' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop; Write-Host '  [+] Restore point created successfully' -ForegroundColor Green}catch{Write-Host '  [!] Could not create restore point: ' -NoNewline -ForegroundColor Yellow; Write-Host $_.Exception.Message -ForegroundColor Red}" 2>&1 | tee -a "%LOG%"
echo.

:: -----------------------------
:: Mode selection with better interface
:: -----------------------------
echo %YELLOW%Choose your cleaning intensity:%NC%
echo.
echo   %GREEN%[S] SAFE MODE%NC% (Recommended for work laptops)
echo       - Temp files, browser caches, thumbnails
echo       - Windows Update downloads, recycle bin
echo       - DNS cache, basic system cleanup
echo.
echo   %RED%[A] AGGRESSIVE MODE%NC% (Maximum cleanup)
echo       - Everything in Safe mode PLUS:
echo       - Component store cleanup with ResetBase
echo       - Prefetch clearing, event log purge
echo       - Hibernation disable, deeper system cleanup
echo.
choice /C SA /N /M "Press S for Safe, A for Aggressive: "
set MODE=%errorlevel%

if "%MODE%"=="2" (
  set AGG=1
  echo %RED%[*] AGGRESSIVE MODE ACTIVATED%NC%
  echo     Warning: This will do deeper cleanup but is more thorough.
) else (
  set AGG=0
  echo %GREEN%[*] SAFE MODE ACTIVATED%NC%
  echo     Perfect choice for a work laptop handover.
)
echo.
echo === MODE: %MODE% === >> "%LOG%"

:: -----------------------------
:: Pre-cleanup: Stop interfering services
:: -----------------------------
echo %BLUE%[i] Temporarily stopping services that might interfere...%NC%
set SERVICES=wuauserv bits cryptsvc usosvc dosvc superfetch sysmain
for %%S in (%SERVICES%) do (
  sc query "%%S" 2>nul | find /I "RUNNING" >nul && (
    echo   Stopping %%S...
    net stop "%%S" /y >> "%LOG%" 2>&1
  )
)
echo.

:: -----------------------------
:: Measure initial disk space
:: -----------------------------
echo %BLUE%[i] Measuring disk space before cleanup...%NC%
for /f "tokens=1" %%a in ('powershell -NoProfile -Command "([math]::Round((Get-PSDrive -PSProvider FileSystem | Where-Object {$_.Root -eq '%SystemDrive%\'}).Free/1GB,2))"') do set FREE_BEFORE=%%a
for /f "tokens=1" %%a in ('powershell -NoProfile -Command "([math]::Round((Get-PSDrive -PSProvider FileSystem | Where-Object {$_.Root -eq '%SystemDrive%\'}).Used/1GB,2))"') do set USED_BEFORE=%%a
echo   Free space before: %FREE_BEFORE% GB
echo === BEFORE: %FREE_BEFORE% GB free === >> "%LOG%"
echo.

:: -----------------------------
:: Core Cleaning Operations
:: -----------------------------

:: Temp files cleanup
echo %GREEN%[1/10] Cleaning temporary files...%NC%
echo Cleaning temporary files... >> "%LOG%"

:: Current user temp
del /f /s /q "%TEMP%\*" >nul 2>&1
for /d %%D in ("%TEMP%\*") do rd /s /q "%%D" >nul 2>&1

:: All user profiles temp
for /d %%U in ("C:\Users\*") do (
  if exist "%%U\AppData\Local\Temp" (
    del /f /s /q "%%U\AppData\Local\Temp\*" >nul 2>&1
    for /d %%T in ("%%U\AppData\Local\Temp\*") do rd /s /q "%%T" >nul 2>&1
  )
)

:: Windows temp
del /f /s /q "C:\Windows\Temp\*" >nul 2>&1
for /d %%T in ("C:\Windows\Temp\*") do rd /s /q "%%T" >nul 2>&1

:: Recent files cleanup
for /d %%U in ("C:\Users\*") do (
  if exist "%%U\AppData\Roaming\Microsoft\Windows\Recent" (
    del /f /q "%%U\AppData\Roaming\Microsoft\Windows\Recent\*" >nul 2>&1
  )
)

echo   %GREEN%✓ Temporary files cleaned%NC%

:: Windows Update downloads
echo %GREEN%[2/10] Clearing Windows Update cache...%NC%
echo Clearing Windows Update cache... >> "%LOG%"
if exist "%SystemRoot%\SoftwareDistribution\Download" (
  rd /s /q "%SystemRoot%\SoftwareDistribution\Download" >nul 2>&1
  mkdir "%SystemRoot%\SoftwareDistribution\Download" >nul 2>&1
)
if exist "%SystemRoot%\SoftwareDistribution\DeliveryOptimization" (
  rd /s /q "%SystemRoot%\SoftwareDistribution\DeliveryOptimization" >nul 2>&1
)
echo   %GREEN%✓ Update cache cleared%NC%

:: Thumbnail and icon caches
echo %GREEN%[3/10] Clearing thumbnail and icon caches...%NC%
echo Clearing thumbnail and icon caches... >> "%LOG%"
for /d %%U in ("C:\Users\*") do (
  del /f /q "%%U\AppData\Local\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
  del /f /q "%%U\AppData\Local\IconCache.db" >nul 2>&1
  del /f /q "%%U\AppData\Local\Microsoft\Windows\Explorer\iconcache_*.db" >nul 2>&1
)
echo   %GREEN%✓ Thumbnail caches cleared%NC%

:: Browser caches (best effort)
echo %GREEN%[4/10] Cleaning browser caches...%NC%
echo Cleaning browser caches... >> "%LOG%"
for /d %%U in ("C:\Users\*") do (
  :: Edge
  if exist "%%U\AppData\Local\Microsoft\Edge\User Data\Default\Cache" (
    rd /s /q "%%U\AppData\Local\Microsoft\Edge\User Data\Default\Cache" >nul 2>&1
  )
  :: Chrome
  if exist "%%U\AppData\Local\Google\Chrome\User Data\Default\Cache" (
    rd /s /q "%%U\AppData\Local\Google\Chrome\User Data\Default\Cache" >nul 2>&1
  )
  :: Firefox
  if exist "%%U\AppData\Local\Mozilla\Firefox\Profiles" (
    for /d %%P in ("%%U\AppData\Local\Mozilla\Firefox\Profiles\*") do (
      if exist "%%P\cache2" rd /s /q "%%P\cache2" >nul 2>&1
    )
  )
)
echo   %GREEN%✓ Browser caches cleaned%NC%

:: System file checker
echo %GREEN%[5/10] Running system file check...%NC%
echo Running SFC scan... >> "%LOG%"
sfc /scannow >> "%LOG%" 2>&1
echo   %GREEN%✓ System files checked%NC%

:: Disk cleanup utility
echo %GREEN%[6/10] Running Windows Disk Cleanup...%NC%
echo Running Disk Cleanup... >> "%LOG%"
cleanmgr /sagerun:1 /verylowdisk >> "%LOG%" 2>&1
echo   %GREEN%✓ Disk cleanup completed%NC%

:: Recycle bin
echo %GREEN%[7/10] Emptying Recycle Bin...%NC%
echo Emptying Recycle Bin... >> "%LOG%"
powershell -NoProfile -Command "try{Clear-RecycleBin -Force -ErrorAction Stop; Write-Host '  [+] Recycle Bin emptied' -ForegroundColor Green}catch{Write-Host '  [!] Recycle Bin issue: ' -NoNewline -ForegroundColor Yellow; Write-Host $_.Exception.Message -ForegroundColor Red}" >> "%LOG%"

:: DNS flush
echo %GREEN%[8/10] Flushing DNS cache...%NC%
echo Flushing DNS cache... >> "%LOG%"
ipconfig /flushdns >> "%LOG%" 2>&1
echo   %GREEN%✓ DNS cache flushed%NC%

:: Component store cleanup
echo %GREEN%[9/10] Component store cleanup (this takes time)...%NC%
echo Component store cleanup... >> "%LOG%"
if "%AGG%"=="1" (
  echo   %YELLOW%Running aggressive component cleanup...%NC%
  dism /online /cleanup-image /StartComponentCleanup /ResetBase >> "%LOG%" 2>&1
) else (
  dism /online /cleanup-image /StartComponentCleanup >> "%LOG%" 2>&1
)

:: -----------------------------
:: Aggressive-only operations
:: -----------------------------
if "%AGG%"=="1" (
  :: Prefetch
  echo %RED%[AGGRESSIVE] Clearing Prefetch...%NC%
  echo Clearing Prefetch... >> "%LOG%"
  del /f /q "C:\Windows\Prefetch\*.pf" >nul 2>&1
  
  :: Event logs
  echo %RED%[AGGRESSIVE] Purging Event Logs...%NC%
  echo Purging Event Logs... >> "%LOG%"
  powershell -NoProfile -Command "Get-WinEvent -ListLog * | Where-Object {$_.RecordCount -gt 0} | ForEach-Object {try{wevtutil cl $_.LogName}catch{}}" >> "%LOG%" 2>&1
  
  :: Hibernation
  echo %RED%[AGGRESSIVE] Disabling hibernation...%NC%
  echo Disabling hibernation... >> "%LOG%"
  powercfg -h off >> "%LOG%" 2>&1
  
  :: Memory dumps
  echo %RED%[AGGRESSIVE] Removing memory dumps...%NC%
  del /f /q "C:\Windows\MEMORY.DMP" >nul 2>&1
  del /f /q "C:\Windows\Minidump\*" >nul 2>&1
)

:: Performance optimization
echo %GREEN%[10/10] Final optimizations...%NC%
echo Final optimizations... >> "%LOG%"

:: Restart stopped services
echo %BLUE%[i] Restarting essential services...%NC%
for %%S in (%SERVICES%) do (
  sc query "%%S" 2>nul | find /I "STOPPED" >nul && (
    echo   Starting %%S...
    net start "%%S" >> "%LOG%" 2>&1
  )
)

:: Restart Explorer for fresh caches
echo %BLUE%[i] Refreshing Windows Explorer...%NC%
taskkill /f /im explorer.exe >nul 2>&1
timeout /t 2 >nul
start explorer.exe

:: -----------------------------
:: Final measurements and summary
:: -----------------------------
echo.
echo %CYAN%Calculating space freed...%NC%
for /f "tokens=1" %%a in ('powershell -NoProfile -Command "([math]::Round((Get-PSDrive -PSProvider FileSystem | Where-Object {$_.Root -eq '%SystemDrive%\'}).Free/1GB,2))"') do set FREE_AFTER=%%a

powershell -NoProfile -Command "$before=%FREE_BEFORE%; $after=%FREE_AFTER%; $freed=[math]::Round($after-$before,2); Write-Host ''; Write-Host 'CLEANUP SUMMARY:' -ForegroundColor Cyan; Write-Host '  Before: '$before' GB free' -ForegroundColor Yellow; Write-Host '  After:  '$after' GB free' -ForegroundColor Yellow; Write-Host '  Freed:  '$freed' GB' -ForegroundColor Green; Write-Host ''; if($freed -gt 0){Write-Host 'SUCCESS: Laptop should run faster now!' -ForegroundColor Green}else{Write-Host 'Note: Minimal space freed, but caches cleared for better performance' -ForegroundColor Yellow}" | tee -a "%LOG%" 2>nul

echo === CLEANUP COMPLETED === >> "%LOG%"
echo.
echo %GREEN%[+] 🎯 MISSION ACCOMPLISHED! 🎯%NC%
echo.
echo %CYAN%╔════════════════════════════════════════════════════════════════╗%NC%
echo %CYAN%║  🏆 LAPTOP TRANSFORMATION COMPLETE! 🏆                        ║%NC%
echo %CYAN%║                                                                ║%NC%
echo %CYAN%║  Your laptop has been TURBOCHARGED by NAMRUTH's cleaner!      ║%NC%
echo %CYAN%║  From 🐌 snail speed to 🐎 racing horse performance!           ║%NC%
echo %CYAN%╚════════════════════════════════════════════════════════════════╝%NC%
echo.
echo %BLUE%Next steps for the laptop:%NC%
echo   1. Restart the computer for best results
echo   2. Consider updating drivers and Windows
echo   3. Check startup programs (msconfig)
echo   4. Run Windows Update after restart
echo.
echo %CYAN%Full log saved to:%NC%
echo   %LOG%
echo.

:: Optional: Open system performance info
choice /C YN /N /M "Want to see system performance info? (Y/N): "
if errorlevel 2 goto :skip_perf
if errorlevel 1 (
  echo.
  echo %CYAN%System Performance Summary:%NC%
  powershell -NoProfile -Command "Get-ComputerInfo | Select-Object TotalPhysicalMemory,CsProcessors,WindowsVersion | Format-List"
)

:skip_perf
echo.
echo.
echo %GREEN%💫 Thanks for using NAMRUTH's Turbo Cleaner! 💫%NC%
echo %YELLOW%Your laptop is now ready to conquer any work challenge!%NC%
echo.
echo %CYAN%═══════════════════════════════════════════════════════════════%NC%
echo %CYAN%  🚀 NAMRUTH - Making slow laptops fast since 2023! 🚀%NC%
echo %CYAN%═══════════════════════════════════════════════════════════════%NC%
pause
exit /b 0
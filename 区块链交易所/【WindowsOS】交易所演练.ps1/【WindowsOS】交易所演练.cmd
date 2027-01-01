@echo off
rem Keep this ASCII launcher with its matching PowerShell implementation.
setlocal DisableDelayedExpansion
set "entry=%~dpn0.ps1"
set "engine=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "engine=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%entry%" goto missing
if not exist "%engine%" goto missing
"%engine%" -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%entry%" %*
set "result=%errorlevel%"
goto finish

:missing
>&2 echo Missing Windows PowerShell or the matching .ps1 file. See README.md.
set "result=2"

:finish
if "%~1"=="" if not "%result%"=="130" pause
endlocal & exit /b %result%

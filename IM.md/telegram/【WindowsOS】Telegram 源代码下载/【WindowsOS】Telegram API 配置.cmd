@echo off
rem Only a fixed help switch is forwarded. Credentials are prompted in the console.
setlocal DisableDelayedExpansion
set "entry=%~dpn0.ps1"
set "engine=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "engine=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%entry%" goto missing
if not exist "%engine%" goto missing
if /i "%~1"=="-Help" goto help
if not "%~1"=="" goto usage
"%engine%" -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%entry%"
set "result=%errorlevel%"
pause
goto finish
:help
"%engine%" -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%entry%" -Help
set "result=%errorlevel%"
goto finish
:usage
>&2 echo Run without arguments or use -Help. Never pass credentials on the command line.
set "result=2"
goto finish
:missing
>&2 echo Missing Windows PowerShell or the matching .ps1 file. See README.md.
set "result=2"
if "%~1"=="" pause
:finish
endlocal & exit /b %result%

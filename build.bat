@echo off
echo =========================================
echo  Building Super Mario Bros (Assembly)
echo =========================================
echo.

:: 1. Try to find Visual Studio installation path
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
set "VS_PATH="

if not exist "%VSWHERE%" goto check_ml
for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VS_PATH=%%i"

if "%VS_PATH%"=="" goto check_ml

:: 2. Initialize Visual Studio environment for the current script
if exist "%VS_PATH%\VC\Auxiliary\Build\vcvars32.bat" (
    echo Initializing Visual Studio Developer Command Prompt...
    call "%VS_PATH%\VC\Auxiliary\Build\vcvars32.bat" >nul
)

:check_ml
:: 3. Verify that MASM is available
where ml >nul 2>nul
if errorlevel 1 (
    echo [ERROR] 'ml.exe' (MASM) not found!
    echo Please run this script from the "x86 Native Tools Command Prompt for VS".
    pause
    exit /b 1
)

echo.
echo Assembling...
ml /nologo /c /Zd /coff /I"C:\Irvine" Mario.asm
if errorlevel 1 (
    echo.
    echo [ERROR] Assembly failed! Please check syntax and paths.
    pause
    exit /b 1
)

echo.
echo Linking...
Link /nologo /SUBSYSTEM:CONSOLE /LIBPATH:"C:\Irvine" Mario.obj Irvine32.lib kernel32.lib winmm.lib User32.lib
if errorlevel 1 (
    echo.
    echo [ERROR] Linking failed! Make sure C:\Irvine\Irvine32.lib exists.
    pause
    exit /b 1
)

echo.
echo [SUCCESS] Build completed! You can now run the game.
echo Executing run.bat...
echo.
call run.bat

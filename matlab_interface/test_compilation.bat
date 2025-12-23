@echo off
echo Testing Quartus Compilation for MATLAB Interface Project
echo =======================================================

REM Check if Quartus is installed
quartus_sh --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Quartus is not found in PATH
    echo Please install Quartus Prime or add it to your PATH
    pause
    exit /b 1
)

echo Quartus found. Starting compilation test...

REM Run synthesis
echo Running synthesis...
quartus_map matlab_interface
if errorlevel 1 (
    echo ERROR: Synthesis failed
    pause
    exit /b 1
)

REM Run fitter
echo Running fitter...
quartus_fit matlab_interface
if errorlevel 1 (
    echo ERROR: Fitter failed
    pause
    exit /b 1
)

REM Run assembler
echo Running assembler...
quartus_asm matlab_interface
if errorlevel 1 (
    echo ERROR: Assembler failed
    pause
    exit /b 1
)

REM Run timing analysis
echo Running timing analysis...
quartus_sta matlab_interface
if errorlevel 1 (
    echo ERROR: Timing analysis failed
    pause
    exit /b 1
)

echo =======================================================
echo SUCCESS: All compilation steps completed successfully!
echo Project is ready for programming to DE10 board.
echo =======================================================
pause

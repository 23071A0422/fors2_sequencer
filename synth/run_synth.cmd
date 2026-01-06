@echo off
echo Running Yosys Synthesis...
yosys -s yosys.ys

if %errorlevel% neq 0 (
    echo Yosys Synthesis Failed!
    exit /b %errorlevel%
)

echo Synthesis Successful. JSON netlist generated.
echo (Skipping Place & Route as no physical constraints are defined)
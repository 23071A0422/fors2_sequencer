@echo off
echo Compiling...
iverilog -o sim/fors2_sim.vvp rtl/wb_slave.v rtl/exposure_timer.v rtl/ccd_fsm.v rtl/lvds_timing.v rtl/top.v sim/tb_top.v

if %errorlevel% neq 0 (
    echo Compilation Failed!
    exit /b %errorlevel%
)

echo Running Simulation...
vvp sim/fors2_sim.vvp

echo Opening Waves...
gtkwave sim/waves.vcd
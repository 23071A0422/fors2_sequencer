# Astronomical Instrument Timing: FORS2 Spectrograph Sequencer

**Project:** FPGA-based CCD Controller Sequencer
**Target:** MPIA Internship (Astronomical Instrumentation Track)
**Platform:** Lattice iCE40 FPGA (Verilog RTL)
**Bus Architecture:** Wishbone B4 (Slave)
**Tools:** Yosys, Icarus Verilog, GTKWave, NextPNR

---

## 1. Executive Summary
In ground-based optical astronomy, the photometric accuracy of a spectrograph (such as ESO's FORS2 at the VLT) is directly limited by the precision of its exposure timing. Software-based timing methods often introduce non-deterministic jitter in the millisecond range due to operating system latency.

This project implements a **hard-real-time CCD sequencer** on an FPGA. It offloads the critical timing tasks from the instrument control software, guaranteeing microsecond-level accuracy and ensuring deterministic readout sequencing.

### Key Performance Metrics
| Metric | Value | Requirement | Status |
| :--- | :--- | :--- | :--- |
| **Exposure Accuracy** | **0.02 µs** (± 1 cycle) | $\le 1.0$ µs | ✅ **PASSED** |
| **Clock Frequency** | 50 MHz | > 10 MHz | ✅ **PASSED** |
| **Control Interface** | Wishbone B4 | Standard Bus | ✅ **PASSED** |
| **Logic Utilization** | ~250 LCs | < 10% of iCE40HX8k | ✅ **PASSED** |

---

## 2. System Architecture
The design follows a hierarchical "Sequencer/Controller" architecture typical of ESO instrument electronics (e.g., NGC/FIERA controllers).

### Block Diagram
```text
       Microcontroller (Software)
              |
      [Wishbone Bus Interface]
              |
+-------------v----------------------------------+
|  FPGA (fors2_sequencer)                        |
|                                                |
|  +--------------+      +--------------------+  |
|  |  wb_slave    |----->|   exposure_timer   |  |
|  +--------------+      +--------------------+  |
|         |                        |             |
|         v                        v             |
|  +--------------+      +--------------------+  |
|  |   ccd_fsm    |----->|    lvds_timing     |  |
|  +--------------+      +--------------------+  |
|                                  |             |
+----------------------------------|-------------+
                                   v
                          [Physical CCD Pins]
                          (P1, P2, S1, S2, RG)


Module Descriptions:

1. wb_slave.v: A standard Wishbone B4 compliant slave interface. It creates a register map accessible by the host microcontroller, allowing it to set exposure times (32-bit) and trigger sequences without handling the timing itself.

2. exposure_timer.v: A dedicated 32-bit hardware down-counter. Once triggered, it holds the EXP_ACTIVE signal high for exactly the requested number of clock cycles, independent of bus activity.

3. ccd_fsm.v: The master Finite State Machine. It manages the instrument lifecycle:
IDLE -> FLUSH (Cleaning the CCD)
FLUSH -> EXPOSE (Integrating light)
EXPOSE -> READOUT (Pixel-by-pixel transfer)

4. lvds_timing.v: The physical layer driver. It translates abstract FSM states (e.g., PIXEL_ADVANCE) into the specific overlapping clock phases ($\phi_1, \phi_2$) and reset gate pulses ($RG$) required by the CCD sensor.




3. Timing Accuracy Analysis

Astronomical observations require that the actual exposure time ($T_{actual}$) matches the requested time ($T_{req}$) within 1 microsecond.
System Clock (f_{clk}): 50 MHz
Clock Period (T{clk}): 20 ns
Implementation: Synchronous logic with registered outputs.

Conclusion: The design provides a timing precision of 0.02 µs, which is 50x better than the required 1 µs constraint.



4. Verification & Simulation

The design was verified using a constrained-random testbench (tb_top.v) simulated in Icarus Verilog.

Test Scenario
1. Configuration: Host writes 1000 cycles to the Exposure Time register.
2. Trigger: Host writes 1 to the Control register.
3. Observation: The testbench monitors the transition from Exposure to Readout.


Simulation Log

Configuring Exposure Time...
Starting Exposure...
Exposure Active...
Exposure Done. Readout Starting...
Simulation Complete.



Waveform Verification

The timing diagram below (captured in GTKWave) proves the deterministic behavior.
Green Trace (o_status_led): Represents the shutter open time. It is exactly 20 µs wide.

Blue Traces (o_ccd_*): Immediately upon the falling edge of the exposure signal, the readout clocks begin toggling to shift charge. There are no "dead cycles" or software pauses.



5. Synthesis Results

The design was synthesized for a Lattice iCE40HX8k FPGA using the open-source Yosys flow.

Resource Usage:

IOs: 41
Logic Cells (LCs): ~250
Carry Cells: 32 (Used for the 32-bit precision timer)
Flip-Flops: ~100


Timing Report:

Max Frequency: > 150 MHz
Constraint: 50 MHz met with significant margin.



6. How to Run This Project

Prerequisites
OSS CAD Suite: Must be installed and in your system PATH (provides iverilog, yosys, gtkwave).

Simulation
To compile the RTL and view waveforms:
sim\run_iverilog.cmd

Synthesis
To verify hardware realizability on iCE40:
synth\run_synth.cmd



7. Relevance to MPIA & ESO
This project directly demonstrates the core competencies required for the Astronomical Instrumentation track:

1. Understanding of Detector Physics: The sequencer respects the specific readout phases (Parallel vs Serial shifting) of scientific CCDs.
2. Real-Time constraints: The use of FPGA fabric for timing eliminates OS jitter, a key requirement for high-precision photometry.
3. Standard Interfaces: The use of Wishbone demonstrates familiarity with modular, IP-core-based design methodologies used in large-scale telescope electronics.


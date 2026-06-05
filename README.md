# AMBA AHB Protocol: Master & Slave Implementation

![AHB Protocol](https://img.shields.io/badge/Protocol-AMBA_AHB-blue)
![Language](https://img.shields.io/badge/Language-Verilog-green)
![Simulation](https://img.shields.io/badge/Simulation-Icarus_|_Vivado_|_Xcelium-orange)

## Overview
This project contains a Verilog RTL implementation of the AMBA Advanced High-Performance Bus (AHB) protocol. 

The design includes an AHB Master supporting 4-beat incrementing (INCR4) and wrapping (WRAP4) bursts. To handle system-level integration, the Master utilizes an internal FIFO buffer for data decoupling. The included 256-word AHB Slave demonstrates zero-wait-state memory access with standard pipelined address and data phases.

## Features
* **Pipeline Compliance:** Separates the Address Phase and Data Phase per the AHB specification.
* **FIFO Integration:** 15-word deep buffer to manage data prior to bus initiation.
* **Burst Behaviors:** Dedicated modules for sequential and boundary-wrapping logic.
* **Protocol Monitoring:** Standard generation of `HTRANS` (IDLE, NONSEQ, SEQ) and monitoring of `HREADY`.

## Repository Structure

    AHB_Master_Design/
    ├── src/                        # RTL Design Files
    │   ├── master_ahb_incr.v       
    │   ├── master_ahb_wrap.v       
    │   └── slave_ahb_memory.v      
    ├── tb/                         # Verification Environment
    │   └── tb_ahb_master.v         
    └── docs/                       # Documentation & Waveforms
        ├── AHB_Presentation.html   
        ├── block_diagram.png       
        ├── fsm_state.png           
        ├── math_logic.png          
        ├── incr4_waveform.png      
        └── wrap4_waveform.png      

---

## Simulation Setup

The testbench can be run using standard Verilog simulators. 

### EDA Playground (Web)
1. Navigate to EDA Playground.
2. Paste the contents of the `/src` directory into the Design window.
3. Paste `tb/tb_ahb_master.v` into the Testbench window.
4. Select Icarus Verilog, enable "Open EPWave after run", and execute.

### Local Simulators (Vivado / Xcelium)
* **Xilinx Vivado:** Create a new project, add `/src` files as Design Sources and `/tb` as a Simulation Source. Run Behavioral Simulation.
* **Cadence Xcelium:** From the project root, run:
  `xrun src/*.v tb/*.v -access +rwc -gui`

---

## Verification Guide

The provided testbench allows for manual waveform verification of the AHB standard.

### Verifying INCR4 Mode
The testbench defaults to `master_ahb_incr` starting at address `0x0`.
* **Address Sequence:** `HADDR` should increment by 4 bytes: `0x0 -> 0x4 -> 0x8 -> 0xC`.
* **Pipeline Timing:** `HWDATA` must appear exactly one clock cycle after the corresponding address is driven on `HADDR`.
* **HTRANS States:** The first beat must be `2'b10` (NONSEQ), followed by three beats of `2'b11` (SEQ).

### Verifying WRAP4 Mode
To test boundary-wrapping logic, edit `tb/tb_ahb_master.v`:
1. Change the DUT instantiation from `master_ahb_incr` to `master_ahb_wrap`.
2. Change `addr_top` from `32'h0000_0000` to `32'h0000_0008`.
* **Wrap Logic:** The sequence should execute as `0x8 -> 0xC -> 0x0 -> 0x4`. Verify that at `0xC`, the address wraps back to `0x0` (the 16-byte boundary) instead of advancing to `0x10`.

### General Protocol Checklist
* **HREADY:** The Master must delay address advancement if `HREADY` is low.
* **HWRITE:** Must remain stable (high) throughout the entire burst.
* **Data Sampling:** The Slave must store `HWDATA` into the memory index sampled during the previous cycle's `HADDR`.

---

## Documentation
A complete breakdown of the FSM, system architecture, and logic flow is available in the `/docs` folder. Open `AHB_Presentation.html` in any browser to view the project documentation.
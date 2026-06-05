# AMBA AHB Master & Slave Protocol Implementation

![AHB Protocol](https://img.shields.io/badge/Protocol-AMBA_AHB-blue)
![Language](https://img.shields.io/badge/Language-Verilog-green)
![Simulation](https://img.shields.io/badge/Simulation-EDA_Playground_|_Vivado_|_Cadence-orange)

## 📌 Project Overview
This repository contains a professional-grade RTL implementation of the **AMBA Advanced High-Performance Bus (AHB)** protocol. 

The design features a modular **AHB Master** supporting both **INCR4** (Incrementing) and **WRAP4** (Wrapping) 4-beat bursts. To handle system-level integration, the Master includes an internal FIFO buffer for data decoupling, while the **256-word AHB Slave** demonstrates zero-wait-state memory access with pipelined address/data phases.

## ✨ Key Features
* **Full Pipeline Compliance:** Strictly separates the Address Phase and Data Phase.
* **FIFO Integration:** 15-word deep buffer to manage data before bus initiation.
* **Modular Masters:** Dedicated RTL modules for different burst behaviors.
* **Protocol Monitoring:** Correct generation of `HTRANS` (IDLE, NONSEQ, SEQ) and monitoring of `HREADY`.

## 📂 Repository Structure

    AHB_Master_Design/
    ├── src/                        # RTL Design Files
    │   ├── master_ahb_incr.v       # Master logic for Incrementing Bursts
    │   ├── master_ahb_wrap.v       # Master logic for Wrapping Bursts
    │   └── slave_ahb_memory.v      # Pipelined 256-word Memory Slave
    ├── tb/                         # Verification Environment
    │   └── tb_ahb_master.v         # Unified Testbench
    └── docs/                       # Documentation & Evidence
        ├── AHB_Presentation.html   # Interactive Project Slide Deck
        ├── block_diagram.png       # System Architecture Image
        ├── fsm_state.png           # Master FSM Diagram Image
        ├── math_logic.png          # Wrap Boundary Math Image
        ├── incr4_waveform.png      # Waveform Proof (INCR)
        └── wrap4_waveform.png      # Waveform Proof (WRAP)

---

## 🚀 Simulation Setup Instructions

Follow these steps to load the code into your simulator and generate the waveforms.

### Option 1: Web-Based (EDA Playground)
1. Go to [EDA Playground](https://www.edaplayground.com/).
2. **Design Tab:** Copy and paste the contents of all three files in the `/src` folder.
3. **Testbench Tab:** Copy and paste the contents of `tb/tb_ahb_master.v`.
4. **Settings:** On the left panel, select **Icarus Verilog** and check **"Open EPWave after run"**.
5. Click **Run** to view the waveform.

### Option 2: Local CAD Tools (Vivado / Cadence)
* **Xilinx Vivado:** Create a new project. Add the `/src` files as Design Sources and `tb_ahb_master.v` as a Simulation Source. Run Behavioral Simulation.
* **Cadence Xcelium:** Navigate to the root folder in your terminal and execute:
  xrun src/*.v tb/*.v -access +rwc -gui

---

## 📖 User Manual: How to Verify the Protocol

Once your simulation is running, use this guide to manually verify that the design complies with the AMBA AHB standard.

### 1. Verifying Increment Mode (INCR4)
By default, the testbench instantiates `master_ahb_incr` starting at address `0x0`.
* **Run the simulation** and open the waveform viewer.
* **Address Sequence:** Confirm `HADDR` increments sequentially by 4 bytes: `0x0 -> 0x4 -> 0x8 -> 0xC`.
* **The Pipeline Check:** Look at `HADDR` and `HWDATA`. Ensure `HWDATA` for a specific address appears **exactly one clock cycle after** that address was driven on the bus.
* **HTRANS Transitions:** Confirm the first beat shows `2'b10` (NONSEQ) and the following three beats show `2'b11` (SEQ).

### 2. Verifying Wrap Mode (WRAP4)
To verify the boundary-wrapping logic, perform these two manual edits in `tb/tb_ahb_master.v`:
1. **Module Swap:** Change the instantiation name `master_ahb_incr` to `master_ahb_wrap`.
2. **Shift Address:** Change the starting address `addr_top` from `32'h0000_0000` to `32'h0000_0008`.
3. **Run Simulation:** Observe `HADDR` in the waveform.
4. **The Wrap Logic:** The sequence must be: `0x8 -> 0xC -> 0x0 -> 0x4`. At address `0xC`, verify that the address wraps back to `0x0` (the start of the 16-byte boundary) instead of incorrectly jumping to `0x10`.

### 3. Protocol Compliance Checklist
Use this list to verify standard AHB behavior in your waveforms:
* **HREADY Monitoring:** Does the Master wait to advance if `HREADY` is pulled low?
* **Burst Persistence:** Is `HWRITE` held stable (high) throughout the entire 4-beat burst?
* **FIFO Coupling:** Does `fifo_empty` pull high once the burst finishes reading all pre-loaded data?
* **Slave Sampling:** Does the Slave correctly store `HWDATA` into the memory index sampled during the previous cycle's `HADDR`?

---

## 🖥️ Project Presentation
A standalone **HTML Project Deck** is available in the `/docs` folder for an in-depth look at the FSM, architecture, and logic.
* **To view:** Download `docs/AHB_Presentation.html` and open it in any modern web browser.

---
*Developed for Digital System Design & Verification portfolios.*
# Spartan-6 DSP48A1
# Spartan-6 DSP48A1 Verilog Implementation

This repository contains a **fully functional Verilog RTL implementation** of the Xilinx Spartan-6 **DSP48A1 slice**, along with a generic **register multiplexer** (`reg_mux`) module, a **testbench**, and a **simulation script** (`run.do`) for QuestaSim/ModelSim.

The design is cleanly structured to separate **combinational logic**, **registered stages**, and **output assignments**, making it easy to understand, modify, and verify.

---

## 📜 Table of Contents
1. [Overview](#overview)  
2. [Features](#features)  
3. [File Structure](#file-structure)  
4. [Block Diagram](#block-diagram)  
5. [How It Works](#how-it-works)  
6. [Testbench](#testbench)  
7. [Usage](#usage)  
8. [User Guide](#user-guide)  
9. [License](#license)  

---

## Overview
The **DSP48A1 slice** is a configurable arithmetic block in Xilinx Spartan-6 FPGAs.  
It supports:
- High-speed multiplication
- ALU operations (add/subtract with carry)
- Pre-adder functionality
- Input/output cascade connections

This project provides a **behavioral Verilog implementation** of the DSP48A1 slice, parameterized for:
- Register enable control  
- Synchronous/Asynchronous reset options  
- B input selection (direct or cascade)  
- Carry-in selection mode  

---

## Features
- ✅ **Parameterizable register stages** (`A0REG`, `A1REG`, `B0REG`, `B1REG`, `CREG`, `DREG`, etc.)  
- ✅ **Generic register multiplexer** (`reg_mux`) for pipeline control  
- ✅ **Pre-adder/subtractor** controlled via `OPMODE`  
- ✅ **Configurable ALU with carry-in and carry-out**  
- ✅ **B-input cascade support**  
- ✅ **Supports both SYNC and ASYNC reset types**  
- ✅ **Testbench included for validation**  
- ✅ **Simulation script for ModelSim/QuestaSim**  

---

## File Structure

├── src/  
│   ├── DSP48A1.v          # Main DSP48A1 module  
│   ├── reg_mux.v          # Generic register multiplexer  
├── tb/  
│   ├── tb_DSP48A1.v       # Testbench  
│   ├── run.do             # QuestaSim/ModelSim simulation script  
├── docs/  
│   ├── user_guide.md      # Detailed usage and configuration guide  
│   ├── dsp48a1_block_diagram.png  
├── schematics/  
│   ├── linting_tool.png   # Linting verification  
│   ├── vivado_elaboration.png  
│   ├── vivado_synthesis.png  
├── README.md  


---

## Block Diagram
![Block Diagram](docs/Slice_Primitive.png)


```markdown
![DSP48A1 Block Diagram](docs/DSP48A1_Slice.png)

---
## How It Works
-The DSP48A1 module instantiates multiple reg_mux blocks to handle pipelined registers for each stage.
Key datapaths:

- Pre-adder/Subtractor – Adds or subtracts D and B0 before multiplication.
- Multiplier – Multiplies A1 and B1 (18×18 → 36 bits).
- ALU – Selects X and Z operands based on OPMODE bits, then performs add/subtract.
- Pipeline Registers – Control timing and latency per stage.
- Cascade Ports – Allow chaining of DSP slices via BCIN/BCOUT and PCIN/PCOUT.

---

## Testbench
The provided tb_DSP48A1.v testbench:

- Drives multiple operand combinations.
- Verifies P, M, and CARRYOUT results.
- Checks register enable and reset behavior.
- Validates cascade paths and OPMODE-based control.

(Simulation waveforms and sample results can be included in docs/.)

---

## Synthesis
To synthesize the design:

- Add the src/ files to your Vivado or ISE project.
- Target a Spartan-6 device.
- Apply desired parameters and constraints.

---

## User Guide

- A detailed User Guide is available, covering:
- Pin descriptions
- Parameter configuration
- Example OPMODE settings
- Pipeline latency calculations
- Timing considerations

---

## License
This project is released under the MIT License.
You are free to use, modify, and distribute it with proper attribution.



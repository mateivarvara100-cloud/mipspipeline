# MIPSpipeline (MIPS32 Pipeline)

VHDL implementation of a **MIPS32 pipelined datapath** (Vivado project) together with documentation (control signals, registers, pipeline diagram) and a test program.

The test requirement (from the assignment) is:

> **Move a sequence of N elements from address A (A ≥ 16) to address A − 8.**  
> Values **A** and **N** are read from memory at addresses **0** and **4**.  
> For verification, a loop can be added at the end to read the new sequence.

---

## Features / What’s implemented
- Pipelined MIPS32 datapath split into classic stages:
  - **IF** (Instruction Fetch)
  - **ID** (Instruction Decode / Register File)
  - **EX** (Execute / ALU)
  - **MEM** (Data memory)
  - **WB** (Write-back)
- **Control Unit (UC)** with decoded control signals for MIPS instructions
- Branch + jump handling (see IFetch control muxes)
- Strategy for dealing with hazards by inserting **NOPs** in the test program where needed (example is visible in the instruction ROM contents)

---

## FPGA / Board support notes

### Target device (working)
This project is currently configured and verified for **Xilinx Artix-7 XC7A100T** only.

### Basys3 note (single-cycle version tested)
The **single-cycle version** of the design was tested on **Basys3**.

If you want to adapt this **pipeline version** to Basys3, you will likely need to adjust:
- `ssd.vhd` — update the multiplexing logic to support Basys3’s 4-digit display behavior.  
  In practice: add a `case` (or equivalent) so that:
  - one phase shows the **first 4 bits** on the anodes,
  - the other phase shows the **last 4 bits** on the anodes.
- Potentially other small board-specific changes (clocking, constraints/XDC, top-level pin mapping, etc.) depending on your Vivado setup.

---

## Repository structure

### `proiectMIPSpipeline/`
Main Vivado project workspace.

#### `proiectMIPSpipeline/proiectMIPS/`
Pipeline components organized by stage:
- `IFetch/` — Instruction Fetch (PC, PC+4, branch/jump muxing, instruction ROM)
- `ID/` — Instruction Decode stage (register file, immediate extension, etc.)
- `EX/` — Execute stage (ALU operations)
- `MEM/` — Memory access stage
- `UC/` — Control Unit (opcode → control signals)
- `testID_UC/` — Vivado project for test / integration (includes `.xpr`, runs, logs, etc.)

### `SSD si MPG/`
Extra hardware modules (e.g. 7-segment display support and MPG / debouncer-type logic).

### Documentation
- `DiagramaPipelineMIPS32.xlsx` — pipeline diagram / planning spreadsheet
- `RegistreMIPS32Pipeline.docx` — pipeline registers documentation
- `SemnaleControlMIPS32.docx` — control signals documentation
- `schematic.pdf` — schematic export

---

## Where the “test program” is
The instruction memory / ROM is defined in VHDL (inside the IF stage).  
Look inside:

- `proiectMIPSpipeline/proiectMIPS/IFetch/IFetch.srcs/sources_1/new/IFetch.vhd`

You’ll find the ROM initialized with encoded instructions (comments show the decoded assembly, e.g. `LW`, `SW`, `ANDI`, `J`, and inserted `NOOP`s).

> Note: I located the test program using GitHub code search; results are limited, so if you don’t find the exact sequence for the “move N elements” task in this file, search the repo for `ROM(` or for hex like `X"8C"` / `X"AC"`.

To search in GitHub UI, use code search queries like:
- `repo:mateivarvara100-cloud/MIPSpipeline ROM(`
- `repo:mateivarvara100-cloud/MIPSpipeline IFetch.vhd`
- `repo:mateivarvara100-cloud/MIPSpipeline X"8C` (LW) and `X"AC` (SW)

---

## How to open / run (Vivado)
1. Open Vivado (the project appears to have been created with Vivado 2025.x).
2. Open the project:
   - `proiectMIPSpipeline/proiectMIPS/testID_UC/testID_UC.xpr`  
   (or the relevant `.xpr` for your top module)
3. Run synthesis / implementation or simulate (depending on your setup).

---


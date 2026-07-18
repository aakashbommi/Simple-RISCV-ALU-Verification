# Simple RISC-V ALU Core — UVM Verification Project

## What This Project Does

This is a **simplified version** of the full RV32IM verification project. It verifies a **RISC-V ALU-only core** that executes:
- **R-type**: ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU
- **I-type**: ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU
- **LUI**: Load Upper Immediate
- **EBREAK**: Halt the core

**No branches, no loads/stores, no MUL/DIV.** The PC simply increments by 4 each cycle.

## Why Start Here?

| Concept | This Project | Full RV32IM Project |
|---------|-------------|-------------------|
| Instructions | 21 types (ALU only) | 47 types (full ISA) |
| Core complexity | ~100 lines | ~200 lines |
| Decoder | 4 opcodes | 10 opcodes |
| Ref model | ~80 lines | ~170 lines |
| Memory ops | None | Load/Store with byte enables |
| Branches | None | B-type + JAL + JALR |
| M-extension | None | MUL/DIV/REM with corner cases |

You learn the **exact same UVM architecture** with far less RTL complexity.

## Project Structure

```
Simple_RISCV_ALU_Verification/
├── rtl/                          # Design Under Test (DUT)
│   ├── alu_defines.svh           # Shared macros and constants
│   ├── alu_unit.sv               # Combinational ALU (11 operations)
│   ├── regfile.sv                # 32x32 register file (x0=0)
│   ├── decoder.sv                # Instruction decoder (R/I/LUI only)
│   └── simple_riscv_core.sv      # Top-level single-cycle core
├── tb/                           # UVM Testbench
│   ├── alu_pkg.sv                # Package (includes all classes)
│   ├── alu_if.sv                 # Interface (IMEM + commit signals)
│   ├── alu_instr_item.sv         # Stimulus transaction (1 instruction)
│   ├── alu_commit_item.sv        # Observed transaction (1 commit)
│   ├── alu_sequencer.sv          # Routes items to driver
│   ├── alu_sequence.sv           # 3 sequences: random, directed, corner
│   ├── alu_driver.sv             # Loads instructions into IMEM
│   ├── alu_monitor.sv            # Samples commit interface
│   ├── alu_agent.sv              # Bundles driver + sequencer + monitor
│   ├── alu_ref_model.sv          # Golden ISS (software model)
│   ├── alu_scoreboard.sv         # Lockstep DUT vs ref model comparison
│   ├── alu_coverage.sv           # Functional coverage collector
│   ├── alu_env.sv                # Environment (wires everything)
│   ├── alu_test.sv               # 3 test classes
│   └── top_tb.sv                 # Clock, reset, DUT, run_test()
├── sva/
│   └── alu_assertions.sv         # 4 assertions + 3 cover properties
├── scripts/
│   ├── filelist.f                # Compile order
│   ├── compile.do                # Questa compile script
│   └── run.do                    # Questa run script
└── docs/
    └── README.md                 # This file
```

## UVM Architecture (How Data Flows)

```
┌──────────────────────────────────────────────────────┐
│                    UVM TEST                          │
│  (selects which sequence to run)                     │
│                                                      │
│  ┌─────────────────── ENV ─────────────────────┐    │
│  │                                              │    │
│  │  ┌────────── AGENT ──────────┐               │    │
│  │  │                           │               │    │
│  │  │  SEQUENCE → SEQUENCER → DRIVER ──→ DUT   │    │
│  │  │                           │         │     │    │
│  │  │              MONITOR ←────┘←────────┘     │    │
│  │  └──────────────│────────────┘               │    │
│  │                 │                            │    │
│  │          analysis port                       │    │
│  │           ┌─────┴──────┐                     │    │
│  │           ↓            ↓                     │    │
│  │     SCOREBOARD    COVERAGE                   │    │
│  │     (DUT vs Ref)  (hit all ops?)             │    │
│  └──────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────┘
```

## How to Run

```bash
# In Questa/ModelSim:
cd scripts/
do compile.do
do run.do                                    # Runs directed test (default)
do run.do +UVM_TESTNAME=alu_base_test        # Random test
do run.do +UVM_TESTNAME=alu_corner_test      # Corner cases
```

## Key Interview Talking Points

### 1. Self-Checking Testbench
"The testbench is fully self-checking. A golden reference model executes each instruction in software. The scoreboard compares DUT output against the reference model field-by-field — PC, register writes, and halt status."

### 2. Constrained Random Verification
"I used constrained-random stimulus to generate valid RISC-V ALU instructions. The `alu_instr_item` class randomizes instruction fields and `post_randomize()` encodes them into real 32-bit instruction words."

### 3. Functional Coverage
"I implemented functional coverage with coverpoints for opcode, funct3, funct7, and crosses between them. This tracks which ALU operations were exercised and measures verification completeness."

### 4. SVA (SystemVerilog Assertions)
"I wrote 4 concurrent assertions: PC alignment, x0 write protection, halt stickiness, and no-commit-after-halt. These run continuously and catch protocol violations that random tests might miss."

### 5. Directed + Random Strategy
"I used a mix of directed tests (known results for sanity) and random tests (explore unexpected states). The directed test verifies ADD=60, SUB=24, AND=2 with known inputs."

## Learning Path: Simple → Full Project

After understanding this project, the full RV32IM adds:
1. **Branches (B-type)** — forward jumps, taken/not-taken, JAL/JALR
2. **Memory (Load/Store)** — byte enables, sign extension, DMEM
3. **M-extension** — MUL/DIV/REM with divide-by-zero and overflow corner cases
4. **More sequences** — load/store focused, M-ext focused, 6 total tests
5. **Richer coverage** — branch crosses, load/store width crosses
6. **More assertions** — store byte-enable legality, instruction validity

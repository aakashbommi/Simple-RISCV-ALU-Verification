# Simple RISC-V ALU Core — UVM Verification

A **single-cycle RISC-V ALU core** with a complete **UVM verification environment** — built as a structured learning project before tackling full RV32IM verification.  
Developed as part of a VLSI verification portfolio (M.Tech, MNIT Jaipur).

---

## Overview

| Item | Detail |
|------|--------|
| ISA | RISC-V RV32I subset (ALU-only; no branches/memory/MUL-DIV) |
| DUT | Single-cycle core — 21 instruction types |
| Verification | SystemVerilog UVM |
| Simulator | QuestaSim / ModelSim |
| Language | SystemVerilog (IEEE 1800-2017) |

---

## DUT Features

- **21 instruction types**: 10 R-type, 9 I-type, LUI, EBREAK
  - R-type: ADD, SUB, SLL, SRL, SRA, AND, OR, XOR, SLT, SLTU
  - I-type: ADDI, SLTI, SLTIU, ANDI, ORI, XORI, SLLI, SRLI, SRAI
- **11-operation ALU** — handles all R/I-type arithmetic, shift, and compare ops
- **32 × 32-bit register file** — `x0` hardwired to zero (RISC-V compliant)
- **RVFI-style commit interface** — exposes `rd_we`, `rd_addr`, `rd_wdata`, `next_pc`, `halt` for scoreboard observation
- Halts on EBREAK; `halt` signal sticky after first EBREAK

---

## Verification Architecture (UVM)

```
uvm_test
  └── alu_env
        ├── alu_agent (active)
        │     ├── alu_sequencer
        │     ├── alu_driver       ← backdoor IMEM loader; writes instruction words
        │     └── alu_monitor      ← passive; samples RVFI commit interface
        ├── alu_scoreboard         ← software ISS (golden reference model)
        └── alu_coverage           ← functional coverage
```

### Sequences

| Sequence | Description |
|----------|-------------|
| `alu_random_seq` | 50 constrained-random instructions across all 21 types |
| `alu_directed_seq` | 11 hand-crafted instructions with known expected results |
| `alu_corner_seq` | 13 edge cases: overflow, x0 write, shift by 0/31, SLT boundary |

### Key Verification Features

- **Backdoor IMEM loading** — driver writes instruction words directly into DUT IMEM array; avoids needing a fetch bus
- **Software ISS (golden model)** — `alu_ref_model` runs its own `xreg[32]`, `imem[]`, PC; `step()` returns expected commit
- **Scoreboard lockstep** — every DUT commit compared field-by-field (`rd_we`, `rd_addr`, `rd_wdata`, `next_pc`) against ISS output
- **4 SVA assertions** — PC alignment, no x0 write, halt-sticky, no commit after halt; 3 cover properties
- **Cross-coverage** — `cx_op_funct3` (opcode × funct3), `cx_funct3_funct7` (funct3 × funct7)

---

## Repository Structure

```
Simple_RISCV_ALU_Verification/
├── rtl/
│   ├── alu_defines.svh           # Macros: opcodes, funct3/7, ALU ops
│   ├── alu_unit.sv               # 11-op combinational ALU
│   ├── regfile.sv                # 32×32 register file (x0 hardwired)
│   ├── decoder.sv                # Instruction decoder (R/I/LUI/SYSTEM)
│   └── simple_riscv_core.sv      # Top-level single-cycle core
├── tb/
│   ├── alu_pkg.sv                # Package: imports all TB classes
│   ├── alu_if.sv                 # SystemVerilog interface (RVFI commit bus)
│   ├── alu_instr_item.sv         # UVM sequence_item (instruction transaction)
│   ├── alu_commit_item.sv        # UVM sequence_item (observed commit)
│   ├── alu_sequencer.sv          # UVM sequencer typedef
│   ├── alu_sequence.sv           # Random, directed, corner-case sequences
│   ├── alu_driver.sv             # Backdoor IMEM loader
│   ├── alu_monitor.sv            # Commit interface sampler
│   ├── alu_agent.sv              # UVM agent
│   ├── alu_ref_model.sv          # Software ISS golden model
│   ├── alu_scoreboard.sv         # Lockstep field-by-field comparison
│   ├── alu_coverage.sv           # Functional coverage (opcode/funct3/cross)
│   ├── alu_env.sv                # UVM environment
│   ├── alu_test.sv               # Base, directed, corner-case tests
│   └── top_tb.sv                 # Top-level testbench
├── sva/
│   └── alu_assertions.sv         # 4 SVA assertions + 3 cover properties
├── scripts/
│   ├── filelist.f                # File list for compilation
│   ├── compile.do                # QuestaSim compile script
│   └── run.do                    # QuestaSim simulate script
└── docs/
    └── README.md                 # Architecture + learning path + interview points
```

---

## How to Simulate

```tcl
# In QuestaSim / ModelSim:
do scripts/compile.do
do scripts/run.do
```

Or manually:

```bash
vlog -f scripts/filelist.f
vsim -c tb_top +UVM_TESTNAME=alu_directed_test -do "run -all; quit"
```

Available tests: `alu_base_test`, `alu_directed_test`, `alu_corner_test`

---

## Key Verification Points (Interview)

1. **Why backdoor IMEM loading?** — Avoids needing a fetch-bus driver; driver writes instruction array directly; cleaner UVM architecture for ALU-focused verification
2. **ISS vs RTL scoreboard** — ISS (`alu_ref_model`) models programmer-visible state (registers + PC); scoreboard compares observable outputs cycle-by-cycle; single source of truth
3. **x0 hardwired zero** — `rd_we` gated: `dec_reg_write && !dec_halt && (dec_rd != 5'd0)`; SVA `NO_X0_WRITE` catches any write to x0
4. **RVFI-style interface** — Exposes commit signals to testbench without intrusion; mirrors real RISC-V RVFI standard used in industry core verification
5. **Corner cases** — Shift by 0 (no-op), shift by 31 (max), ADD overflow (silent wrapping per RISC-V spec), SLT/SLTU signed vs unsigned boundary

---

## Author

**Aakash Bommireddy**  
M.Tech — Embedded Systems, MNIT Jaipur (2024–2026)  
[aakashbommi212@gmail.com](mailto:aakashbommi212@gmail.com) | [LinkedIn](https://linkedin.com/in/aakash-bommi-75647a213) | [GitHub](https://github.com/aakashbommi)

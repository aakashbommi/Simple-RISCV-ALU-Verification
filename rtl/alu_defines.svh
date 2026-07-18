// ============================================================================
// File       : alu_defines.svh
// Description: Shared defines for simplified RISC-V ALU-only core
//              Supports only R-type and I-type ALU instructions + LUI + NOP
// ============================================================================

`ifndef ALU_DEFINES_SVH
`define ALU_DEFINES_SVH

// ---------- Bus Geometry ----------
`define XLEN          32
`define IMEM_DEPTH    256          // 256 instructions max (enough for simple tests)
`define ADDR_W        8            // log2(256)

// ---------- Opcodes (only ALU-related) ----------
`define OPC_R_TYPE    7'b0110011   // R-type: add, sub, and, or, xor, sll, srl, sra, slt, sltu
`define OPC_I_TYPE    7'b0010011   // I-type: addi, andi, ori, xori, slli, srli, srai, slti, sltiu
`define OPC_LUI       7'b0110111   // LUI: load upper immediate
`define OPC_SYSTEM    7'b1110011   // ECALL / EBREAK (used to halt)

// ---------- Funct3 Codes ----------
`define F3_ADD_SUB    3'b000
`define F3_SLL        3'b001
`define F3_SLT        3'b010
`define F3_SLTU       3'b011
`define F3_XOR        3'b100
`define F3_SRL_SRA    3'b101
`define F3_OR         3'b110
`define F3_AND        3'b111

// ---------- Funct7 Codes ----------
`define F7_NORMAL     7'b0000000
`define F7_ALT        7'b0100000   // SUB or SRA

// ---------- Internal ALU Operations ----------
`define ALU_ADD       4'd0
`define ALU_SUB       4'd1
`define ALU_SLL       4'd2
`define ALU_SLT       4'd3
`define ALU_SLTU      4'd4
`define ALU_XOR       4'd5
`define ALU_SRL       4'd6
`define ALU_SRA       4'd7
`define ALU_OR        4'd8
`define ALU_AND       4'd9
`define ALU_PASSB     4'd10        // Pass operand B (used for LUI)

// ---------- Well-Known Instructions ----------
`define INSTR_NOP     32'h00000013 // addi x0, x0, 0
`define INSTR_EBREAK  32'h00100073

`endif

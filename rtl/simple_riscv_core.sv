// ============================================================================
// File       : simple_riscv_core.sv
// Description: Single-cycle RISC-V ALU-only core (top-level RTL)
//              Sequential execution: PC increments by 4 each cycle
//              No branches, no memory access — just ALU + register writes
//
//              COMMIT INTERFACE: Exposes architectural effect of each
//              instruction for verification (like RVFI)
// ============================================================================

`include "alu_defines.svh"

module simple_riscv_core (
    input  logic        clk,
    input  logic        rst_n,

    // Instruction memory interface (read-only)
    output logic [`ADDR_W-1:0] imem_addr,   // Word address into IMEM
    input  logic [31:0]        imem_rdata,  // Instruction at that address

    // ---- Commit / Retire Interface (for verification) ----
    output logic        commit_valid,   // 1 when an instruction retires
    output logic [31:0] commit_pc,      // PC of retired instruction
    output logic [31:0] commit_instr,   // The instruction word
    output logic        commit_rd_we,   // Was a register written?
    output logic [4:0]  commit_rd_addr, // Which register?
    output logic [31:0] commit_rd_data, // What value was written?
    output logic [31:0] commit_next_pc, // Next PC
    output logic        commit_halt     // EBREAK halted the core
);

    // ---- PC Register ----
    logic [31:0] pc, next_pc;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pc <= 32'd0;
        else if (!commit_halt)
            pc <= next_pc;
    end

    // Sequential execution: always PC + 4 (no branches!)
    assign next_pc   = pc + 32'd4;
    assign imem_addr = pc[`ADDR_W+1:2];  // Word-aligned address

    // ---- Decoder ----
    logic [4:0]  dec_rs1, dec_rs2, dec_rd;
    logic [31:0] dec_imm;
    logic [3:0]  dec_alu_op;
    logic        dec_alu_src, dec_reg_write, dec_illegal, dec_halt;

    decoder u_decoder (
        .instr     (imem_rdata),
        .rs1       (dec_rs1),
        .rs2       (dec_rs2),
        .rd        (dec_rd),
        .imm       (dec_imm),
        .alu_op    (dec_alu_op),
        .alu_src   (dec_alu_src),
        .reg_write (dec_reg_write),
        .illegal   (dec_illegal),
        .is_halt   (dec_halt)
    );

    // ---- Register File ----
    logic [31:0] rs1_data, rs2_data;
    logic [31:0] rd_wdata;
    logic        rd_we;

    regfile u_regfile (
        .clk      (clk),
        .rst_n    (rst_n),
        .rs1_addr (dec_rs1),
        .rs1_data (rs1_data),
        .rs2_addr (dec_rs2),
        .rs2_data (rs2_data),
        .wr_en    (rd_we),
        .rd_addr  (dec_rd),
        .rd_data  (rd_wdata)
    );

    // ---- ALU ----
    logic [31:0] alu_b, alu_result;
    logic        alu_zero;

    assign alu_b = dec_alu_src ? dec_imm : rs2_data;

    alu_unit u_alu (
        .a      (rs1_data),
        .b      (alu_b),
        .alu_op (dec_alu_op),
        .y      (alu_result),
        .zero   (alu_zero)
    );

    // ---- Write-Back ----
    assign rd_wdata = alu_result;
    // Gate out x0: regfile silently drops x0 writes, so commit_rd_we must also be 0
    // when rd=x0 — otherwise scoreboard mismatches ref model on any x0-targeting instr
    assign rd_we    = dec_reg_write && !dec_halt && (dec_rd != 5'd0);

    // ---- Halt (sticky) ----
    logic halted;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            halted <= 1'b0;
        else if (dec_halt)
            halted <= 1'b1;
    end

    // ---- Commit Interface ----
    assign commit_valid   = rst_n && !halted;
    assign commit_pc      = pc;
    assign commit_instr   = imem_rdata;
    assign commit_rd_we   = rd_we;
    assign commit_rd_addr = dec_rd;
    assign commit_rd_data = rd_wdata;
    assign commit_next_pc = next_pc;
    assign commit_halt    = dec_halt || halted;

endmodule

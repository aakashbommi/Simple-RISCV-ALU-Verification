// ============================================================================
// File       : decoder.sv
// Description: Instruction decoder — supports only:
//              - R-type ALU (add, sub, and, or, xor, sll, srl, sra, slt, sltu)
//              - I-type ALU (addi, andi, ori, xori, slli, srli, srai, slti, sltiu)
//              - LUI
//              - EBREAK (halt)
//              Much simpler than full RV32IM — no branches, loads, stores, or M-ext
// ============================================================================

`include "alu_defines.svh"

module decoder (
    input  logic [31:0] instr,      // Raw 32-bit instruction

    // Decoded fields
    output logic [4:0]  rs1,
    output logic [4:0]  rs2,
    output logic [4:0]  rd,
    output logic [31:0] imm,        // Sign-extended immediate

    // Control signals
    output logic [3:0]  alu_op,     // ALU operation
    output logic        alu_src,    // 0 = rs2, 1 = immediate
    output logic        reg_write,  // Write to register file
    output logic        illegal,    // Unrecognized instruction
    output logic        is_halt     // EBREAK detected
);

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = instr[6:0];
    assign funct3 = instr[14:12];
    assign funct7 = instr[31:25];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign rd     = instr[11:7];

    always_comb begin
        // Defaults
        imm       = 32'd0;
        alu_op    = `ALU_ADD;
        alu_src   = 1'b0;
        reg_write = 1'b0;
        illegal   = 1'b0;
        is_halt   = 1'b0;

        case (opcode)
            // ---- R-type ALU ----
            `OPC_R_TYPE: begin
                reg_write = 1'b1;
                alu_src   = 1'b0;   // Use rs2
                case (funct3)
                    `F3_ADD_SUB: alu_op = (funct7 == `F7_ALT) ? `ALU_SUB : `ALU_ADD;
                    `F3_SLL    : alu_op = `ALU_SLL;
                    `F3_SLT    : alu_op = `ALU_SLT;
                    `F3_SLTU   : alu_op = `ALU_SLTU;
                    `F3_XOR    : alu_op = `ALU_XOR;
                    `F3_SRL_SRA: alu_op = (funct7 == `F7_ALT) ? `ALU_SRA : `ALU_SRL;
                    `F3_OR     : alu_op = `ALU_OR;
                    `F3_AND    : alu_op = `ALU_AND;
                    default    : illegal = 1'b1;
                endcase
            end

            // ---- I-type ALU ----
            `OPC_I_TYPE: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;   // Use immediate
                imm       = {{20{instr[31]}}, instr[31:20]};  // Sign-extend 12-bit immediate
                case (funct3)
                    `F3_ADD_SUB: alu_op = `ALU_ADD;  // ADDI (no SUBI in RISC-V)
                    `F3_SLT    : alu_op = `ALU_SLT;
                    `F3_SLTU   : alu_op = `ALU_SLTU;
                    `F3_XOR    : alu_op = `ALU_XOR;
                    `F3_OR     : alu_op = `ALU_OR;
                    `F3_AND    : alu_op = `ALU_AND;
                    `F3_SLL    : begin
                        alu_op = `ALU_SLL;
                        imm    = {27'b0, instr[24:20]};  // shamt
                    end
                    `F3_SRL_SRA: begin
                        alu_op = (funct7 == `F7_ALT) ? `ALU_SRA : `ALU_SRL;
                        imm    = {27'b0, instr[24:20]};  // shamt
                    end
                    default: illegal = 1'b1;
                endcase
            end

            // ---- LUI ----
            `OPC_LUI: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = `ALU_PASSB;
                imm       = {instr[31:12], 12'b0};  // Upper 20 bits
            end

            // ---- SYSTEM (EBREAK = halt) ----
            `OPC_SYSTEM: begin
                is_halt = 1'b1;
            end

            default: begin
                illegal = 1'b1;
            end
        endcase
    end

endmodule

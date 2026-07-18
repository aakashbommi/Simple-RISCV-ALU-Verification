// ============================================================================
// File       : alu_instr_item.sv
// Description: Stimulus transaction — one randomized ALU instruction
//              Generates valid R-type, I-type, or LUI instructions
//              post_randomize() encodes into a real 32-bit RISC-V word
//
//              KEY INTERVIEW CONCEPT: This is a UVM sequence_item.
//              It represents one "transaction" flowing through the UVM TB.
// ============================================================================

class alu_instr_item extends uvm_sequence_item;
    `uvm_object_utils(alu_instr_item)

    // What kind of instruction?
    typedef enum {
        ADD, SUB, SLL, SLT, SLTU, XOR_OP, SRL, SRA, OR_OP, AND_OP,  // R-type
        ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI,       // I-type
        LUI,                                                          // U-type
        EBREAK                                                        // Halt
    } instr_kind_e;

    rand instr_kind_e  kind;
    rand logic [4:0]   rd;
    rand logic [4:0]   rs1;
    rand logic [4:0]   rs2;
    rand logic [11:0]  imm12;       // 12-bit immediate for I-type
    rand logic [4:0]   shamt;       // Shift amount
    rand logic [19:0]  imm20;       // 20-bit immediate for LUI

    // The encoded 32-bit instruction (filled by post_randomize)
    logic [31:0] instr_word;

    // ---- Constraints ----
    // Don't write to x0 too often (it's hardwired to 0, wastes coverage)
    constraint rd_not_zero_c  { rd  inside {[1:15]}; }
    constraint rs1_range_c    { rs1 inside {[0:15]}; }
    constraint rs2_range_c    { rs2 inside {[0:15]}; }
    // Keep immediates interesting but bounded
    constraint imm_range_c    { imm12 inside {[0:255], [-128:-1]}; }

    function new(string name = "alu_instr_item");
        super.new(name);
    endfunction

    // ---- Instruction Encoding (post_randomize fills instr_word) ----
    function void post_randomize();
        case (kind)
            // R-type: funct7[6:0] | rs2[4:0] | rs1[4:0] | funct3[2:0] | rd[4:0] | opcode[6:0]
            ADD     : instr_word = {7'b0000000, rs2, rs1, 3'b000, rd, `OPC_R_TYPE};
            SUB     : instr_word = {7'b0100000, rs2, rs1, 3'b000, rd, `OPC_R_TYPE};
            SLL     : instr_word = {7'b0000000, rs2, rs1, 3'b001, rd, `OPC_R_TYPE};
            SLT     : instr_word = {7'b0000000, rs2, rs1, 3'b010, rd, `OPC_R_TYPE};
            SLTU    : instr_word = {7'b0000000, rs2, rs1, 3'b011, rd, `OPC_R_TYPE};
            XOR_OP  : instr_word = {7'b0000000, rs2, rs1, 3'b100, rd, `OPC_R_TYPE};
            SRL     : instr_word = {7'b0000000, rs2, rs1, 3'b101, rd, `OPC_R_TYPE};
            SRA     : instr_word = {7'b0100000, rs2, rs1, 3'b101, rd, `OPC_R_TYPE};
            OR_OP   : instr_word = {7'b0000000, rs2, rs1, 3'b110, rd, `OPC_R_TYPE};
            AND_OP  : instr_word = {7'b0000000, rs2, rs1, 3'b111, rd, `OPC_R_TYPE};

            // I-type: imm[11:0] | rs1[4:0] | funct3[2:0] | rd[4:0] | opcode[6:0]
            ADDI    : instr_word = {imm12, rs1, 3'b000, rd, `OPC_I_TYPE};
            SLTI    : instr_word = {imm12, rs1, 3'b010, rd, `OPC_I_TYPE};
            SLTIU   : instr_word = {imm12, rs1, 3'b011, rd, `OPC_I_TYPE};
            XORI    : instr_word = {imm12, rs1, 3'b100, rd, `OPC_I_TYPE};
            ORI     : instr_word = {imm12, rs1, 3'b110, rd, `OPC_I_TYPE};
            ANDI    : instr_word = {imm12, rs1, 3'b111, rd, `OPC_I_TYPE};
            SLLI    : instr_word = {7'b0000000, shamt, rs1, 3'b001, rd, `OPC_I_TYPE};
            SRLI    : instr_word = {7'b0000000, shamt, rs1, 3'b101, rd, `OPC_I_TYPE};
            SRAI    : instr_word = {7'b0100000, shamt, rs1, 3'b101, rd, `OPC_I_TYPE};

            // U-type LUI: imm[31:12] | rd[4:0] | opcode[6:0]
            LUI     : instr_word = {imm20, rd, `OPC_LUI};

            // EBREAK
            EBREAK  : instr_word = `INSTR_EBREAK;
        endcase
    endfunction

    function string convert2string();
        return $sformatf("kind=%s rd=x%0d rs1=x%0d rs2=x%0d imm=%0h word=%08h",
                         kind.name(), rd, rs1, rs2, imm12, instr_word);
    endfunction

endclass

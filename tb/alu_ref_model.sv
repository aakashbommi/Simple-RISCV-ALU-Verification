// ============================================================================
// File       : alu_ref_model.sv
// Description: Golden Reference Model — a software ISS (Instruction Set
//              Simulator) that executes the same instructions as the DUT
//
//              KEY INTERVIEW CONCEPT: This is the HEART of self-checking
//              verification. The ref model maintains its own register file
//              and PC. For each instruction, it computes the expected result.
//              The scoreboard compares DUT output vs ref model output.
//
//              "I implemented a golden reference model that executes each
//               instruction in software and produces expected architectural
//               state for comparison with the DUT."
// ============================================================================

class alu_ref_model extends uvm_object;
    `uvm_object_utils(alu_ref_model)

    // Architectural state (mirrors the DUT)
    logic [31:0] xreg  [0:31];      // Register file
    logic [31:0] imem  [0:`IMEM_DEPTH-1]; // Instruction memory copy
    logic [31:0] pc;                 // Program counter

    function new(string name = "alu_ref_model");
        super.new(name);
    endfunction

    // Reset state
    function void reset();
        for (int i = 0; i < 32; i++) xreg[i] = 32'd0;
        pc = 32'd0;
    endfunction

    // Load IMEM (called after driver finishes loading)
    function void load_imem(virtual alu_if vif);
        for (int i = 0; i < `IMEM_DEPTH; i++)
            imem[i] = vif.imem[i];
    endfunction

    // Execute one instruction and return expected commit item
    function alu_commit_item step();
        alu_commit_item exp = alu_commit_item::type_id::create("expected");

        logic [31:0] instr = imem[pc[`ADDR_W+1:2]];

        // Decode fields
        logic [6:0]  opcode = instr[6:0];
        logic [4:0]  rd     = instr[11:7];
        logic [4:0]  rs1    = instr[19:15];
        logic [4:0]  rs2    = instr[24:20];
        logic [2:0]  funct3 = instr[14:12];
        logic [6:0]  funct7 = instr[31:25];

        logic [31:0] rs1_val = xreg[rs1];
        logic [31:0] rs2_val = xreg[rs2];
        logic [31:0] imm_i   = {{20{instr[31]}}, instr[31:20]};
        logic [31:0] result;
        logic        we = 0;

        // Fill common fields
        exp.pc      = pc;
        exp.instr   = instr;
        exp.next_pc = pc + 32'd4;
        exp.halt    = 0;
        exp.rd_addr = rd;

        case (opcode)
            `OPC_R_TYPE: begin
                we = 1;
                case (funct3)
                    `F3_ADD_SUB: result = (funct7 == `F7_ALT) ? rs1_val - rs2_val : rs1_val + rs2_val;
                    `F3_SLL    : result = rs1_val << rs2_val[4:0];
                    `F3_SLT    : result = {31'b0, $signed(rs1_val) < $signed(rs2_val)};
                    `F3_SLTU   : result = {31'b0, rs1_val < rs2_val};
                    `F3_XOR    : result = rs1_val ^ rs2_val;
                    `F3_SRL_SRA: result = (funct7 == `F7_ALT) ? ($signed(rs1_val) >>> rs2_val[4:0]) : (rs1_val >> rs2_val[4:0]);
                    `F3_OR     : result = rs1_val | rs2_val;
                    `F3_AND    : result = rs1_val & rs2_val;
                    default    : result = 32'b0;
                endcase
            end

            `OPC_I_TYPE: begin
                we = 1;
                case (funct3)
                    `F3_ADD_SUB: result = rs1_val + imm_i;
                    `F3_SLT    : result = {31'b0, $signed(rs1_val) < $signed(imm_i)};
                    `F3_SLTU   : result = {31'b0, rs1_val < imm_i};
                    `F3_XOR    : result = rs1_val ^ imm_i;
                    `F3_OR     : result = rs1_val | imm_i;
                    `F3_AND    : result = rs1_val & imm_i;
                    `F3_SLL    : result = rs1_val << instr[24:20];
                    `F3_SRL_SRA: result = (funct7 == `F7_ALT) ? ($signed(rs1_val) >>> instr[24:20]) : (rs1_val >> instr[24:20]);
                    default    : result = 32'b0;
                endcase
            end

            `OPC_LUI: begin
                we = 1;
                result = {instr[31:12], 12'b0};
            end

            `OPC_SYSTEM: begin
                exp.halt = 1;
                we = 0;
                result = 32'b0;
            end

            default: begin
                we = 0;
                result = 32'b0;
            end
        endcase

        // Apply write (x0 stays zero)
        if (we && rd != 5'd0) begin
            xreg[rd] = result;
        end

        exp.rd_we    = we && (rd != 5'd0);
        exp.rd_wdata = result;

        // Advance PC
        if (!exp.halt)
            pc = pc + 32'd4;

        return exp;
    endfunction

endclass

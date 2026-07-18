// ============================================================================
// File       : alu_coverage.sv  
// Description: Functional Coverage Collector
//              Subscribes to monitor's analysis port and samples covergroups
//
//              KEY INTERVIEW CONCEPT: "I implemented functional coverage to
//              track which ALU operations were exercised, ensuring all
//              instruction types and corner cases were hit."
//
//              Coverage tells you: "Have I tested ENOUGH?" (vs assertions
//              which tell you: "Is the behavior CORRECT?")
// ============================================================================

class alu_coverage extends uvm_subscriber #(alu_commit_item);
    `uvm_component_utils(alu_coverage)

    // Sampled values
    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;
    logic       rd_we;
    logic [4:0] rd_addr;

    // ---- Covergroup ----
    covergroup alu_cg;

        // Which opcode was executed?
        cp_opcode: coverpoint opcode {
            bins r_type  = {7'b0110011};
            bins i_type  = {7'b0010011};
            bins lui     = {7'b0110111};
            bins system  = {7'b1110011};
        }

        // Which ALU function? (funct3 field)
        cp_funct3: coverpoint funct3 {
            bins add_sub  = {3'b000};
            bins sll      = {3'b001};
            bins slt      = {3'b010};
            bins sltu     = {3'b011};
            bins xor_op   = {3'b100};
            bins srl_sra  = {3'b101};
            bins or_op    = {3'b110};
            bins and_op   = {3'b111};
        }

        // Was SUB or SRA (vs ADD or SRL)?
        cp_funct7: coverpoint funct7 {
            bins normal = {7'b0000000};
            bins alt    = {7'b0100000};
        }

        // Did we write to a register?
        cp_rd_we: coverpoint rd_we {
            bins no_write = {0};
            bins write    = {1};
        }

        // Which register was written?
        cp_rd_addr: coverpoint rd_addr {
            bins x0       = {0};
            bins low[8]   = {[1:8]};
            bins high[7]  = {[9:15]};
            bins upper    = {[16:31]};
        }

        // CROSS: opcode x funct3 — which specific operations were tested?
        cx_op_funct3: cross cp_opcode, cp_funct3 {
            // Only R-type and I-type have meaningful funct3
            ignore_bins lui_funct3    = binsof(cp_opcode.lui);
            ignore_bins system_funct3 = binsof(cp_opcode.system);
        }

        // CROSS: funct3 x funct7 — distinguish ADD/SUB, SRL/SRA
        cx_funct3_funct7: cross cp_funct3, cp_funct7 {
            // Only add_sub and srl_sra bins have meaningful funct7 distinction
            ignore_bins irrelevant = binsof(cp_funct3.sll)   ||
                                     binsof(cp_funct3.slt)   ||
                                     binsof(cp_funct3.sltu)  ||
                                     binsof(cp_funct3.xor_op)||
                                     binsof(cp_funct3.or_op) ||
                                     binsof(cp_funct3.and_op);
        }

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        alu_cg = new();
    endfunction

    // Called for each commit item from monitor
    function void write(alu_commit_item t);
        opcode  = t.instr[6:0];
        funct3  = t.instr[14:12];
        funct7  = t.instr[31:25];
        rd_we   = t.rd_we;
        rd_addr = t.rd_addr;
        alu_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV", $sformatf("Functional Coverage = %.1f%%", alu_cg.get_coverage()), UVM_LOW)
    endfunction

endclass

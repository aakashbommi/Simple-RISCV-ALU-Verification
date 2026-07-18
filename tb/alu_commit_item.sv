// ============================================================================
// File       : alu_commit_item.sv
// Description: Observed transaction — what the DUT actually did
//              Captured by the monitor from the commit interface
//
//              KEY INTERVIEW CONCEPT: This is the "output transaction" that
//              the scoreboard compares against the reference model.
// ============================================================================

class alu_commit_item extends uvm_sequence_item;
    `uvm_object_utils(alu_commit_item)

    logic [31:0] pc;          // PC of retired instruction
    logic [31:0] instr;       // The instruction word
    logic        rd_we;       // Was a register written?
    logic [4:0]  rd_addr;     // Which register?
    logic [31:0] rd_wdata;    // What was written?
    logic [31:0] next_pc;     // Next PC
    logic        halt;        // Did the core halt?

    function new(string name = "alu_commit_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("PC=%08h INSTR=%08h rd_we=%0b rd=x%0d data=%08h next_pc=%08h halt=%0b",
                         pc, instr, rd_we, rd_addr, rd_wdata, next_pc, halt);
    endfunction

endclass

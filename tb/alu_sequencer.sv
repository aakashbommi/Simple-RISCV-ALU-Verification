// ============================================================================
// File       : alu_sequencer.sv
// Description: Standard UVM sequencer — just a typedef
//              Routes sequence items from sequences to the driver
//
//              INTERVIEW: "The sequencer arbitrates between sequences and
//              feeds items to the driver one at a time via TLM."
// ============================================================================

typedef uvm_sequencer #(alu_instr_item) alu_sequencer;

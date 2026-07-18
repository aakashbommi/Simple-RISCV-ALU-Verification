// ============================================================================
// File       : alu_pkg.sv
// Description: UVM Package — includes all TB classes in dependency order
//              This is compiled once; all classes share the same namespace
// ============================================================================

`include "alu_defines.svh"

package alu_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // Transaction items (data objects)
    `include "alu_instr_item.sv"
    `include "alu_commit_item.sv"

    // Sequencer
    `include "alu_sequencer.sv"

    // Sequences (stimulus generators)
    `include "alu_sequence.sv"

    // Driver, Monitor, Agent
    `include "alu_driver.sv"
    `include "alu_monitor.sv"
    `include "alu_agent.sv"

    // Reference model
    `include "alu_ref_model.sv"

    // Scoreboard and Coverage
    `include "alu_scoreboard.sv"
    `include "alu_coverage.sv"

    // Environment
    `include "alu_env.sv"

    // Tests
    `include "alu_test.sv"

endpackage

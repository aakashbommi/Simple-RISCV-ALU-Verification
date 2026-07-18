// ============================================================================
// File       : top_tb.sv
// Description: Top-level testbench — instantiates DUT, interface, clock/reset
//
//              KEY INTERVIEW CONCEPT: This is the "hardware" part of the TB.
//              It creates the clock, manages reset, instantiates the DUT,
//              connects wires, and calls UVM's run_test().
// ============================================================================

`include "uvm_macros.svh"
`include "alu_defines.svh"

import uvm_pkg::*;
import alu_pkg::*;

module top_tb;

    // ---- Clock Generation: 100 MHz ----
    logic clk = 0;
    always #5 clk = ~clk;   // 10ns period = 100 MHz

    // ---- Reset ----
    logic rst_n;

    // ---- Interface ----
    alu_if vif (.clk(clk), .rst_n(rst_n));

    // ---- DUT Instantiation ----
    simple_riscv_core dut (
        .clk           (clk),
        .rst_n         (rst_n),
        .imem_addr     (vif.imem_addr),
        .imem_rdata    (vif.imem_rdata),
        .commit_valid  (vif.commit_valid),
        .commit_pc     (vif.commit_pc),
        .commit_instr  (vif.commit_instr),
        .commit_rd_we  (vif.commit_rd_we),
        .commit_rd_addr(vif.commit_rd_addr),
        .commit_rd_data(vif.commit_rd_data),
        .commit_next_pc(vif.commit_next_pc),
        .commit_halt   (vif.commit_halt)
    );

    // ---- SVA Bind ----
    bind simple_riscv_core alu_assertions u_sva (
        .clk           (clk),
        .rst_n         (rst_n),
        .pc            (pc),
        .commit_valid  (commit_valid),
        .commit_halt   (commit_halt),
        .commit_rd_we  (commit_rd_we),
        .commit_rd_addr(commit_rd_addr)
    );

    // ---- Reset Sequence ----
    initial begin
        rst_n = 0;
        // Wait for program to be loaded by driver
        wait (vif.prog_loaded === 1);
        repeat (2) @(posedge clk);
        rst_n = 1;
    end

    // ---- UVM Config & Run ----
    initial begin
        // Pass interface handle to all UVM components
        uvm_config_db #(virtual alu_if)::set(null, "*", "vif", vif);

        // Start UVM
        run_test();
    end

    // ---- Global Timeout ----
    initial begin
        #100_000;  // 100us — more than enough for ALU-only tests
        $display("TIMEOUT: Simulation exceeded 100us");
        $finish;
    end

    // ---- Waveform Dump (optional) ----
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, top_tb);
    end

endmodule

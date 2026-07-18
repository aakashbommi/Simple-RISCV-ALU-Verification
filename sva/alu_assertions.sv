// ============================================================================
// File       : alu_assertions.sv
// Description: SystemVerilog Assertions (SVA) — formal properties that must
//              ALWAYS hold true. If violated, simulation fails immediately.
//
//              KEY INTERVIEW CONCEPT: "I used SVA for protocol-level checks
//              that run continuously alongside simulation, catching bugs
//              that random tests might miss."
//
//              Assertions = "Is behavior CORRECT?"
//              Coverage   = "Have I tested ENOUGH?"
// ============================================================================

module alu_assertions (
    input logic        clk,
    input logic        rst_n,
    input logic [31:0] pc,
    input logic        commit_valid,
    input logic        commit_halt,
    input logic        commit_rd_we,
    input logic [4:0]  commit_rd_addr
);

    // ---- ASSERT 1: PC must always be 4-byte aligned ----
    // RISC-V requires aligned instruction fetch
    property pc_aligned;
        @(posedge clk) disable iff (!rst_n)
        commit_valid |-> (pc[1:0] == 2'b00);
    endproperty
    assert property (pc_aligned)
        else $error("ASSERTION FAIL: PC=%08h is not 4-byte aligned", pc);

    // ---- ASSERT 2: Never write to x0 ----
    // x0 is hardwired to zero in RISC-V
    property no_x0_write;
        @(posedge clk) disable iff (!rst_n)
        commit_rd_we |-> (commit_rd_addr != 5'd0);
    endproperty
    assert property (no_x0_write)
        else $error("ASSERTION FAIL: Attempted write to x0");

    // ---- ASSERT 3: Once halted, stay halted (sticky) ----
    property halt_sticky;
        @(posedge clk) disable iff (!rst_n)
        commit_halt |=> commit_halt;
    endproperty
    assert property (halt_sticky)
        else $error("ASSERTION FAIL: Core un-halted after EBREAK");

    // ---- ASSERT 4: No commits after halt ----
    property no_commit_after_halt;
        @(posedge clk) disable iff (!rst_n)
        commit_halt |=> !commit_rd_we;
    endproperty
    assert property (no_commit_after_halt)
        else $error("ASSERTION FAIL: Register write after halt");

    // ---- COVER: See these events happen during simulation ----
    cover property (@(posedge clk) commit_halt);
    cover property (@(posedge clk) commit_valid && commit_rd_we);
    cover property (@(posedge clk) commit_valid && !commit_rd_we);

endmodule

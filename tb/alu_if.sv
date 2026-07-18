// ============================================================================
// File       : alu_if.sv
// Description: Interface between testbench and DUT
//              Contains instruction memory array and helper functions
//              for the driver to load programs
// ============================================================================

`include "alu_defines.svh"

interface alu_if (input logic clk, input logic rst_n);

    // Instruction memory — driver loads instructions here
    logic [31:0] imem [0:`IMEM_DEPTH-1];

    // Handshake: driver sets this when all instructions are loaded
    logic prog_loaded;

    // Instruction read — combinational (single-cycle core)
    function automatic logic [31:0] read_imem(input logic [`ADDR_W-1:0] addr);
        return imem[addr];
    endfunction

    // Driver uses this to load instructions one by one
    function automatic void write_imem(input logic [`ADDR_W-1:0] addr,
                                       input logic [31:0] data);
        imem[addr] = data;
    endfunction

    // Initialize all memory to NOP
    function automatic void init_memory();
        for (int i = 0; i < `IMEM_DEPTH; i++)
            imem[i] = `INSTR_NOP;
        prog_loaded = 0;
    endfunction

    // Combinational instruction fetch for DUT
    assign imem_rdata = imem[imem_addr];

    // Wires connected to DUT ports
    logic [`ADDR_W-1:0] imem_addr;
    logic [31:0]        imem_rdata;

    // Commit interface — directly sampled from DUT
    logic        commit_valid;
    logic [31:0] commit_pc;
    logic [31:0] commit_instr;
    logic        commit_rd_we;
    logic [4:0]  commit_rd_addr;
    logic [31:0] commit_rd_data;
    logic [31:0] commit_next_pc;
    logic        commit_halt;

endinterface

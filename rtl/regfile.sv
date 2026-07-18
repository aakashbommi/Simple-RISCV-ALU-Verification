// ============================================================================
// File       : regfile.sv
// Description: 32x32-bit register file
//              - x0 is hardwired to zero (RISC-V spec requirement)
//              - 2 async read ports (rs1, rs2)
//              - 1 sync write port (rd) with async reset
// ============================================================================

module regfile (
    input  logic        clk,
    input  logic        rst_n,
    // Read port 1
    input  logic [4:0]  rs1_addr,
    output logic [31:0] rs1_data,
    // Read port 2
    input  logic [4:0]  rs2_addr,
    output logic [31:0] rs2_data,
    // Write port
    input  logic        wr_en,
    input  logic [4:0]  rd_addr,
    input  logic [31:0] rd_data
);

    logic [31:0] regs [0:31];

    // Async reads (x0 always returns 0)
    assign rs1_data = (rs1_addr == 5'd0) ? 32'd0 : regs[rs1_addr];
    assign rs2_data = (rs2_addr == 5'd0) ? 32'd0 : regs[rs2_addr];

    // Sync write with reset
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int i = 0; i < 32; i++)
                regs[i] <= 32'd0;
        end else if (wr_en && rd_addr != 5'd0) begin
            regs[rd_addr] <= rd_data;
        end
    end

endmodule

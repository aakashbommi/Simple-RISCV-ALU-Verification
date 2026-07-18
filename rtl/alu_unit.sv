// ============================================================================
// File       : alu_unit.sv
// Description: Combinational ALU — 11 operations selected by 4-bit alu_op
//              This is the simplest module: pure combinational logic
// ============================================================================

`include "alu_defines.svh"

module alu_unit (
    input  logic [31:0] a,          // Operand A (from rs1)
    input  logic [31:0] b,          // Operand B (from rs2 or immediate)
    input  logic [3:0]  alu_op,     // Operation select
    output logic [31:0] y,          // Result
    output logic        zero        // Zero flag (y == 0)
);

    always_comb begin
        case (alu_op)
            `ALU_ADD  : y = a + b;
            `ALU_SUB  : y = a - b;
            `ALU_SLL  : y = a << b[4:0];
            `ALU_SLT  : y = {31'b0, $signed(a) < $signed(b)};
            `ALU_SLTU : y = {31'b0, a < b};
            `ALU_XOR  : y = a ^ b;
            `ALU_SRL  : y = a >> b[4:0];
            `ALU_SRA  : y = $signed(a) >>> b[4:0];
            `ALU_OR   : y = a | b;
            `ALU_AND  : y = a & b;
            `ALU_PASSB: y = b;       // Used for LUI
            default   : y = 32'b0;
        endcase
    end

    assign zero = (y == 32'b0);

endmodule

`include "riscv_defs.v"

module alu (
    input  wire [31:0] alu_in_a,
    input  wire [31:0] alu_in_b,
    input  wire [3:0]  alu_control,
    output reg  [31:0] alu_result,
    output wire        zero
);

    always @(*) begin
        case (alu_control)
            ALU_ADD:  alu_result = alu_in_a + alu_in_b;
            ALU_SUB:  alu_result = alu_in_a - alu_in_b;
            ALU_AND:  alu_result = alu_in_a & alu_in_b;
            ALU_OR:   alu_result = alu_in_a | alu_in_b;
            ALU_XOR:  alu_result = alu_in_a ^ alu_in_b;
            ALU_SLL:  alu_result = alu_in_a << alu_in_b[4:0];
            ALU_SRL:  alu_result = alu_in_a >> alu_in_b[4:0];
            ALU_SRA:  alu_result = $signed(alu_in_a) >>> alu_in_b[4:0];
            ALU_SLT:  alu_result = ($signed(alu_in_a) < $signed(alu_in_b)) ? 32'b1 : 32'b0;
            ALU_SLTU: alu_result = (alu_in_a < alu_in_b) ? 32'b1 : 32'b0;
            ALU_LUI:  alu_result = alu_in_b; // Passes immediate directly
            default:  alu_result = 32'b0;
        endcase
    end

    assign zero = (alu_result == 32'b0);

endmodule

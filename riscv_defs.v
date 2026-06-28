`ifndef RISCV_DEFS_V
`define RISCV_DEFS_V

// RV32I Opcode Definitions
parameter OP_R      = 7'b0110011;
parameter OP_I      = 7'b0010011;
parameter OP_LOAD   = 7'b0000011;
parameter OP_STORE  = 7'b0100011;
parameter OP_BRANCH = 7'b1100011;
parameter OP_JALR   = 7'b1100111;
parameter OP_JAL    = 7'b1101111;
parameter OP_LUI    = 7'b0110111;
parameter OP_AUIPC  = 7'b0010111;

// ALU Operations
parameter ALU_ADD  = 4'd0;
parameter ALU_SUB  = 4'd1;
parameter ALU_AND  = 4'd2;
parameter ALU_OR   = 4'd3;
parameter ALU_XOR  = 4'd4;
parameter ALU_SLL  = 4'd5;
parameter ALU_SRL  = 4'd6;
parameter ALU_SRA  = 4'd7;
parameter ALU_SLT  = 4'd8;
parameter ALU_SLTU = 4'd9;
parameter ALU_LUI  = 4'd10;

// Branch Funct3
parameter BR_BEQ  = 3'b000;
parameter BR_BNE  = 3'b001;
parameter BR_BLT  = 3'b100;
parameter BR_BGE  = 3'b101;
parameter BR_BLTU = 3'b110;
parameter BR_BGEU = 3'b111;

`endif // RISCV_DEFS_V

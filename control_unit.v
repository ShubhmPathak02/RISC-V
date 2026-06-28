`include "riscv_defs.v"

module control_unit (
    input  wire [6:0]  opcode,
    input  wire [2:0]  funct3,
    input  wire        funct7_5, // inst[30]
    output reg         reg_write,
    output reg  [1:0]  mem_to_reg, // 00: ALU result, 01: Mem, 10: PC+4, 11: LUI/AUIPC
    output reg         mem_read,
    output reg         mem_write,
    output reg         branch,
    output reg         jump,
    output reg         jump_r,
    output reg         alu_src_a,  // 0: Rs1, 1: PC (for AUIPC)
    output reg         alu_src_b,  // 0: Rs2, 1: Imm
    output reg  [3:0]  alu_control
);

    always @(*) begin
        // Defaults
        reg_write   = 1'b0;
        mem_to_reg  = 2'b00;
        mem_read    = 1'b0;
        mem_write   = 1'b0;
        branch      = 1'b0;
        jump        = 1'b0;
        jump_r      = 1'b0;
        alu_src_a   = 1'b0;
        alu_src_b   = 1'b0;
        alu_control = ALU_ADD;

        case (opcode)
            OP_R: begin
                reg_write  = 1'b0; // set below
                alu_src_b  = 1'b0; // RS2
                reg_write  = 1'b1;
                mem_to_reg = 2'b00; // ALU result
                case (funct3)
                    3'b000: alu_control = funct7_5 ? ALU_SUB : ALU_ADD;
                    3'b001: alu_control = ALU_SLL;
                    3'b010: alu_control = ALU_SLT;
                    3'b011: alu_control = ALU_SLTU;
                    3'b100: alu_control = ALU_XOR;
                    3'b101: alu_control = funct7_5 ? ALU_SRA : ALU_SRL;
                    3'b110: alu_control = ALU_OR;
                    3'b111: alu_control = ALU_AND;
                endcase
            end

            OP_I: begin
                reg_write  = 1'b1;
                alu_src_b  = 1'b1; // Imm
                mem_to_reg = 2'b00;
                case (funct3)
                    3'b000: alu_control = ALU_ADD;
                    3'b001: alu_control = ALU_SLL; // SLLI
                    3'b010: alu_control = ALU_SLT;  // SLTI
                    3'b011: alu_control = ALU_SLTU; // SLTIU
                    3'b100: alu_control = ALU_XOR;
                    3'b101: alu_control = funct7_5 ? ALU_SRA : ALU_SRL; // SRAI/SRLI
                    3'b110: alu_control = ALU_OR;
                    3'b111: alu_control = ALU_AND;
                endcase
            end

            OP_LOAD: begin
                reg_write   = 1'b1;
                alu_src_b   = 1'b1; // Imm
                mem_to_reg  = 2'b01; // Data memory
                mem_read    = 1'b1;
                alu_control = ALU_ADD; // Address calculation Rs1 + Imm
            end

            OP_STORE: begin
                alu_src_b   = 1'b1; // Imm
                mem_write   = 1'b1;
                alu_control = ALU_ADD; // Address calculation Rs1 + Imm
            end

            OP_BRANCH: begin
                branch    = 1'b1;
                alu_src_b = 1'b0; // RS2
                case (funct3)
                    BR_BEQ, BR_BNE: alu_control = ALU_SUB;
                    BR_BLT, BR_BGE: alu_control = ALU_SLT;
                    BR_BLTU, BR_BGEU: alu_control = ALU_SLTU;
                    default: alu_control = ALU_SUB;
                endcase
            end

            OP_JAL: begin
                jump       = 1'b1;
                reg_write  = 1'b1;
                mem_to_reg = 2'b10; // PC + 4
            end

            OP_JALR: begin
                jump_r     = 1'b1;
                reg_write  = 1'b1;
                alu_src_b  = 1'b1; // Imm
                mem_to_reg = 2'b10; // PC + 4
                alu_control = ALU_ADD; // ALU calculates Rs1 + Imm
            end

            OP_LUI: begin
                reg_write   = 1'b1;
                alu_src_b   = 1'b1; // Imm
                mem_to_reg  = 2'b00; // ALU Result
                alu_control = ALU_LUI;
            end

            OP_AUIPC: begin
                reg_write   = 1'b1;
                alu_src_a   = 1'b1; // PC
                alu_src_b   = 1'b1; // Imm
                mem_to_reg  = 2'b00; // ALU Result (PC + Imm)
                alu_control = ALU_ADD;
            end

            default: begin
                // Illegal instruction: defaults are safe (NOP equivalent)
            end
        endcase
    end

endmodule

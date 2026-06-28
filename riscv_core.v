`include "riscv_defs.v"

module riscv_core (
    input  wire        clk,
    input  wire        rst_n,
    
    // Debug ports to monitor state in testbench
    output wire [31:0] debug_pc,
    output wire [31:0] debug_inst,
    output wire        debug_stall,
    output wire        debug_flush
);

    // =========================================================================
    // Signal Declarations
    // =========================================================================

    // Hazard Unit Wires
    wire [1:0] forward_a;
    wire [1:0] forward_b;
    wire        pc_write;
    wire        if_id_write;
    wire        if_id_flush;
    wire        id_ex_flush;
    wire        ex_mem_flush;

    // IF Stage
    reg  [31:0] pc;
    wire [31:0] next_pc;
    wire [31:0] inst_if;
    wire [31:0] pc_plus_4_if;

    // IF/ID Pipeline Register Wires
    wire [31:0] pc_id;
    wire [31:0] inst_id;

    // ID Stage
    wire [6:0]  opcode_id      = inst_id[6:0];
    wire [2:0]  funct3_id      = inst_id[14:12];
    wire        funct7_5_id    = inst_id[30];
    wire [4:0]  rs1_id         = inst_id[19:15];
    wire [4:0]  rs2_id         = inst_id[24:20];
    wire [4:0]  rd_id          = inst_id[11:7];
    
    wire        reg_write_id;
    wire [1:0]  mem_to_reg_id;
    wire        mem_read_id;
    wire        mem_write_id;
    wire        branch_id;
    wire        jump_id;
    wire        jump_r_id;
    wire        alu_src_a_id;
    wire        alu_src_b_id;
    wire [3:0]  alu_control_id;

    wire [31:0] rs1_val_id;
    wire [31:0] rs2_val_id;
    wire [31:0] imm_id;

    // ID/EX Pipeline Register Wires
    wire [31:0] pc_ex;
    wire [31:0] rs1_val_ex;
    wire [31:0] rs2_val_ex;
    wire [31:0] imm_ex;
    wire [4:0]  rs1_ex;
    wire [4:0]  rs2_ex;
    wire [4:0]  rd_ex;
    wire [2:0]  funct3_ex;
    
    wire        reg_write_ex;
    wire [1:0]  mem_to_reg_ex;
    wire        mem_read_ex;
    wire        mem_write_ex;
    wire        branch_ex;
    wire        jump_ex;
    wire        jump_r_ex;
    wire        alu_src_a_ex;
    wire        alu_src_b_ex;
    wire [3:0]  alu_control_out_ex;

    // EX Stage
    reg  [31:0] op_a_forwarded;
    reg  [31:0] op_b_forwarded;
    wire [31:0] alu_in_a;
    wire [31:0] alu_in_b;
    wire [31:0] alu_result_ex;
    wire        zero_ex;
    wire [31:0] target_pc_ex;
    wire [31:0] pc_plus_4_ex;
    reg         branch_taken_ex;

    // EX/MEM Pipeline Register Wires
    wire [31:0] alu_result_mem;
    wire [31:0] rs2_val_mem;
    wire [4:0]  rd_mem;
    wire [31:0] target_pc_mem;
    wire [31:0] pc_plus_4_mem;
    
    wire        reg_write_mem;
    wire [1:0]  mem_to_reg_mem;
    wire        mem_read_mem;
    wire        mem_write_mem;
    wire        pc_sel_mem; // Registered branch_taken_ex
    wire        zero_mem;   // Unused in this path, but registered for completeness

    // MEM Stage
    wire [31:0] mem_data_mem;

    // MEM/WB Pipeline Register Wires
    wire [31:0] mem_data_wb;
    wire [31:0] alu_result_wb;
    wire [31:0] pc_plus_4_wb;
    wire [4:0]  rd_wb;
    wire        reg_write_wb;
    wire [1:0]  mem_to_reg_wb;

    // WB Stage
    reg  [31:0] wr_data_wb;


    // =========================================================================
    // Instruction Fetch (IF) Stage
    // =========================================================================

    // PC multiplexer selects target if branch/jump is taken in MEM stage
    assign next_pc = pc_sel_mem ? target_pc_mem : pc_plus_4_if;
    assign pc_plus_4_if = pc + 4;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc <= 32'b0;
        end else if (pc_write) begin
            pc <= next_pc;
        end
    end

    // Instruction Memory Instantiation
    imem instruction_memory (
        .addr(pc),
        .inst(inst_if)
    );

    // IF/ID Pipeline Register
    if_id_reg if_id (
        .clk(clk),
        .rst_n(rst_n),
        .write_en(if_id_write),
        .flush(if_id_flush),
        .pc_in(pc),
        .inst_in(inst_if),
        .pc_out(pc_id),
        .inst_out(inst_id)
    );


    // =========================================================================
    // Instruction Decode (ID) Stage
    // =========================================================================

    // Control Unit
    control_unit ctrl (
        .opcode(opcode_id),
        .funct3(funct3_id),
        .funct7_5(funct7_5_id),
        .reg_write(reg_write_id),
        .mem_to_reg(mem_to_reg_id),
        .mem_read(mem_read_id),
        .mem_write(mem_write_id),
        .branch(branch_id),
        .jump(jump_id),
        .jump_r(jump_r_id),
        .alu_src_a(alu_src_a_id),
        .alu_src_b(alu_src_b_id),
        .alu_control(alu_control_id)
    );

    // Register File
    reg_file registers (
        .clk(clk),
        .rst_n(rst_n),
        .rs1(rs1_id),
        .rs2(rs2_id),
        .rd(rd_wb),
        .wr_data(wr_data_wb),
        .wr_en(reg_write_wb),
        .rs1_val(rs1_val_id),
        .rs2_val(rs2_val_id)
    );

    // Immediate Generator
    imm_gen immediate_generator (
        .inst(inst_id),
        .imm(imm_id)
    );

    // ID/EX Pipeline Register
    id_ex_reg id_ex (
        .clk(clk),
        .rst_n(rst_n),
        .flush(id_ex_flush),
        .pc_in(pc_id),
        .rs1_val_in(rs1_val_id),
        .rs2_val_in(rs2_val_id),
        .imm_in(imm_id),
        .rs1_in(rs1_id),
        .rs2_in(rs2_id),
        .rd_in(rd_id),
        .funct3_in(funct3_id),
        .reg_write_in(reg_write_id),
        .mem_to_reg_in(mem_to_reg_id),
        .mem_read_in(mem_read_id),
        .mem_write_in(mem_write_id),
        .branch_in(branch_id),
        .jump_in(jump_id),
        .jump_r_in(jump_r_id),
        .alu_src_a_in(alu_src_a_id),
        .alu_src_b_in(alu_src_b_id),
        .alu_control_in(alu_control_id),
        
        .pc_out(pc_ex),
        .rs1_val_out(rs1_val_ex),
        .rs2_val_out(rs2_val_ex),
        .imm_out(imm_ex),
        .rs1_out(rs1_ex),
        .rs2_out(rs2_ex),
        .rd_out(rd_ex),
        .funct3_out(funct3_ex),
        .reg_write_out(reg_write_ex),
        .mem_to_reg_out(mem_to_reg_ex),
        .mem_read_out(mem_read_ex),
        .mem_write_out(mem_write_ex),
        .branch_out(branch_ex),
        .jump_out(jump_ex),
        .jump_r_out(jump_r_ex),
        .alu_src_a_out(alu_src_a_ex),
        .alu_src_b_out(alu_src_b_ex),
        .alu_control_out(alu_control_out_ex)
    );


    // =========================================================================
    // Execute (EX) Stage
    // =========================================================================

    // Forwarding MUX for A
    always @(*) begin
        case (forward_a)
            2'b10:   op_a_forwarded = alu_result_mem; // Forward from EX/MEM
            2'b01:   op_a_forwarded = wr_data_wb;     // Forward from MEM/WB
            default: op_a_forwarded = rs1_val_ex;     // Use RS1 from reg file
        endcase
    end

    // Forwarding MUX for B
    always @(*) begin
        case (forward_b)
            2'b10:   op_b_forwarded = alu_result_mem; // Forward from EX/MEM
            2'b01:   op_b_forwarded = wr_data_wb;     // Forward from MEM/WB
            default: op_b_forwarded = rs2_val_ex;     // Use RS2 from reg file
        endcase
    end

    // ALU input source selection
    assign alu_in_a = alu_src_a_ex ? pc_ex : op_a_forwarded;
    assign alu_in_b = alu_src_b_ex ? imm_ex : op_b_forwarded;

    // ALU instantiation
    alu arithmetic_logic_unit (
        .alu_in_a(alu_in_a),
        .alu_in_b(alu_in_b),
        .alu_control(alu_control_out_ex),
        .alu_result(alu_result_ex),
        .zero(zero_ex)
    );

    // Target PC calculation
    // JALR target is Rs1 + Imm (computed in ALU). Other branches/jumps are PC + Imm
    assign target_pc_ex = jump_r_ex ? alu_result_ex : (pc_ex + imm_ex);
    assign pc_plus_4_ex = pc_ex + 4;

    // Branch Decision Logic in EX stage
    always @(*) begin
        branch_taken_ex = 1'b0;
        if (branch_ex) begin
            case (funct3_ex)
                BR_BEQ:  branch_taken_ex = zero_ex;
                BR_BNE:  branch_taken_ex = !zero_ex;
                BR_BLT:  branch_taken_ex = alu_result_ex[0]; // SLT result is 1 if true
                BR_BGE:  branch_taken_ex = !alu_result_ex[0];
                BR_BLTU: branch_taken_ex = alu_result_ex[0]; // SLTU result is 1 if true
                BR_BGEU: branch_taken_ex = !alu_result_ex[0];
                default: branch_taken_ex = 1'b0;
            endcase
        end else if (jump_ex || jump_r_ex) begin
            branch_taken_ex = 1'b1; // JAL and JALR are always taken
        end
    end

    // EX/MEM Pipeline Register
    ex_mem_reg ex_mem (
        .clk(clk),
        .rst_n(rst_n),
        .flush(ex_mem_flush),
        
        .alu_result_in(alu_result_ex),
        .rs2_val_in(op_b_forwarded), // Passed for memory store instructions
        .rd_in(rd_ex),
        .target_pc_in(target_pc_ex),
        .pc_plus_4_in(pc_plus_4_ex),
        .reg_write_in(reg_write_ex),
        .mem_to_reg_in(mem_to_reg_ex),
        .mem_read_in(mem_read_ex),
        .mem_write_in(mem_write_ex),
        .branch_in(branch_taken_ex), // Pass the resolved decision as branch_in
        .jump_in(jump_ex),           // Registered for complete state visibility
        .jump_r_in(jump_r_ex),
        .zero_in(zero_ex),
        
        .alu_result_out(alu_result_mem),
        .rs2_val_out(rs2_val_mem),
        .rd_out(rd_mem),
        .target_pc_out(target_pc_mem),
        .pc_plus_4_out(pc_plus_4_mem),
        .reg_write_out(reg_write_mem),
        .mem_to_reg_out(mem_to_reg_mem),
        .mem_read_out(mem_read_mem),
        .mem_write_out(mem_write_mem),
        .branch_out(pc_sel_mem),     // Becomes pc_sel_mem
        .jump_out(),
        .jump_r_out(),
        .zero_out(zero_mem)
    );


    // =========================================================================
    // Memory Access (MEM) Stage
    // =========================================================================

    // Data Memory Instantiation
    dmem data_memory (
        .clk(clk),
        .rst_n(rst_n),
        .mem_read(mem_read_mem),
        .mem_write(mem_write_mem),
        .addr(alu_result_mem),
        .write_data(rs2_val_mem),
        .read_data(mem_data_mem)
    );

    // MEM/WB Pipeline Register
    mem_wb_reg mem_wb (
        .clk(clk),
        .rst_n(rst_n),
        .mem_data_in(mem_data_mem),
        .alu_result_in(alu_result_mem),
        .pc_plus_4_in(pc_plus_4_mem),
        .rd_in(rd_mem),
        .reg_write_in(reg_write_mem),
        .mem_to_reg_in(mem_to_reg_mem),
        
        .mem_data_out(mem_data_wb),
        .alu_result_out(alu_result_wb),
        .pc_plus_4_out(pc_plus_4_wb),
        .rd_out(rd_wb),
        .reg_write_out(reg_write_wb),
        .mem_to_reg_out(mem_to_reg_wb)
    );


    // =========================================================================
    // Write Back (WB) Stage
    // =========================================================================

    // MUX to select writeback data
    always @(*) begin
        case (mem_to_reg_wb)
            2'b00:   wr_data_wb = alu_result_wb; // ALU result / LUI
            2'b01:   wr_data_wb = mem_data_wb;   // Load data
            2'b10:   wr_data_wb = pc_plus_4_wb;  // Link register (JAL/JALR)
            default: wr_data_wb = alu_result_wb;
        endcase
    end


    // =========================================================================
    // Hazard Detection and Forwarding Unit
    // =========================================================================

    hazard_unit hazard_ctrl (
        .id_ex_rs1(rs1_ex),
        .id_ex_rs2(rs2_ex),
        .ex_mem_rd(rd_mem),
        .mem_wb_rd(rd_wb),
        .ex_mem_reg_write(reg_write_mem),
        .mem_wb_reg_write(reg_write_wb),
        
        .id_ex_mem_read(mem_read_ex),
        .id_ex_rd(rd_ex),
        .if_id_rs1(rs1_id),
        .if_id_rs2(rs2_id),
        
        .pc_sel_mem(pc_sel_mem),
        
        .forward_a(forward_a),
        .forward_b(forward_b),
        .pc_write(pc_write),
        .if_id_write(if_id_write),
        .if_id_flush(if_id_flush),
        .id_ex_flush(id_ex_flush),
        .ex_mem_flush(ex_mem_flush)
    );

    // =========================================================================
    // Debug outputs
    // =========================================================================
    assign debug_pc    = pc;
    assign debug_inst  = inst_if;
    assign debug_stall = !pc_write;
    assign debug_flush = pc_sel_mem;

endmodule

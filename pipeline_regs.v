// IF/ID Pipeline Register
module if_id_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        write_en,
    input  wire        flush,
    input  wire [31:0] pc_in,
    input  wire [31:0] inst_in,
    output reg  [31:0] pc_out,
    output reg  [31:0] inst_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_out   <= 32'b0;
            inst_out <= 32'h00000013; // NOP (addi x0, x0, 0)
        end else if (flush) begin
            pc_out   <= 32'b0;
            inst_out <= 32'h00000013; // NOP
        end else if (write_en) begin
            pc_out   <= pc_in;
            inst_out <= inst_in;
        end
    end
endmodule

// ID/EX Pipeline Register
module id_ex_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        flush,
    
    // Data Inputs
    input  wire [31:0] pc_in,
    input  wire [31:0] rs1_val_in,
    input  wire [31:0] rs2_val_in,
    input  wire [31:0] imm_in,
    input  wire [4:0]  rs1_in,
    input  wire [4:0]  rs2_in,
    input  wire [4:0]  rd_in,
    input  wire [2:0]  funct3_in,
    
    // Control Inputs
    input  wire        reg_write_in,
    input  wire [1:0]  mem_to_reg_in,
    input  wire        mem_read_in,
    input  wire        mem_write_in,
    input  wire        branch_in,
    input  wire        jump_in,
    input  wire        jump_r_in,
    input  wire        alu_src_a_in,
    input  wire        alu_src_b_in,
    input  wire [3:0]  alu_control_in,

    // Data Outputs
    output reg  [31:0] pc_out,
    output reg  [31:0] rs1_val_out,
    output reg  [31:0] rs2_val_out,
    output reg  [31:0] imm_out,
    output reg  [4:0]  rs1_out,
    output reg  [4:0]  rs2_out,
    output reg  [4:0]  rd_out,
    output reg  [2:0]  funct3_out,
    
    // Control Outputs
    output reg         reg_write_out,
    output reg  [1:0]  mem_to_reg_out,
    output reg         mem_read_out,
    output reg         mem_write_out,
    output reg         branch_out,
    output reg         jump_out,
    output reg         jump_r_out,
    output reg         alu_src_a_out,
    output reg         alu_src_b_out,
    output reg  [3:0]  alu_control_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_out          <= 32'b0;
            rs1_val_out     <= 32'b0;
            rs2_val_out     <= 32'b0;
            imm_out         <= 32'b0;
            rs1_out         <= 5'b0;
            rs2_out         <= 5'b0;
            rd_out          <= 5'b0;
            funct3_out      <= 3'b0;
            
            reg_write_out   <= 1'b0;
            mem_to_reg_out  <= 2'b00;
            mem_read_out    <= 1'b0;
            mem_write_out   <= 1'b0;
            branch_out      <= 1'b0;
            jump_out        <= 1'b0;
            jump_r_out      <= 1'b0;
            alu_src_a_out   <= 1'b0;
            alu_src_b_out   <= 1'b0;
            alu_control_out <= 4'b0;
        end else if (flush) begin
            pc_out          <= 32'b0;
            rs1_val_out     <= 32'b0;
            rs2_val_out     <= 32'b0;
            imm_out         <= 32'b0;
            rs1_out         <= 5'b0;
            rs2_out         <= 5'b0;
            rd_out          <= 5'b0;
            funct3_out      <= 3'b0;
            
            reg_write_out   <= 1'b0;
            mem_to_reg_out  <= 2'b00;
            mem_read_out    <= 1'b0;
            mem_write_out   <= 1'b0;
            branch_out      <= 1'b0;
            jump_out        <= 1'b0;
            jump_r_out      <= 1'b0;
            alu_src_a_out   <= 1'b0;
            alu_src_b_out   <= 1'b0;
            alu_control_out <= 4'b0;
        end else begin
            pc_out          <= pc_in;
            rs1_val_out     <= rs1_val_in;
            rs2_val_out     <= rs2_val_in;
            imm_out         <= imm_in;
            rs1_out         <= rs1_in;
            rs2_out         <= rs2_in;
            rd_out          <= rd_in;
            funct3_out      <= funct3_in;
            
            reg_write_out   <= reg_write_in;
            mem_to_reg_out  <= mem_to_reg_in;
            mem_read_out    <= mem_read_in;
            mem_write_out   <= mem_write_in;
            branch_out      <= branch_in;
            jump_out        <= jump_in;
            jump_r_out      <= jump_r_in;
            alu_src_a_out   <= alu_src_a_in;
            alu_src_b_out   <= alu_src_b_in;
            alu_control_out <= alu_control_in;
        end
    end
endmodule

// EX/MEM Pipeline Register
module ex_mem_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        flush,
    
    // Data Inputs
    input  wire [31:0] alu_result_in,
    input  wire [31:0] rs2_val_in,
    input  wire [4:0]  rd_in,
    input  wire [31:0] target_pc_in,
    input  wire [31:0] pc_plus_4_in,
    
    // Control Inputs
    input  wire        reg_write_in,
    input  wire [1:0]  mem_to_reg_in,
    input  wire        mem_read_in,
    input  wire        mem_write_in,
    input  wire        branch_in,
    input  wire        jump_in,
    input  wire        jump_r_in,
    input  wire        zero_in,
    
    // Data Outputs
    output reg  [31:0] alu_result_out,
    output reg  [31:0] rs2_val_out,
    output reg  [4:0]  rd_out,
    output reg  [31:0] target_pc_out,
    output reg  [31:0] pc_plus_4_out,
    
    // Control Outputs
    output reg         reg_write_out,
    output reg  [1:0]  mem_to_reg_out,
    output reg         mem_read_out,
    output reg         mem_write_out,
    output reg         branch_out,
    output reg         jump_out,
    output reg         jump_r_out,
    output reg         zero_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            alu_result_out <= 32'b0;
            rs2_val_out    <= 32'b0;
            rd_out         <= 5'b0;
            target_pc_out  <= 32'b0;
            pc_plus_4_out  <= 32'b0;
            
            reg_write_out  <= 1'b0;
            mem_to_reg_out <= 2'b00;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            branch_out     <= 1'b0;
            jump_out       <= 1'b0;
            jump_r_out     <= 1'b0;
            zero_out       <= 1'b0;
        end else if (flush) begin
            alu_result_out <= 32'b0;
            rs2_val_out    <= 32'b0;
            rd_out         <= 5'b0;
            target_pc_out  <= 32'b0;
            pc_plus_4_out  <= 32'b0;
            
            reg_write_out  <= 1'b0;
            mem_to_reg_out <= 2'b00;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            branch_out     <= 1'b0;
            jump_out       <= 1'b0;
            jump_r_out     <= 1'b0;
            zero_out       <= 1'b0;
        end else begin
            alu_result_out <= alu_result_in;
            rs2_val_out    <= rs2_val_in;
            rd_out         <= rd_in;
            target_pc_out  <= target_pc_in;
            pc_plus_4_out  <= pc_plus_4_in;
            
            reg_write_out  <= reg_write_in;
            mem_to_reg_out <= mem_to_reg_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
            branch_out     <= branch_in;
            jump_out       <= jump_in;
            jump_r_out     <= jump_r_in;
            zero_out       <= zero_in;
        end
    end
endmodule

// MEM/WB Pipeline Register
module mem_wb_reg (
    input  wire        clk,
    input  wire        rst_n,
    
    // Data Inputs
    input  wire [31:0] mem_data_in,
    input  wire [31:0] alu_result_in,
    input  wire [31:0] pc_plus_4_in,
    input  wire [4:0]  rd_in,
    
    // Control Inputs
    input  wire        reg_write_in,
    input  wire [1:0]  mem_to_reg_in,
    
    // Data Outputs
    output reg  [31:0] mem_data_out,
    output reg  [31:0] alu_result_out,
    output reg  [31:0] pc_plus_4_out,
    output reg  [4:0]  rd_out,
    
    // Control Outputs
    output reg         reg_write_out,
    output reg  [1:0]  mem_to_reg_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mem_data_out   <= 32'b0;
            alu_result_out <= 32'b0;
            pc_plus_4_out  <= 32'b0;
            rd_out         <= 5'b0;
            
            reg_write_out  <= 1'b0;
            mem_to_reg_out <= 2'b00;
        end else begin
            mem_data_out   <= mem_data_in;
            alu_result_out <= alu_result_in;
            pc_plus_4_out  <= pc_plus_4_in;
            rd_out         <= rd_in;
            
            reg_write_out  <= reg_write_in;
            mem_to_reg_out <= mem_to_reg_in;
        end
    end
endmodule

module hazard_unit (
    // Inputs for Forwarding
    input  wire [4:0] id_ex_rs1,
    input  wire [4:0] id_ex_rs2,
    input  wire [4:0] ex_mem_rd,
    input  wire [4:0] mem_wb_rd,
    input  wire       ex_mem_reg_write,
    input  wire       mem_wb_reg_write,

    // Inputs for Load-Use Stall
    input  wire       id_ex_mem_read, // 1 if instruction in EX is load
    input  wire [4:0] id_ex_rd,
    input  wire [4:0] if_id_rs1,
    input  wire [4:0] if_id_rs2,

    // Input for Control Flush (from MEM stage)
    input  wire       pc_sel_mem, // 1 if branch taken or jump in MEM stage

    // Outputs
    output reg  [1:0] forward_a,
    output reg  [1:0] forward_b,
    output reg        pc_write,
    output reg        if_id_write,
    output reg        if_id_flush,
    output reg        id_ex_flush,
    output reg        ex_mem_flush
);

    // Forwarding logic
    always @(*) begin
        // Default: use registers from register file (via ID/EX)
        forward_a = 2'b00;
        forward_b = 2'b00;

        // Forward A from EX/MEM stage
        if (ex_mem_reg_write && (ex_mem_rd != 5'b0) && (ex_mem_rd == id_ex_rs1)) begin
            forward_a = 2'b10;
        end
        // Forward A from MEM/WB stage
        else if (mem_wb_reg_write && (mem_wb_rd != 5'b0) && (mem_wb_rd == id_ex_rs1)) begin
            forward_a = 2'b01;
        end

        // Forward B from EX/MEM stage
        if (ex_mem_reg_write && (ex_mem_rd != 5'b0) && (ex_mem_rd == id_ex_rs2)) begin
            forward_b = 2'b10;
        end
        // Forward B from MEM/WB stage
        else if (mem_wb_reg_write && (mem_wb_rd != 5'b0) && (mem_wb_rd == id_ex_rs2)) begin
            forward_b = 2'b01;
        end
    end

    // Stall and Flush logic
    always @(*) begin
        // Default: normal operation
        pc_write     = 1'b1;
        if_id_write  = 1'b1;
        if_id_flush  = 1'b0;
        id_ex_flush  = 1'b0;
        ex_mem_flush = 1'b0;

        // 1. Load-use stall (highest priority if no branch flush is active)
        if (id_ex_mem_read && ((id_ex_rd == if_id_rs1) || (id_ex_rd == if_id_rs2)) && (id_ex_rd != 5'b0)) begin
            pc_write    = 1'b0; // Freeze PC
            if_id_write = 1'b0; // Freeze IF/ID
            id_ex_flush = 1'b1; // Clear control signals in ID/EX (inject NOP)
        end

        // 2. Control hazard branch flush (overrides load-use stall since branch changes control flow)
        if (pc_sel_mem) begin
            pc_write     = 1'b1; // Force PC to update to branch target
            if_id_write  = 1'b1; // Force IF/ID to load new instruction at target next cycle
            if_id_flush  = 1'b1; // Flush IF/ID (NOP)
            id_ex_flush  = 1'b1; // Flush ID/EX (NOP)
            ex_mem_flush = 1'b1; // Flush EX/MEM (NOP)
        end
    end

endmodule

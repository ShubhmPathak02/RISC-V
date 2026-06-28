module reg_file (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,
    input  wire [31:0] wr_data,
    input  wire        wr_en,
    output wire [31:0] rs1_val,
    output wire [31:0] rs2_val
);

    reg [31:0] registers [31:0];
    integer i;

    // Asynchronous reads
    // If we write on the falling edge, decode reads the value on the second half of the cycle.
    // However, to make it even safer, we can also add internal bypass:
    // if we read and write the same register in the same cycle, we forward the write data.
    assign rs1_val = (rs1 == 5'b0) ? 32'b0 : 
                     ((wr_en && (rd == rs1)) ? wr_data : registers[rs1]);
    assign rs2_val = (rs2 == 5'b0) ? 32'b0 : 
                     ((wr_en && (rd == rs2)) ? wr_data : registers[rs2]);

    // Synchronous write (on falling edge to avoid write-back conflicts)
    always @(negedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'b0;
            end
        end else if (wr_en && rd != 5'b0) begin
            registers[rd] <= wr_data;
        end
    end

endmodule

module dmem (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] addr,
    input  wire [31:0] write_data,
    output wire [31:0] read_data
);

    reg [31:0] ram [0:1023]; // 4KB data memory (1024 words)
    integer i;

    // Synchronous write
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 1024; i = i + 1) begin
                ram[i] <= 32'b0;
            end
        end else if (mem_write) begin
            ram[addr[11:2]] <= write_data;
        end
    end

    // Asynchronous read
    assign read_data = mem_read ? ram[addr[11:2]] : 32'b0;

endmodule

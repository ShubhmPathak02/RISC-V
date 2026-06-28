module imem (
    input  wire [31:0] addr,
    output wire [31:0] inst
);

    reg [31:0] ram [0:1023]; // 4KB instruction memory (1024 words)

    // Asynchronous read
    // Map address bytes to words: addr[11:2]
    assign inst = ram[addr[11:2]];

    // Helper task to load code (called by testbench)
    task load_program;
        input [256*8-1:0] file_path;
        begin
            $readmemh(file_path, ram);
        end
    endtask

endmodule

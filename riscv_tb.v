`timescale 1ns / 1ps

module riscv_tb;

    reg clk;
    reg rst_n;
    
    wire [31:0] debug_pc;
    wire [31:0] debug_inst;
    wire        debug_stall;
    wire        debug_flush;

    // Instantiate Unit Under Test (UUT)
    riscv_core uut (
        .clk(clk),
        .rst_n(rst_n),
        .debug_pc(debug_pc),
        .debug_inst(debug_inst),
        .debug_stall(debug_stall),
        .debug_flush(debug_flush)
    );

    // Clock generator (50 MHz, 20ns period)
    always #10 clk = ~clk;

    // Monitor register values using hierarchical path
    // x0 to x15 are sufficient to trace
    wire [31:0] x1  = uut.registers.registers[1];
    wire [31:0] x2  = uut.registers.registers[2];
    wire [31:0] x3  = uut.registers.registers[3];
    wire [31:0] x4  = uut.registers.registers[4];
    wire [31:0] x5  = uut.registers.registers[5];
    wire [31:0] x6  = uut.registers.registers[6];
    wire [31:0] x7  = uut.registers.registers[7];
    wire [31:0] x8  = uut.registers.registers[8];
    wire [31:0] x9  = uut.registers.registers[9];
    wire [31:0] x10 = uut.registers.registers[10];
    wire [31:0] x11 = uut.registers.registers[11];
    wire [31:0] x12 = uut.registers.registers[12];
    
    // Monitor memory values using hierarchical path
    wire [31:0] mem_addr_4 = uut.data_memory.ram[1]; // 4 >> 2 = 1
    wire [31:0] mem_addr_8 = uut.data_memory.ram[2]; // 8 >> 2 = 2

    initial begin
        $dumpfile("riscv_sim.vcd");
        $dumpvars(0, riscv_tb);
        // Initialize inputs
        clk   = 0;
        rst_n = 0;
        
        $display("==================================================");
        $display("Starting RISC-V 5-Stage Pipeline Simulation...");
        $display("==================================================");

        // Load test program from hex file
        uut.instruction_memory.load_program("program.hex");

        // Hold reset for 40ns
        #40;
        rst_n = 1;
        
        $display("Reset released at 40ns");
        $display("Cycle  | PC       | Instruction | Stall | Flush | x1       | x2       | x3       | x8       | x12      | RAM[4]   | RAM[8]");
        $display("-------|----------|-------------|-------|-------|----------|----------|----------|----------|----------|----------|----------");

        // Run simulation for 130 cycles (2600ns)
        repeat (130) begin
            @(posedge clk);
            #1; // Wait 1ns for signals to settle before printing
            $display("%5d  | 0x%h | 0x%h  |   %b   |   %b   | 0x%h | 0x%h | 0x%h | 0x%h | 0x%h | 0x%h | 0x%h", 
                     $time/20 - 2, debug_pc, debug_inst, debug_stall, debug_flush, x1, x2, x3, x8, x12, mem_addr_4, mem_addr_8);
        end

        // Perform assertions to verify correctness
        $display("\n======================= VERIFICATION =======================");
        $display("Expected register and memory state:");
        $display("x1 = 10, x2 = 20, x3 = 30, x4 = 20, x5 = 40, x6 = 8, x7 = 12, x8 = 30, x9 = 40");
        $display("x10 = 5, x11 = 5, x12 = 10 (accumulator result)");
        $display("RAM[4] = 30, RAM[8] = 10");
        $display("------------------------------------------------------------");
        $display("Actual register and memory state:");
        $display("x1  = %0d (Expected: 10)", x1);
        $display("x2  = %0d (Expected: 20)", x2);
        $display("x3  = %0d (Expected: 30)", x3);
        $display("x4  = %0d (Expected: 20)", x4);
        $display("x5  = %0d (Expected: 40)", x5);
        $display("x6  = %0d (Expected: 8)", x6);
        $display("x7  = %0d (Expected: 12)", x7);
        $display("x8  = %0d (Expected: 30)", x8);
        $display("x9  = %0d (Expected: 40)", x9);
        $display("x10 = %0d (Expected: 5)", x10);
        $display("x11 = %0d (Expected: 5)", x11);
        $display("x12 = %0d (Expected: 10)", x12);
        $display("RAM[4] = %0d (Expected: 30)", mem_addr_4);
        $display("RAM[8] = %0d (Expected: 10)", mem_addr_8);

        if (x1 == 10 && x2 == 20 && x3 == 30 && x4 == 20 && x5 == 40 && x6 == 8 && 
            x7 == 12 && x8 == 30 && x9 == 40 && x10 == 5 && x11 == 5 && x12 == 10 && 
            mem_addr_4 == 30 && mem_addr_8 == 10) begin
            $display(">>> SUCCESS: Pipelined RV32I Core works correctly! <<<");
        end else begin
            $display(">>> FAILURE: Core state mismatch! <<<");
        end
        $display("============================================================\n");
        
        $finish;
    end

endmodule

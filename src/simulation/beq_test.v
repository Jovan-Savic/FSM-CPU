// Testbench for BEQ instruction
// Tests:
//   1) BEQ with equal operands (R1=5, R2=5) => should jump to addr 12
//   2) BEQ with unequal operands (R1=5, R3=7) => should NOT jump
//
// Expected output sequence: 5, 5
//   - First OUT at addr 12 outputs R1 = 5  (jump taken)
//   - Second OUT at addr 15 outputs R2 = 5 (jump NOT taken, falls through)
//
// If BEQ is broken:
//   - If jump NOT taken when it should be: OUT R3 = 7 appears first
//   - If jump taken when it shouldn't be: OUT R3 = 7 appears second

module beq_test;

    parameter ADDR_WIDTH = 6;
    parameter DATA_WIDTH = 16;

    reg clk, rst_n;
    reg control;
    reg [DATA_WIDTH-1:0] cpu_in;

    wire we;
    wire [ADDR_WIDTH-1:0] addr;
    wire [DATA_WIDTH-1:0] data;
    wire [DATA_WIDTH-1:0] mem_out;
    wire [DATA_WIDTH-1:0] cpu_out;
    wire [ADDR_WIDTH-1:0] pc;
    wire [ADDR_WIDTH-1:0] sp;
    wire status;

    // Memory
    memory #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .FILE_NAME("mem_init_beq_test.mif")
    ) MEM (
        .clk(clk),
        .we(we),
        .addr(addr),
        .data(data),
        .out(mem_out)
    );

    // CPU
    cpu #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) CPU (
        .clk(clk),
        .rst_n(rst_n),
        .mem(mem_out),
        .in(cpu_in),
        .control(control),
        .status(status),
        .we(we),
        .addr(addr),
        .data(data),
        .out(cpu_out),
        .pc(pc),
        .sp(sp)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    integer out_count;

    initial begin
        rst_n = 0;
        control = 0;
        cpu_in = 0;
        out_count = 0;

        #12 rst_n = 1;

        $display("========================================");
        $display(" BEQ Instruction Test");
        $display("========================================");
        $display(" Program:");
        $display("   R1=5, R2=5, R3=7");
        $display("   Test1: BEQ R1, R2, 12 (equal => jump)");
        $display("   Test2: BEQ R1, R3, 17 (not equal => no jump)");
        $display("   Expected outputs: 5, 5");
        $display("========================================");

        // Wait for program to reach HALT
        wait(pc == 6'd16 || pc == 6'd18 || pc == 6'd11);
        #100;

        $display("========================================");
        if (out_count == 2)
            $display(" TEST PASSED: Got 2 outputs as expected.");
        else
            $display(" TEST FAILED: Expected 2 outputs, got %0d.", out_count);
        $display("========================================");

        $finish;
    end

    // Monitor outputs
    always @(posedge clk) begin
        if (rst_n) begin
            // Detect OUT instruction completion by monitoring cpu_out changes
        end
    end

    // Monitor PC and output
    reg [DATA_WIDTH-1:0] prev_out;
    initial prev_out = 0;

    always @(posedge clk) begin
        if (rst_n && cpu_out !== prev_out) begin
            if (cpu_out != 0 || prev_out != 0) begin
                $display(" [t=%0t] OUT = %0d (0x%04h)  PC=%0d", $time, cpu_out, cpu_out, pc);
                out_count = out_count + 1;
            end
            prev_out <= cpu_out;
        end
    end

    // Timeout watchdog
    initial begin
        #50000;
        $display(" TIMEOUT: Test did not complete in time.");
        $finish;
    end

endmodule

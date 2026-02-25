module top #(
    parameter DIVISOR = 50000000,
    parameter FILE_NAME = "mem_init.mif",
    parameter ADDR_WIDTH = 6,
    parameter DATA_WIDTH = 16
)(
    input clk,
    input rst_n,
    input [1:0] kbd,
    input [2:0] btn,
    input [8:0] sw,
    output [13:0] mnt,
    output [9:0] led,
    output [27:0] ssd
);

    wire slow_clk, status, control;
    wire [15:0] ps2_code;
    wire [23:0] scan_num;
    
    wire we;
    wire [ADDR_WIDTH-1:0] addr;
    wire [ADDR_WIDTH-1:0] pc;
    wire [ADDR_WIDTH-1:0] sp;

    wire [DATA_WIDTH-1:0] data;
    wire [DATA_WIDTH-1:0] mem;
    wire [DATA_WIDTH-1:0] cpu_out;
    wire [DATA_WIDTH-1:0] cpu_in;

    wire [DATA_WIDTH-1:0] mem_out;

    wire [3:0] pc_ones, pc_tens, sp_ones, sp_tens;

    assign led[9:6] = 1'b0;
    assign led[5] = status;
    assign led[4:0] = cpu_out[4:0];


    clk_div #(
        .DIVISOR(DIVISOR)
    ) CLK_DIV (
        .clk(clk),
        .rst_n(rst_n),
        .out(slow_clk)
    );

    memory #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .FILE_NAME (FILE_NAME)
    ) MEMORY (
        .clk(slow_clk),
        .we(we),
        .addr(addr),
        .data(data),
        .out(mem_out)
    );

    cpu #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) CPU (
        .clk(slow_clk),
        .rst_n(rst_n),
        .in(cpu_in),
        .mem(mem_out),
        .we(we),
        .addr(addr),
        .data(data),
        .pc(pc),
        .sp(sp),
        .out(cpu_out),
        .status(status),
        .control(control)
    );

    ps2 PS2 (
        .clk(clk),
        .rst_n(rst_n),
        .ps2_clk(kbd[0]),
        .ps2_data(kbd[1]),
        .code(ps2_code)
    );

    scan_codes SCAN_CODES (
        .clk(slow_clk),
        .rst_n(rst_n),
        .code(ps2_code),
        .status(status),
        .control(control),
        .num(cpu_in[3:0])
    );

    color_codes COLOR_CODES (
        .num(cpu_out[5:0]),
        .code(scan_num)
    );

    vga VGA (
        .clk(clk),
        .rst_n(rst_n),
        .code(scan_num),
        .hsync(mnt[13]),
        .vsync(mnt[12]),
        .red(mnt[11:8]),
        .green(mnt[7:4]),
        .blue(mnt[3:0])
    );


    bcd BCD_PC (pc,pc_ones,pc_tens);
    ssd SSD0 (pc_ones,ssd[6:0]);
    ssd SSD1 (pc_tens,ssd[13:7]);

    bcd BCD_SP (sp,sp_ones,sp_tens);
    ssd SSD2 (sp_ones,ssd[20:14]);
    ssd SSD3 (sp_tens,ssd[27:21]);

endmodule
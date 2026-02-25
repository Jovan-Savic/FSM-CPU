module mem2(clk, rst_n, we, addr, data, out);

input clk;
input rst_n;
input we;
input [3:0] addr;
input [15:0] data;
output [15:0] out;

mem mem_low(clk, rst_n, we, addr, data[7:0], out[7:0]);
mem mem_high(clk, rst_n, we, addr, data[15:8], out[15:8]);



endmodule
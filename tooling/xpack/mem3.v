module mem3 (clk, rst_n, we, addr, data, out);

input clk;
input rst_n;
input we;
input [4:0] addr;
input [7:0] data;
output [7:0] out;

wire bank = addr[4];
wire [3:0] subaddr = addr[3:0];
wire [7:0] out_low, out_high;


wire we0 = we & ~bank;
wire we1 = we & bank;

mem mem_low(clk, rst_n, we0, subaddr, data, out_low);
mem mem_high(clk, rst_n, we1, subaddr, data, out_high);

assign out = bank ? out_high : out_low;

endmodule
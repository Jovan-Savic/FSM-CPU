module top2;

reg clk, rst_n;
reg we;
reg [3:0] addr;
reg [15:0] data;
wire [15:0] out;


mem2 mem_inst(clk, rst_n, we, addr, data, out);

integer i;

initial begin
    rst_n = 1'b0; clk = 1'b0; we = 1'b0; addr = 4'h0; data = 16'h00;
    #2 rst_n = 1'b1; 

    for(i=0; i<16; i=i+1) begin
        @(negedge clk);
        we = 1'b1;
        addr = i[3:0];
        data = {$random} % 65536;
    end
     @(negedge clk);
     we = 1'b0;  
    /*
    for(i=0; i<16; i=i+1) begin
        @(negedge clk);
        addr = i[3:0];
    end
    */
    #10 $finish;
end




always @(out)
    //if (!we)
    $strobe("Vreme = %4d, Adresa = %4b, Podatak = %16b, Upis = %1b, Izlaz = %16b", $time, addr, data, we, out);
always #5 clk = ~clk;
endmodule

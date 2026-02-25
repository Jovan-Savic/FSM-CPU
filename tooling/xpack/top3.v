module top3;

reg clk, rst_n;
reg we;
reg [4:0] addr;
reg [7:0] data;
wire [7:0] out;


mem3 mem_inst(clk, rst_n, we, addr, data, out);

integer i;

initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

initial begin
    rst_n = 1'b0; clk = 1'b0; we = 1'b0; addr = 5'h00; data = 8'h00;
    #2 rst_n = 1'b1; 

    for(i=0; i<32; i=i+1) begin
        @(negedge clk);
        we = 1'b1;
        addr = i[4:0];
        data = {$random} % 256;
    end

     @(negedge clk);
     we = 1'b0;  
    
    #10 $finish;
end




always @(out)
    //if (!we)
    if (rst_n) begin
    $strobe("Vreme = %4d, Adresa = %5b, Podatak = %8b, Upis = %1b, Izlaz = %8b", $time, addr, data, we, out);
    end
endmodule

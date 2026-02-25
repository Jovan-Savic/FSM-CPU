module register(
    input clk,         
    input rst_n,
    input cl,            
    input ld,            
    input [3:0] in,      
    input inc,           
    input dec,           
    input sr,            
    input ir,            
    input sl,            
    input il,            
    output reg [3:0] out 
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out <= 4'b0000;
        end
        else begin
            if (cl) begin
                out <= 4'b0000;
            end
            else if (ld) begin
                out <= in;
            end
            else if (inc) begin
                out <= out + 1;
            end
            else if (dec) begin
                out <= out - 1;
            end
            else if (sr) begin
                out <= {ir, out[3:1]};
            end
            else if (sl) begin
                out <= {out[2:0], il};
            end
        end
    end

endmodule

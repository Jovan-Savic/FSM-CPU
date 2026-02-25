module register #(
    parameter DATA_WIDTH = 16
)(
    input clk,         
    input rst_n,
    input cl,            
    input ld,            
    input [DATA_WIDTH-1:0] in,      
    input inc,           
    input dec,           
    input sr,            
    input ir,            
    input sl,            
    input il,            
    output reg [DATA_WIDTH-1:0] out 
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out <= {DATA_WIDTH{1'b0}};
        end
        else begin
            if (cl) begin
                out <= {DATA_WIDTH{1'b0}};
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
                out <= {ir, out[DATA_WIDTH-1:1]};
            end
            else if (sl) begin
                out <= {out[DATA_WIDTH-2:0], il};
            end
        end
    end

endmodule

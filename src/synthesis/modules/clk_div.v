module clk_div #(
    parameter DIVISOR = 50000000
)(
    input clk,
    input rst_n,
    output reg out
);

    reg [32:0] cnt_reg, cnt_next;

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            cnt_reg <= 0;
            out <= 1'b0;
        end
        else begin
            cnt_reg <= cnt_next;
            if (cnt_reg == DIVISOR/2 - 1) begin
                out <= ~out;
            end
        end
    end

    always @(*) begin
        if (cnt_reg == DIVISOR/2 - 1) begin
            cnt_next = 0;
        end
        else begin
            cnt_next = cnt_reg + 1;
        end
    end

endmodule

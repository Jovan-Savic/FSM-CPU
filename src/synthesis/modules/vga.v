module vga (
    input clk,
    input rst_n,
    input [23:0] code,
    output hsync,
    output vsync,
    output [3:0] red,
    output [3:0] green,
    output [3:0] blue
);

    // 800x600 @ 60Hz VGA timing
    // Horizontal
    localparam H_VISIBLE    = 800;
    localparam H_FRONT      = 56;
    localparam H_SYNC       = 120;
    localparam H_BACK       = 64;
    localparam H_TOTAL      = 1040;  // 800 + 56 + 120 + 64

    // Vertical
    localparam V_VISIBLE    = 600;
    localparam V_FRONT      = 37;
    localparam V_SYNC       = 6;
    localparam V_BACK       = 23;
    localparam V_TOTAL      = 666;   // 600 + 37 + 6 + 23

    reg [11:0] h_count_q, h_count_d;
    reg [11:0] v_count_q, v_count_d;

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            h_count_q <= 12'd0;
            v_count_q <= 12'd0;
        end else begin
            h_count_q <= h_count_d;
            v_count_q <= v_count_d;
        end
    end

    always @(*) begin
        h_count_d = h_count_q;
        v_count_d = v_count_q;

        if (h_count_q == H_TOTAL - 1) begin
            h_count_d = 12'd0;
            if (v_count_q == V_TOTAL - 1)
                v_count_d = 12'd0;
            else
                v_count_d = v_count_q + 1'b1;
        end else begin
            h_count_d = h_count_q + 1'b1;
        end
    end

    // Sync signals (active high for 800x600)
    assign hsync = (h_count_q >= (H_VISIBLE + H_FRONT) && h_count_q < (H_VISIBLE + H_FRONT + H_SYNC));
    assign vsync = (v_count_q >= (V_VISIBLE + V_FRONT) && v_count_q < (V_VISIBLE + V_FRONT + V_SYNC));

    // Visible area
    wire visible = (h_count_q < H_VISIBLE) && (v_count_q < V_VISIBLE);

    // Left half: code[23:12], Right half: code[11:0]
    wire [11:0] color = (h_count_q < (H_VISIBLE / 2)) ? code[23:12] : code[11:0];

    assign red   = visible ? color[11:8] : 4'd0;
    assign green = visible ? color[7:4]  : 4'd0;
    assign blue  = visible ? color[3:0]  : 4'd0;

endmodule
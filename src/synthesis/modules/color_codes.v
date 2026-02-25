module color_codes (
    input [5:0] num,
    output reg [23:0] code
);

    // Each digit of a 2-digit number gets a 12-bit color
    // Upper 12 bits = tens digit color, lower 12 bits = units digit color
    // Each 12-bit color is RGB (4 bits red, 4 bits green, 4 bits blue)

    wire [3:0] tens = num / 10;
    wire [3:0] ones = num % 10;

    reg [11:0] color_tens, color_ones;

    always @(*) begin
        case (tens)
            4'd0: color_tens = 12'h000;  // Black
            4'd1: color_tens = 12'hF00;  // Red
            4'd2: color_tens = 12'hF80;  // Orange
            4'd3: color_tens = 12'hFF0;  // Yellow
            4'd4: color_tens = 12'h0F0;  // Green
            4'd5: color_tens = 12'h0FF;  // Cyan
            4'd6: color_tens = 12'h08F;  // Light blue
            4'd7: color_tens = 12'h00F;  // Blue
            4'd8: color_tens = 12'hF0F;  // Magenta
            4'd9: color_tens = 12'hFFF;  // White
            default: color_tens = 12'h000;
        endcase

        case (ones)
            4'd0: color_ones = 12'h000;  // Black
            4'd1: color_ones = 12'hF00;  // Red
            4'd2: color_ones = 12'hF80;  // Orange
            4'd3: color_ones = 12'hFF0;  // Yellow
            4'd4: color_ones = 12'h0F0;  // Green
            4'd5: color_ones = 12'h0FF;  // Cyan
            4'd6: color_ones = 12'h08F;  // Light blue
            4'd7: color_ones = 12'h00F;  // Blue
            4'd8: color_ones = 12'hF0F;  // Magenta
            4'd9: color_ones = 12'hFFF;  // White
            default: color_ones = 12'h000;
        endcase

        code = {color_tens, color_ones};
    end

endmodule
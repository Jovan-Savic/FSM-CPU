module scan_codes (
    input clk,
    input rst_n,
    input [15:0] code,
    input status,
    output control,
    output [3:0] num
);

    reg control_d, control_q;
    reg [3:0] num_d, num_q;
    reg [15:0] last_code_d, last_code_q;

    assign control = control_q;
    assign num = num_q;

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            control_q <= 1'b0;
            num_q <= 4'd0;
            last_code_q <= 16'h0000;
        end else begin
            control_q <= control_d;
            num_q <= num_d;
            last_code_q <= last_code_d;
        end
    end

    always @(*) begin
        control_d = control_q;
        num_d = num_q;
        last_code_d = code;

        if (!status) begin
            // CPU consumed the input, clear control
            control_d = 1'b0;
        end else if (status && !control_q && last_code_q != code) begin
            // New code arrived while CPU is waiting
            if (code[15:8] == 8'hF0) begin
                case (code[7:0])
                    8'h45: begin num_d = 4'd0; control_d = 1'b1; end
                    8'h16: begin num_d = 4'd1; control_d = 1'b1; end
                    8'h1E: begin num_d = 4'd2; control_d = 1'b1; end
                    8'h26: begin num_d = 4'd3; control_d = 1'b1; end
                    8'h25: begin num_d = 4'd4; control_d = 1'b1; end
                    8'h2E: begin num_d = 4'd5; control_d = 1'b1; end
                    8'h36: begin num_d = 4'd6; control_d = 1'b1; end
                    8'h3D: begin num_d = 4'd7; control_d = 1'b1; end
                    8'h3E: begin num_d = 4'd8; control_d = 1'b1; end
                    8'h46: begin num_d = 4'd9; control_d = 1'b1; end
                    default: ;
                endcase
            end
        end
    end

endmodule
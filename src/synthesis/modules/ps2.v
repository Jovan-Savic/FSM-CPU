module ps2 (
    input clk,
    input rst_n,
    input ps2_clk,
    input ps2_data,
    output [15:0] code
);

    // Debounced PS2 clock
    wire ps2_clk_deb;

    debouncer deb_inst (
        .clk(clk),
        .rst_n(rst_n),
        .in(ps2_clk),
        .out(ps2_clk_deb)
    );

    // States
    localparam [1:0]
        STATE_IDLE    = 2'd0,
        STATE_DATA    = 2'd1,
        STATE_PARITY  = 2'd2,
        STATE_STOP    = 2'd3;

    reg [1:0]  state_reg, state_next;
    reg [15:0] code_reg, code_next;
    reg [7:0]  curr_reg, curr_next;
    reg [2:0]  cnt_reg, cnt_next;
    reg        parity_reg, parity_next;

    assign code = code_reg;

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            state_reg  <= STATE_IDLE;
            code_reg   <= 16'd0;
            curr_reg   <= 8'd0;
            cnt_reg    <= 3'd0;
            parity_reg <= 1'b0;
        end else begin
            state_reg  <= state_next;
            code_reg   <= code_next;
            curr_reg   <= curr_next;
            cnt_reg    <= cnt_next;
            parity_reg <= parity_next;
        end
    end

    always @(negedge ps2_clk_deb) begin
        state_next  = state_reg;
        code_next   = code_reg;
        curr_next   = curr_reg;
        cnt_next    = cnt_reg;
        parity_next = parity_reg;

        case (state_reg)
            STATE_IDLE: begin
                if (ps2_data == 1'b0) begin
                    cnt_next   = 3'd0;
                    state_next = STATE_DATA;
                end
            end

            STATE_DATA: begin
                curr_next = {ps2_data, curr_reg[7:1]};
                cnt_next  = cnt_reg + 1'b1;
                if (cnt_reg == 3'd7)
                    state_next = STATE_PARITY;
            end

            STATE_PARITY: begin
                parity_next = ps2_data;
                state_next  = STATE_STOP;
            end

            STATE_STOP: begin
                if (^{curr_reg, parity_reg} == 1'b1 && ps2_data == 1'b1)
                    code_next = {code_reg[7:0], curr_reg[7:0]};
                state_next = STATE_IDLE;
            end
        endcase
    end

endmodule
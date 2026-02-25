module cpu #(
    parameter ADDR_WIDTH = 6,
    parameter DATA_WIDTH = 16
)(
    input clk,
    input rst_n,
    input [DATA_WIDTH-1:0] mem,
    input [DATA_WIDTH-1:0] in,
    input control,
    output status,
    output we,
    output [ADDR_WIDTH-1:0] addr,
    output [DATA_WIDTH-1:0] data,
    output [DATA_WIDTH-1:0] out,
    output [ADDR_WIDTH-1:0] pc,
    output [ADDR_WIDTH-1:0] sp
);

    // ALU

    reg [2:0] alu_oc_next, alu_oc_reg;
    reg [DATA_WIDTH-1:0] alu_a_next, alu_a_reg,  alu_b_next, alu_b_reg;
    wire [DATA_WIDTH-1:0] alu_f;

    alu #(DATA_WIDTH) ALU (
        .oc(alu_oc_reg),
        .a (alu_a_reg),
        .b (alu_b_reg),
        .f (alu_f)
    );

    // Opcodes
    localparam [3:0] OP_MOV = 4'b0000;
    localparam [3:0] OP_ADD = 4'b0001;
    localparam [3:0] OP_SUB = 4'b0010;
    localparam [3:0] OP_MUL = 4'b0011;
    localparam [3:0] OP_DIV = 4'b0100;
    localparam [3:0] OP_IN = 4'b0111;
    localparam [3:0] OP_OUT = 4'b1000;
    localparam [3:0] OP_STOP = 4'b1111;
    localparam [3:0] OP_PUSH = 4'b1001;
    localparam [3:0] OP_POP = 4'b1010;
    localparam [3:0] OP_JSR = 4'b1011;
    localparam [3:0] OP_RST = 4'b1100;
    localparam [3:0] OP_BEQ = 4'b0101;
    // States
    localparam [7:0]
        RESET = 8'd0,
        FETCH_MAR = 8'd1,
        FETCH_MDR = 8'd2,
        FETCH_IR = 8'd3,
        DECODE = 8'd4,
        EAX_START = 8'd5,
        EAX_PTR_MDR = 8'd6,
        EAX_DONE = 8'd7,
        EAY_START = 8'd8,
        EAY_PTR_MDR = 8'd9,
        EAY_DONE = 8'd10,
        EAZ_START = 8'd11,
        EAZ_PTR_MDR = 8'd12,
        EAZ_DONE = 8'd13,
        RDY_MAR = 8'd14,
        RDY_MDR = 8'd15,
        RDZ_MAR = 8'd16,
        RDZ_MDR = 8'd17,
        MOV_WB = 8'd18,
        ALU_EXEC = 8'd19,
        ALU_WB = 8'd20,
        IN_WB = 8'd21,
        OUT_MAR = 8'd22,
        OUT_MDR = 8'd23,
        OUT_DONE = 8'd24,
        STOP_NEXT = 8'd25,
        STOP_MDR = 8'd26,
        STOP_OUT = 8'd27,
        NEXT_FETCH = 8'd28,
        HALT = 8'd29,
        FETCH_MDR_W = 8'd30,
        RDY_MDR_W = 8'd31,
        OUT_MDR_W = 8'd32,
        RDY_MAR_W = 8'd33,
        RDZ_MDR_W = 8'd34,
        RDZ_MAR_W = 8'd35,
        EAX_PTR_MDR_W = 8'd36,
        EAY_PTR_MDR_W = 8'd37,
        EAZ_PTR_MDR_W = 8'd38,
        STOP_MDR_W = 8'd39,
        FETCH_MAR_2 = 8'd40,
        FETCH_MDR_2 = 8'd41,
        FETCH_MDR_W_2 = 8'd42,
        FETCH_IR_2 = 8'd43,
        PUSH_RD_MAR = 8'd44,
        PUSH_RD_MDR = 8'd45,
        PUSH_RD_MDR_W = 8'd46,
        PUSH_MAR = 8'd50,
        PUSH_MDR = 8'd51,
        POP_WRITE = 8'd52,
        POP_RD_MAR = 8'd47,
        POP_RD_MDR = 8'd48,
        POP_WB = 8'd49,
        JSR_PUSH_MAR = 8'd53,
        JSR_PUSH_MDR = 8'd54,
        JSR_JUMP = 8'd55,
        RST_POP_MAR = 8'd56,
        RST_POP_MDR = 8'd57,
        RST_POP_WB = 8'd58,
        RST_JUMP = 8'd59,
        FETCH_IMM_MAR = 8'd60,
        FETCH_IMM_MDR = 8'd61,
        FETCH_IMM_DONE = 8'd62,
        BEQ_RDX_MAR = 8'd63,
        BEQ_RDX_MDR = 8'd64,
        BEQ_RDX_DONE = 8'd65,
        BEQ_RDY_MAR = 8'd66,
        BEQ_RDY_MDR = 8'd67,
        BEQ_RDY_DONE = 8'd68,
        BEQ_CMP = 8'd69,
        BEQ_CMP_DONE = 8'd70,
        MOV_IMM_WB = 8'd71
        ;

    reg [7:0] state_next, state_reg;

    // PC
    reg [ADDR_WIDTH-1:0] pc_in_next;  
    reg pc_cl_next, pc_ld_next, pc_inc_next, pc_dec_next;
    wire [ADDR_WIDTH-1:0] pc_out;
    register #(ADDR_WIDTH) PC_REG (
        .clk(clk), .rst_n(rst_n),
        .cl(pc_cl_next), .ld(pc_ld_next), .in(pc_in_next),
        .inc(pc_inc_next), .dec(pc_dec_next),
        .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
        .out(pc_out)
    );
    assign pc = pc_out;

    // SP
    reg [ADDR_WIDTH-1:0] sp_in_next;
    reg sp_cl_next, sp_ld_next, sp_inc_next, sp_dec_next;
    wire [ADDR_WIDTH-1:0] sp_out;
    register #(ADDR_WIDTH) SP_REG (
        .clk(clk), .rst_n(rst_n),
        .cl(sp_cl_next), .ld(sp_ld_next), .in(sp_in_next),
        .inc(sp_inc_next), .dec(sp_dec_next),
        .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
        .out(sp_out)
    );
    assign sp = sp_out;

    // IR
    reg [31:0] ir_in_next; 
    reg ir_cl_next, ir_ld_next;
    wire [31:0] ir_out;
    register #(32) IR_REG (
        .clk(clk), .rst_n(rst_n),
        .cl(ir_cl_next), .ld(ir_ld_next), .in(ir_in_next),
        .inc(1'b0), .dec(1'b0), .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
        .out(ir_out)
    );

    // MAR
    reg [ADDR_WIDTH-1:0] mar_in_next; 
    reg mar_cl_next, mar_ld_next;
    wire [ADDR_WIDTH-1:0] mar_out;
    register #(ADDR_WIDTH) MAR_REG (
        .clk(clk), .rst_n(rst_n),
        .cl(mar_cl_next), .ld(mar_ld_next), .in(mar_in_next),
        .inc(1'b0), .dec(1'b0), .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
        .out(mar_out)
    );
    assign addr = mar_out;

    // MDR
    reg [DATA_WIDTH-1:0] mdr_in_next; 
    reg mdr_cl_next, mdr_ld_next;
    wire [DATA_WIDTH-1:0] mdr_out;
    register #(DATA_WIDTH) MDR_REG (
        .clk(clk), .rst_n(rst_n),
        .cl(mdr_cl_next), .ld(mdr_ld_next), .in(mdr_in_next),
        .inc(1'b0), .dec(1'b0), .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
        .out(mdr_out)
    );


    reg we_next, we_reg;
    reg [DATA_WIDTH-1:0] data_next, data_reg;
    reg [DATA_WIDTH-1:0] out_next, out_reg;
    reg status_next, status_reg;

    assign we = we_reg;
    assign data = data_reg;
    assign out = out_reg;
    assign status = status_next;

    // IR
    wire [15:0] ir16 = ir_out[15:0];
    wire [3:0] opcode = ir16[15:12];
    wire [3:0] Xo = ir16[11:8];
    wire [3:0] Yo = ir16[7:4];
    wire [3:0] Zo = ir16[3:0];

    wire X_ind = Xo[3];
    wire Y_ind = Yo[3];
    wire Z_ind = Zo[3];
    wire [2:0] X_reg = Xo[2:0];
    wire [2:0] Y_reg = Yo[2:0];
    wire [2:0] Z_reg = Zo[2:0];

    wire [ADDR_WIDTH-1:0] X_dir_addr = {{(ADDR_WIDTH-3){1'b0}}, X_reg};
    wire [ADDR_WIDTH-1:0] Y_dir_addr = {{(ADDR_WIDTH-3){1'b0}}, Y_reg};
    wire [ADDR_WIDTH-1:0] Z_dir_addr = {{(ADDR_WIDTH-3){1'b0}}, Z_reg};

    // Jump address from second word of IR (for BEQ)
    wire [ADDR_WIDTH-1:0] beq_addr = ir_out[16+ADDR_WIDTH-1:16];

    // EA
    reg [ADDR_WIDTH-1:0] EA_x_next, EA_x_reg;
    reg [ADDR_WIDTH-1:0] EA_y_next, EA_y_reg;
    reg [ADDR_WIDTH-1:0] EA_z_next, EA_z_reg;

    reg [DATA_WIDTH-1:0] Y_val_next, Y_val_reg;
    reg [DATA_WIDTH-1:0] Z_val_next, Z_val_reg;
    reg [DATA_WIDTH-1:0] X_val_next, X_val_reg;
    reg [1:0] stop_phase_next, stop_phase_reg;

    reg x_ptr_next, x_ptr_reg, y_ptr_next, y_ptr_reg, z_ptr_next, z_ptr_reg;

    task set_defaults;
    begin
        we_next = 1'b0;
        data_next = data_reg;
        out_next = out_reg;
        status_next = 1'b0;

        alu_oc_next = alu_oc_reg;
        alu_a_next = alu_a_reg;
        alu_b_next = alu_b_reg;
        EA_x_next = EA_x_reg; EA_y_next = EA_y_reg; EA_z_next = EA_z_reg;
        Y_val_next = Y_val_reg; Z_val_next = Z_val_reg;
        X_val_next = X_val_reg;
        stop_phase_next = stop_phase_reg;
        x_ptr_next = x_ptr_reg; y_ptr_next = y_ptr_reg; z_ptr_next = z_ptr_reg;
        state_next = state_reg;
        
        pc_cl_next=1'b0; pc_ld_next=1'b0; pc_inc_next=1'b0; pc_dec_next=1'b0; pc_in_next = {ADDR_WIDTH{1'b0}};
        sp_cl_next=1'b0; sp_ld_next=1'b0; sp_inc_next=1'b0; sp_dec_next=1'b0; sp_in_next = {ADDR_WIDTH{1'b0}};
        mar_cl_next=1'b0; mar_ld_next=1'b0; mar_in_next = {ADDR_WIDTH{1'b0}};
        mdr_cl_next=1'b0; mdr_ld_next=1'b0; mdr_in_next = {DATA_WIDTH{1'b0}};
        ir_cl_next =1'b0; ir_ld_next =1'b0; ir_in_next = 32'd0;
    end
    endtask

    always @(*) begin
        set_defaults();

        case (state_reg)
            // 0
            RESET: begin
                pc_ld_next = 1'b1;
                pc_in_next = {{(ADDR_WIDTH-3){1'b0}}, 3'd1} << 3;
                sp_ld_next = 1'b1;
                sp_in_next = {ADDR_WIDTH{1'b1}};
                ir_cl_next = 1'b1;
                mdr_cl_next = 1'b1;
                mar_cl_next = 1'b1;
                status_next = 1'b0;

                state_next = FETCH_MAR;
            end

            FETCH_MAR: begin
                mar_ld_next = 1'b1;
                mar_in_next = pc_out;
                state_next = FETCH_MDR;
            end

            FETCH_MDR: begin
                state_next = FETCH_MDR_W;
            end

            FETCH_MDR_W: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                state_next = FETCH_IR;
            end

            FETCH_IR: begin
                ir_in_next = {16'b0, mdr_out};
                ir_ld_next = 1'b1;
                pc_inc_next = 1'b1;

                x_ptr_next = 1'b0;
                y_ptr_next = 1'b0;
                z_ptr_next = 1'b0;
                state_next = DECODE;
            end

            DECODE: begin
                if (
                opcode != OP_IN &&
                opcode != OP_ADD &&
                opcode != OP_DIV &&
                (opcode != OP_MOV || Zo == 4'b1000) &&
                opcode != OP_MUL &&
                opcode != OP_OUT &&
                opcode != OP_STOP &&
                opcode != OP_SUB &&
                opcode != OP_PUSH &&
                opcode != OP_POP &&
                opcode != OP_JSR &&
                opcode != OP_RST) state_next = FETCH_MAR_2;
                else state_next = EAX_START;
            end

            FETCH_MAR_2: begin
                mar_ld_next = 1'b1;
                mar_in_next = pc_out;
                state_next = FETCH_MDR_2;
            end

            FETCH_MDR_2: begin
                state_next = FETCH_MDR_W_2;
            end

            FETCH_MDR_W_2: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                state_next = FETCH_IR_2;
            end

            FETCH_IR_2: begin
                ir_in_next = {mdr_out, ir16};
                ir_ld_next = 1'b1;
                pc_inc_next = 1'b1;

                x_ptr_next = 1'b0;
                y_ptr_next = 1'b0;
                z_ptr_next = 1'b0;
                state_next = EAX_START;
            end

            EAX_START: begin
                if (Xo == 4'b0000) begin
                    EA_x_next = {ADDR_WIDTH{1'b0}};
                    x_ptr_next = 1'b0;
                    state_next = EAX_DONE;
                end else if (X_ind) begin
                    mar_ld_next = 1'b1;
                    mar_in_next = X_dir_addr;
                    x_ptr_next = 1'b1;
                    state_next = EAX_PTR_MDR;
                end else begin
                    EA_x_next = X_dir_addr;
                    x_ptr_next = 1'b0;
                    state_next = EAX_DONE;
                end
            end

            EAX_PTR_MDR: begin
                state_next = EAX_PTR_MDR_W;
            end

            EAX_PTR_MDR_W: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                state_next = EAX_DONE;
            end

            EAX_DONE: begin
                if (x_ptr_reg) EA_x_next = mdr_out[ADDR_WIDTH-1:0];
                state_next = EAY_START;
            end

            EAY_START: begin
                if (Yo == 4'b0000) begin
                    EA_y_next = {ADDR_WIDTH{1'b0}};
                    y_ptr_next = 1'b0;
                    state_next = EAY_DONE;
                end else if (Y_ind) begin
                    mar_ld_next = 1'b1;
                    mar_in_next = Y_dir_addr;
                    y_ptr_next = 1'b1;
                    state_next = EAY_PTR_MDR;
                end else begin
                    EA_y_next  = Y_dir_addr;
                    y_ptr_next = 1'b0;
                    state_next = EAY_DONE;
                end
            end

            EAY_PTR_MDR: begin
                state_next = EAY_PTR_MDR_W;
            end

            EAY_PTR_MDR_W: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                state_next = EAY_DONE;
            end

            EAY_DONE: begin
                if (y_ptr_reg) EA_y_next = mdr_out[ADDR_WIDTH-1:0];


                if (opcode == OP_MOV && Zo == 4'b1000) begin
                    state_next = MOV_IMM_WB;
                end else if (opcode == OP_BEQ) begin
                    state_next = BEQ_RDX_MAR;
                end else if (opcode == OP_JSR) begin
                    state_next = JSR_PUSH_MAR;
                end else if (opcode == OP_RST) begin
                    state_next = RST_POP_MAR;
                end else if (opcode==OP_MOV && Zo==4'b0000) begin
                    state_next = RDY_MAR;
                end else if (opcode==OP_OUT) begin
                    state_next = OUT_MAR;
                end else if (opcode==OP_IN) begin
                    status_next = 1'b1;
                    state_next = IN_WB;
                end else if (opcode==OP_PUSH) begin
                    state_next = PUSH_RD_MAR; 
                end else if (opcode==OP_POP) begin
                    state_next = POP_RD_MAR; 
                end else if (opcode==OP_STOP) begin
                    stop_phase_next = 2'd0;
                    state_next = STOP_NEXT;
                end else if (opcode==OP_ADD && Yo==4'b0000) begin
                    state_next = FETCH_IMM_MAR;
                end else begin
                    state_next = EAZ_START;
                end
            end

            EAZ_START: begin
                if (Zo == 4'b0000) begin
                    EA_z_next = {ADDR_WIDTH{1'b0}};
                    z_ptr_next = 1'b0;
                    state_next = RDY_MAR;
                end else if (Z_ind) begin
                    mar_ld_next = 1'b1;
                    mar_in_next = Z_dir_addr;
                    z_ptr_next = 1'b1;
                    state_next = EAZ_PTR_MDR;
                end else begin
                    EA_z_next = Z_dir_addr;
                    z_ptr_next = 1'b0;
                    state_next = RDY_MAR;
                end
            end
            EAZ_PTR_MDR: begin
                state_next = EAZ_PTR_MDR_W;
            end
            EAZ_PTR_MDR_W: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                state_next = EAZ_DONE;
            end
            EAZ_DONE: begin
                if (z_ptr_reg) EA_z_next = mdr_out[ADDR_WIDTH-1:0];
                state_next = RDY_MAR;
            end

            RDY_MAR: begin
                mar_ld_next = 1'b1; mar_in_next = EA_y_reg;
                state_next = RDY_MAR_W;
            end
            RDY_MAR_W: begin
                state_next = RDY_MDR;
            end
            RDY_MDR: begin
                mdr_in_next = mem; mdr_ld_next = 1'b1;
                state_next = RDY_MDR_W;
            end
            RDY_MDR_W: begin
                state_next = (opcode==OP_MOV && Zo==4'b0000) ? MOV_WB : RDZ_MAR;
                Y_val_next = (opcode==OP_ADD && Yo==4'b0000) ? Y_val_reg : mdr_out;
            end
            RDZ_MAR: begin
                mar_ld_next = 1'b1;
                mar_in_next = EA_z_reg;
                state_next = RDZ_MAR_W;
            end
            RDZ_MAR_W: begin
                state_next = RDZ_MDR;
            end
            RDZ_MDR: begin
                mdr_in_next = mem; mdr_ld_next = 1'b1;
                state_next = RDZ_MDR_W;
            end
            RDZ_MDR_W: begin
                state_next = ALU_EXEC;
                Z_val_next = mdr_out;
            end
            MOV_WB: begin
                we_next = 1'b1;
                data_next = Y_val_reg;
                mar_ld_next = 1'b1; 
                mar_in_next = EA_x_reg;
                state_next = NEXT_FETCH;
            end
            
            ALU_EXEC: begin
                case (opcode)
                    OP_ADD: alu_oc_next = 3'b000;
                    OP_SUB: alu_oc_next = 3'b001;
                    OP_MUL: alu_oc_next = 3'b010;
                    default: alu_oc_next = 3'b000;
                endcase
                alu_a_next = Y_val_reg;
                alu_b_next = Z_val_reg;
                state_next = ALU_WB;
            end

            ALU_WB: begin
                we_next = 1'b1;
                data_next = alu_f;
                mar_ld_next = 1'b1;
                mar_in_next = EA_x_reg;
                state_next = NEXT_FETCH;
            end

            IN_WB: begin
                if (control == 1'b1) begin 
                    we_next = 1'b1;
                    data_next = in;
                    mar_ld_next = 1'b1;
                    mar_in_next = EA_x_reg;
                    state_next = NEXT_FETCH;
                end else begin
                    status_next = 1'b1;
                    state_next = IN_WB;
                end
            end

            OUT_MAR: begin
                mar_ld_next = 1'b1;
                mar_in_next = EA_x_reg;
                state_next = OUT_MDR;
            end
            OUT_MDR: begin
                state_next = OUT_MDR_W;
            end
            OUT_MDR_W: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                state_next = OUT_DONE;
            end
            OUT_DONE: begin
                out_next = mdr_out;
                state_next = NEXT_FETCH;
            end

            STOP_NEXT: begin
                if (stop_phase_reg == 2'd0) begin
                    if (Xo == 4'b0000) begin
                        stop_phase_next = 2'd1;
                        state_next = STOP_NEXT;
                    end else begin
                        mar_ld_next = 1'b1; 
                        mar_in_next = EA_x_reg;
                        state_next = STOP_MDR;
                    end
                end else if (stop_phase_reg == 2'd1) begin
                    if (Yo == 4'b0000) begin
                        stop_phase_next = 2'd2;
                        state_next = STOP_NEXT;
                    end else begin
                        mar_ld_next = 1'b1;
                        mar_in_next = EA_y_reg;
                        state_next = STOP_MDR;
                    end
                end else begin
                    if (Zo == 4'b0000) begin
                        state_next = HALT;
                    end else begin
                        mar_ld_next = 1'b1;
                        mar_in_next = EA_z_reg;
                        state_next = STOP_MDR;
                    end
                end
            end
            STOP_MDR: begin
                state_next = STOP_MDR_W;
            end
            STOP_MDR_W: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                state_next = STOP_OUT;
            end
            STOP_OUT: begin
                out_next = mdr_out;
                if (stop_phase_reg < 2'd2) begin
                    stop_phase_next = stop_phase_reg + 1'b1;
                    state_next = STOP_NEXT;
                end else begin
                    state_next = HALT;
                end
            end

            NEXT_FETCH: begin
                state_next = FETCH_MAR;
            end

            HALT: begin
                state_next = HALT;
            end

            PUSH_RD_MAR: begin
                mar_ld_next = 1'b1;
                mar_in_next = EA_x_reg;
                state_next = PUSH_RD_MDR;
            end

            PUSH_RD_MDR: begin
                state_next = PUSH_RD_MDR_W;
            end

            PUSH_RD_MDR_W: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                sp_dec_next = 1'b1;
                state_next = PUSH_MAR;
            end
            PUSH_MAR: begin
                mar_ld_next = 1'b1;
                mar_in_next = sp_out;
                state_next = PUSH_MDR;
            end
            PUSH_MDR: begin
                we_next = 1'b1;
                data_next = mdr_out;
                state_next = NEXT_FETCH;
            end

              POP_RD_MAR: begin
                mar_ld_next = 1'b1;
                mar_in_next = sp_out;
                state_next = POP_RD_MDR;
            end

            POP_RD_MDR: begin
                state_next = POP_WB;
            end

            POP_WB: begin
                mdr_in_next = mem;    
                mdr_ld_next = 1'b1;
                sp_inc_next = 1'b1;
                state_next = POP_WRITE; 
            end

            POP_WRITE: begin   
                we_next = 1'b1;
                data_next = mdr_out;   
                mar_ld_next = 1'b1;
                mar_in_next = EA_x_reg;
                state_next = NEXT_FETCH;
            end


            JSR_PUSH_MAR: begin
                sp_dec_next = 1'b1;
                mar_ld_next = 1'b1;
                mar_in_next = sp_out - 1'b1;
                state_next = JSR_PUSH_MDR;
            end

            JSR_PUSH_MDR: begin
                we_next = 1'b1;
                data_next = {{(DATA_WIDTH-ADDR_WIDTH){1'b0}}, pc_out}; 
                state_next = JSR_JUMP;
            end

              JSR_JUMP: begin
                pc_ld_next = 1'b1;
                pc_in_next = ir16[5:0];  
                state_next = NEXT_FETCH;
            end


            RST_POP_MAR: begin
                mar_ld_next = 1'b1;
                mar_in_next = sp_out;
                state_next = RST_POP_MDR;
            end

            RST_POP_MDR: begin
                state_next = RST_POP_WB;
            end

             RST_POP_WB: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                sp_inc_next = 1'b1;
                state_next = RST_JUMP; 
            end

            RST_JUMP: begin  
                pc_ld_next = 1'b1;
                pc_in_next = mdr_out[ADDR_WIDTH-1:0];  
                state_next = NEXT_FETCH;
            end

            FETCH_IMM_MAR: begin
                mar_ld_next = 1'b1;
                mar_in_next = pc_out;
                pc_inc_next = 1'b1;
                state_next = FETCH_IMM_MDR;
            end

            FETCH_IMM_MDR: begin
                state_next = FETCH_IMM_DONE;
            end

            FETCH_IMM_DONE: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                Y_val_next = mem;
                state_next = EAZ_START;
            end

            // MOV X, C — write constant from second word to address X
            MOV_IMM_WB: begin
                we_next = 1'b1;
                data_next = ir_out[31:16];
                mar_ld_next = 1'b1;
                mar_in_next = EA_x_reg;
                state_next = NEXT_FETCH;
            end

            // BEQ x, y, z — read x value
            BEQ_RDX_MAR: begin
                mar_ld_next = 1'b1;
                mar_in_next = EA_x_reg;
                state_next = BEQ_RDX_MDR;
            end

            BEQ_RDX_MDR: begin
                state_next = BEQ_RDX_DONE;
            end

            BEQ_RDX_DONE: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                X_val_next = mem;
                state_next = BEQ_RDY_MAR;
            end

            // BEQ x, y, z — read y value
            BEQ_RDY_MAR: begin
                mar_ld_next = 1'b1;
                mar_in_next = EA_y_reg;
                state_next = BEQ_RDY_MDR;
            end

            BEQ_RDY_MDR: begin
                state_next = BEQ_RDY_DONE;
            end

            BEQ_RDY_DONE: begin
                mdr_in_next = mem;
                mdr_ld_next = 1'b1;
                Y_val_next = mem;
                state_next = BEQ_CMP;
            end

            BEQ_CMP: begin
                state_next = BEQ_CMP_DONE;
            end

            // BEQ x, y, z — compare and conditionally jump
            BEQ_CMP_DONE: begin
                if (X_val_reg == Y_val_reg) begin
                    pc_ld_next = 1'b1;
                    pc_in_next = beq_addr;
                end
                state_next = NEXT_FETCH;
            end


            default: begin
                state_next = RESET;
            end
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_reg <= RESET;

            we_reg <= 1'b0;
            data_reg <= {DATA_WIDTH{1'b0}};
            out_reg <= {DATA_WIDTH{1'b0}};

            EA_x_reg <= {ADDR_WIDTH{1'b0}}; 
            EA_y_reg <= {ADDR_WIDTH{1'b0}}; 
            EA_z_reg <= {ADDR_WIDTH{1'b0}};
            Y_val_reg <= {DATA_WIDTH{1'b0}}; 
            Z_val_reg <= {DATA_WIDTH{1'b0}};
            X_val_reg <= {DATA_WIDTH{1'b0}};
            stop_phase_reg <= 2'd0;

            x_ptr_reg <= 1'b0;
            y_ptr_reg <= 1'b0;
            z_ptr_reg <= 1'b0;

            alu_oc_reg <= 3'b000; 
            alu_a_reg <= 8'd0; 
            alu_b_reg <= 8'd0;
        end else begin
            state_reg <= state_next;
            we_reg <= we_next;
            data_reg <= data_next;
            out_reg <= out_next;
            EA_x_reg <= EA_x_next; EA_y_reg <= EA_y_next; EA_z_reg <= EA_z_next;
            Y_val_reg <= Y_val_next; Z_val_reg <= Z_val_next;
            X_val_reg <= X_val_next;
            stop_phase_reg <= stop_phase_next;
            x_ptr_reg <= x_ptr_next; y_ptr_reg <= y_ptr_next; z_ptr_reg <= z_ptr_next;
            alu_oc_reg <= alu_oc_next; alu_a_reg <= alu_a_next; alu_b_reg <= alu_b_next;
        end
    end

endmodule

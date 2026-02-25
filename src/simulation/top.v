module top;

	// ALU
	reg [3:0] a, b;
	reg [2:0] oc;
	wire [3:0] f;

	// REGISTER
	reg clk;
	reg rst_n;
	reg cl, ld, inc, dec, sr, sl;
	reg [3:0] in;
	reg ir, il;
	wire [3:0] out;

	alu alu_inst(
		.a(a),
		.b(b),
		.oc(oc),
		.f(f)
	);
	register reg_inst(
		.clk(clk),
		.rst_n(rst_n),
		.cl(cl),
		.ld(ld),
		.in(in),
		.inc(inc),
		.dec(dec),
		.sr(sr),
		.ir(ir),
		.sl(sl),
		.il(il),
		.out(out)
	);

	initial begin
		clk = 0;
		forever #1 clk = ~clk;
	end

	initial begin
		// init
		rst_n = 0;
		a = 4'b0000; 
		b = 4'b0000; 
		oc = 3'b000;
		cl = 0; ld = 0; inc = 0; dec = 0;
		sr = 0; sl = 0; ir = 0; il = 0;
		in = 4'b0000;

		#10 rst_n = 1;

		$display("========================================\n");

		#10 a = 4'b0011; b = 4'b0101; oc = 3'b000;
		#1 $display("a=%b + b=%b = f=%b", a, b, f);
		#10 a = 4'b1000; b = 4'b0011; oc = 3'b001;
		#1 $display("a=%b - b=%b = f=%b", a, b, f);	
		#10 a = 4'b0011; b = 4'b0010; oc = 3'b010;
		#1 $display("a=%b * b=%b = f=%b", a, b, f);
		#10 a = 4'b1000; b = 4'b0010; oc = 3'b011;
		#1 $display("a=%b / b=%b = f=%b", a, b, f);	

		$display("\n========================================");
		#10 a = 4'b1100; b = 4'b1010;
		$display("\n a=%b, b=%b", a, b);
		#10 oc = 3'b100;
		#1 $display(" ~a = f=%b", f);
		#10 oc = 3'b101;
		#1 $display(" a ^ b = f=%b", f);	
		#10 oc = 3'b110;
		#1 $display(" a | b = f=%b", f);
		#10 oc = 3'b111;
		#1 $display(" a & b = f=%b", f);

		$display("\n========================================");

		repeat(1000) begin
			#10;
			in = $random;
			cl = $random % 2;
			ld = $random % 2;
			inc = $random % 2;
			dec = $random % 2;
			sr = $random % 2;
			sl = $random % 2;
			ir = $random % 2;
			il = $random % 2;
		end

		$display("\n========================================");

		#20 $stop;
		#10 $finish;
	end

	// registr
	always @(out) begin
		if (rst_n) begin
			$strobe("Vreme=%0t | in=%b cl=%b ld=%b inc=%b dec=%b sr=%b ir=%b sl=%b il=%b | out=%b(%0d)", 
			         $time, in, cl, ld, inc, dec, sr, ir, sl, il, out, out);
		end
	end


endmodule
// =============================================================================
// etri050_stdcells_sim.v
// Simulation Model for ETRI 0.5um Standard Cell Library
// Enhanced with standard Verilog `specify` blocks for complete SDF back-annotation
// ($sdf_annotate / vsim -sdfmax)
// =============================================================================

`timescale 1ns / 1ps

// =============================================================================
// Inverters
// =============================================================================
`celldefine
module INVX1 (
	input A, 
	output Y 
); 
	assign Y = ~A; 
	specify
		(A => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module INVX2 ( 
	input A, 
	output Y 
); 
	assign Y = ~A; 
	specify
		(A => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module INVX4 ( 
	input A, 
	output Y 
); 
	assign Y = ~A; 
	specify
		(A => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module INVX8 ( 
	input A, 
	output Y 
); 
	assign Y = ~A; 
	specify
		(A => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// Buffers & Clock Buffers
// =============================================================================
`celldefine
module BUFX2 ( 
	input A, 
	output Y 
); 
	assign Y = A; 
	specify
		(A => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module BUFX4 ( 
	input A, 
	output Y 
); 
	assign Y = A; 
	specify
		(A => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module CLKBUFX1 ( 
	input A, 
	output Y 
); 
	assign Y = A; 
	specify
		(A => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module CLKBUFX2 ( 
	input A, 
	output Y 
); 
	assign Y = A; 
	specify
		(A => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module CLKBUFX4 ( 
	input A, 
	output Y 
); 
	assign Y = A; 
	specify
		(A => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// AND Gates
// =============================================================================
`celldefine
module AND2X1 ( 
	input A, B, 
	output Y 
); 
	assign Y = A & B;
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module AND2X2 ( 
	input A, B,
	output Y 
); 
	assign Y = A & B; 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// NAND Gates
// =============================================================================
`celldefine
module NAND2X1 ( 
	input A, B, 
	output Y 
); 
	assign Y = ~(A & B); 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module NAND3X1 ( 
	input A, B, C, 
	output Y 
); 
	assign Y = ~(A & B & C); 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
		(C => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// OR Gates
// =============================================================================
`celldefine
module OR2X1 ( 
	input A, B, 
	output Y 
); 
	assign Y = A | B; 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module OR2X2 ( 
	input A, B, 
	output Y 
); 
	assign Y = A | B; 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// NOR Gates
// =============================================================================
`celldefine
module NOR2X1 ( 
	input A, B, 
	output Y 
); 
	assign Y = ~(A | B); 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module NOR3X1 ( 
	input A, B, C, 
	output Y 
); 
	assign Y = ~(A | B | C); 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
		(C => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// XOR / XNOR Gates
// =============================================================================
`celldefine
module XOR2X1 ( 
	input A, B, 
	output Y 
); 
	assign Y = A ^ B; 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module XNOR2X1 ( 
	input A, B, 
	output Y 
); 
	assign Y = ~(A ^ B); 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// AOI / OAI Complex Gates
// =============================================================================
`celldefine
module AOI21X1 ( 
	input A, B, C, 
	output Y 
); 
	assign Y = ~((A & B) | C); 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
		(C => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module AOI22X1 ( 
	input A, B, C, D, 
	output Y 
); 
	assign Y = ~((A & B) | (C & D)); 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
		(C => Y) = (0, 0);
		(D => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module OAI21X1 ( 
	input A, B, C, 
	output Y 
); 
	assign Y = ~((A | B) & C); 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
		(C => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module OAI22X1 ( 
	input A, B, C, D, 
	output Y 
); 
	assign Y = ~((A | B) & (C | D)); 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
		(C => Y) = (0, 0);
		(D => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// Multiplexers
// =============================================================================
`celldefine
module MUX2X1 ( 
	input A, B, S, 
	output Y 
); 
	assign Y = S ? ~A : ~B; 
	specify
		(A => Y) = (0, 0);
		(B => Y) = (0, 0);
		(S => Y) = (0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// Arithmetic (Half Adder & Full Adder)
// =============================================================================
`celldefine
module HAX1 ( 
	input A, B, 
	output S, CO 
); 
	assign S  = A ^ B;
	assign CO = A & B; 
	specify
		(A => S)  = (0, 0);
		(B => S)  = (0, 0);
		(A => CO) = (0, 0);
		(B => CO) = (0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module FAX1 ( 
	input A, B, CI, 
	output S, CO
);
	assign S  = A ^ B ^ CI;
	assign CO = (A & B) | (B & CI) | (CI & A);
	specify
		(A => S)   = (0, 0);
		(B => S)   = (0, 0);
		(CI => S)  = (0, 0);
		(A => CO)  = (0, 0);
		(B => CO)  = (0, 0);
		(CI => CO) = (0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// Tri-State Buffers
// =============================================================================
`celldefine
module TBUFX1 ( 
	input A, EN, 
	output Y 
); 
	assign Y = EN ? ~A : 1'bz; 
	specify
		(A => Y) = (0, 0);
		(EN => Y) = (0, 0, 0, 0, 0, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module TBUFX2 ( 
	input A, E, 
	output Y
); 
	assign Y = E ? ~A : 1'bz;
	specify
		(A => Y) = (0, 0);
		(E => Y) = (0, 0, 0, 0, 0, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// Latches
// =============================================================================
`celldefine
module LATCHX1 ( 
	input D, G, 
	output reg Q 
); 
	always @(*) if (G) Q <= D; 
	specify
		(D => Q) = (0, 0);
		(G => Q) = (0, 0);
		$setup(D, posedge G, 0);
		$hold(posedge G, D, 0);
		$width(posedge G, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// Flip-Flops
// =============================================================================
`celldefine
module DFFPOSX1 ( 
	input D, CLK, 
	output reg Q 
);
	always @(posedge CLK) Q <= D;

	specify
		// Clock to Q path delay (covers both posedge CLK and plain CLK SDF entries)
		(posedge CLK => (Q : D)) = (0, 0);
		(CLK => Q) = (0, 0);

		// Setup and Hold timing checks matching SDF
		$setup(posedge D, posedge CLK, 0);
		$setup(negedge D, posedge CLK, 0);
		$setup(D, posedge CLK, 0);
		$hold(posedge CLK, posedge D, 0);
		$hold(posedge CLK, negedge D, 0);
		$hold(posedge CLK, D, 0);

		// Combined setuphold check
		$setuphold(posedge CLK, posedge D, 0.1, 0);
		$setuphold(posedge CLK, negedge D, 0.1, 0);

		// Pulse width checks on clock
		$width(posedge CLK, 0);
		$width(negedge CLK, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module DFFNEGX1 ( 
	input D, CLK, 
	output reg Q
);
	always @(negedge CLK) Q <= D;

	specify
		(negedge CLK => (Q : D)) = (0, 0);
		(CLK => Q) = (0, 0);

		$setup(posedge D, negedge CLK, 0);
		$setup(negedge D, negedge CLK, 0);
		$setup(D, negedge CLK, 0);
		$hold(negedge CLK, posedge D, 0);
		$hold(negedge CLK, negedge D, 0);
		$hold(negedge CLK, D, 0);

		$setuphold(negedge CLK, posedge D, 0.1, 0);
		$setuphold(negedge CLK, negedge D, 0.1, 0);

		$width(posedge CLK, 0);
		$width(negedge CLK, 0);
	endspecify
endmodule
`endcelldefine

`celldefine
module DFFSRX1 ( 
	input D, CLK, R, S, 
	output reg Q
); 
	reg IQ;
	always @(negedge CLK or negedge R or negedge S) begin 
		if (!R) IQ = 1'b0; 
		else if (!S && R) IQ = 1'b1; 
		else if (!S && !R) IQ = 1'b0;
		else IQ <= D;
	end
	always @(posedge CLK or negedge R or negedge S) begin 
		Q <= IQ;
	end 

	specify
		// Clock to Q path
		(posedge CLK => (Q : D)) = (0, 0);
		(CLK => Q) = (0, 0);

		// Asynchronous Reset/Set to Q paths
		(negedge R => (Q +: 1'b0)) = (0, 0);
		(negedge S => (Q +: 1'b1)) = (0, 0);
		(R => Q) = (0, 0);
		(S => Q) = (0, 0);

		// Data setup/hold against Clock
		$setup(posedge D, posedge CLK, 0);
		$setup(negedge D, posedge CLK, 0);
		$setup(D, posedge CLK, 0);
		$hold(posedge CLK, posedge D, 0);
		$hold(posedge CLK, negedge D, 0);
		$hold(posedge CLK, D, 0);

		$setuphold(posedge CLK, posedge D, 0.1, 0);
		$setuphold(posedge CLK, negedge D, 0.1, 0);

		// Recovery and removal checks for asynchronous Reset and Set
		$recovery(posedge R, posedge CLK, 0);
		$recovery(posedge S, posedge CLK, 0);
		$removal(posedge CLK, posedge R, 0);
		$removal(posedge CLK, posedge S, 0);

		// Pulse width checks
		$width(posedge CLK, 0);
		$width(negedge CLK, 0);
		$width(negedge R, 0);
		$width(negedge S, 0);
	endspecify
endmodule
`endcelldefine

// =============================================================================
// Tie Cells
// =============================================================================
`celldefine
module TIEHIX1 ( 
	output Y 
); 
	assign Y = 1'b1;
endmodule
`endcelldefine

`celldefine
module TIELOX1 (
    output Y
);
    assign Y = 1'b0;
endmodule
`endcelldefine

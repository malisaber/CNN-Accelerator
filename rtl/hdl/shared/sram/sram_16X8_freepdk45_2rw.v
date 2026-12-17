// OpenRAM SRAM model
// Words: 16
// Word size: 8
`timescale 1ns / 1ns

module sram_16X8_freepdk45_2rw
	(
	// Port 0: RW
	input			clk0,
	input			csb0,
	input			web0,
	input	[3:0]	addr0,
	input	[7:0]	din0,
	output	[7:0]	dout0,
	// Port 1: RW
	input			clk1,
	input			csb1,
	input			web1,
	input	[3:0]	addr1,
	input	[7:0]	din1,
	output	[7:0]	dout1
	);

	wire [15:0] mem_dout0;
	wire [15:0] mem_dout1;

	assign dout0 = mem_dout0[7:0];
	assign dout1 = mem_dout1[7:0];

	sram_16_16_freepdk45 Mem_Block (
		.clk0(clk0),
		.csb0(csb0),
		.web0(web0),
		.addr0(addr0),
		.din0({8'b0, din0}),
		.dout0(mem_dout0),
		.clk1(clk1),
		.csb1(csb1),
		.web1(web1),
		.addr1(addr1),
		.din1({8'b0, din1}),
		.dout1(mem_dout1)
	);

endmodule

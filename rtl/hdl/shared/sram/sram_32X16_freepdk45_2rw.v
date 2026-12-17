// OpenRAM SRAM model
// Words: 32
// Word size: 16
`timescale 1ns / 1ns

module sram_32X16_freepdk45_2rw
	(
	// Port 0: RW
	input			clk0,
	input			csb0,
	input			web0,
	input	[4:0]	addr0,
	input	[15:0]	din0,
	output	[15:0]	dout0,
	// Port 1: RW
	input			clk1,
	input			csb1,
	input			web1,
	input	[4:0]	addr1,
	input	[15:0]	din1,
	output	[15:0]	dout1
	);

	wire [15:0] bank0_dout0;
	wire [15:0] bank0_dout1;
	wire [15:0] bank1_dout0;
	wire [15:0] bank1_dout1;

	assign dout0 = addr0[4] ? bank1_dout0 : bank0_dout0;
	assign dout1 = addr1[4] ? bank1_dout1 : bank0_dout1;

	// Each 16-word macro implements one half of the 32-word address space.
	sram_16_16_freepdk45 Mem_Block0 (
		.clk0(clk0),
		.csb0(csb0 | addr0[4]),
		.web0(web0),
		.addr0(addr0[3:0]),
		.din0(din0),
		.dout0(bank0_dout0),
		.clk1(clk1),
		.csb1(csb1 | addr1[4]),
		.web1(web1),
		.addr1(addr1[3:0]),
		.din1(din1),
		.dout1(bank0_dout1)
	);

	sram_16_16_freepdk45 Mem_Block1 (
		.clk0(clk0),
		.csb0(csb0 | ~addr0[4]),
		.web0(web0),
		.addr0(addr0[3:0]),
		.din0(din0),
		.dout0(bank1_dout0),
		.clk1(clk1),
		.csb1(csb1 | ~addr1[4]),
		.web1(web1),
		.addr1(addr1[3:0]),
		.din1(din1),
		.dout1(bank1_dout1)
	);

endmodule

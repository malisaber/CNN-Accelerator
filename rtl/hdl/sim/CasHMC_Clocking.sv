`timescale 1ns/1ns

module CasHMC_Clocking (input	logic clk);

	// ============================================================
	// CasHMC DPI interface
	// ============================================================
		
    import	"DPI-C"	function	void	HMC_Update();

	// ============================================================
	// HMC Clock
	// ============================================================
	always @(posedge clk)
	begin
		HMC_Update();
		HMC_Update();
		HMC_Update();
		HMC_Update(); 
		HMC_Update();
	end 


endmodule
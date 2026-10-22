`timescale 1ns/1ns

module semi_mem_if_cashmc #(
	parameter int handler_id		= 32,
	parameter int C_PHY_ADD_SIZE	= 32,
	parameter int C_PHY_CNT_SIZE	= 8,
	parameter int C_WORD_SIZE		= 32
)(
	input	logic clk,
	input	logic rst,

	// Bus-side interface
	input	logic							bus_cs,
	output logic							bus_done,
	output logic							bus_wait,
	input	logic							bus_read,
	input	logic							bus_write,
	input	logic	[C_PHY_ADD_SIZE-1:0]	bus_add,
	input	logic	[C_PHY_CNT_SIZE-1:0]	bus_cnt,
	output	logic	[C_WORD_SIZE-1:0]		bus_sd_out_0,
	output	logic	[C_WORD_SIZE-1:0]		bus_sd_out_1,
	output	logic	[C_WORD_SIZE-1:0]		bus_sd_out_2,
	output	logic	[C_WORD_SIZE-1:0]		bus_sd_out_3,
	output	logic	[C_WORD_SIZE-1:0]		bus_sd_out_4,
	output	logic	[C_WORD_SIZE-1:0]		bus_sd_out_5,
	output	logic	[C_WORD_SIZE-1:0]		bus_sd_out_6,
	output	logic	[C_WORD_SIZE-1:0]		bus_sd_out_7,
	output	logic							bus_sd_out_rdy,
	input	logic	[C_WORD_SIZE-1:0]		bus_sd_in_0,
	input	logic	[C_WORD_SIZE-1:0]		bus_sd_in_1,
	input	logic	[C_WORD_SIZE-1:0]		bus_sd_in_2,
	input	logic	[C_WORD_SIZE-1:0]		bus_sd_in_3,
	input	logic	[C_WORD_SIZE-1:0]		bus_sd_in_4,
	input	logic	[C_WORD_SIZE-1:0]		bus_sd_in_5,
	input	logic	[C_WORD_SIZE-1:0]		bus_sd_in_6,
	input	logic	[C_WORD_SIZE-1:0]		bus_sd_in_7,
	input	logic							bus_sd_in_rdy,

	// Memory-side interface
	output	logic							mem_read_op,
	output	logic							mem_write_op,
	output	logic	[C_PHY_ADD_SIZE-1:0]	mem_add,
	output	logic							mem_wen,
	input	logic	[C_WORD_SIZE-1:0]		mem_din_0,
	input	logic	[C_WORD_SIZE-1:0]		mem_din_1,
	input	logic	[C_WORD_SIZE-1:0]		mem_din_2,
	input	logic	[C_WORD_SIZE-1:0]		mem_din_3,
	input	logic	[C_WORD_SIZE-1:0]		mem_din_4,
	input	logic	[C_WORD_SIZE-1:0]		mem_din_5,
	input	logic	[C_WORD_SIZE-1:0]		mem_din_6,
	input	logic	[C_WORD_SIZE-1:0]		mem_din_7,
	output	logic	[C_WORD_SIZE-1:0]		mem_dout_0,
	output	logic	[C_WORD_SIZE-1:0]		mem_dout_1,
	output	logic	[C_WORD_SIZE-1:0]		mem_dout_2,
	output	logic	[C_WORD_SIZE-1:0]		mem_dout_3,
	output	logic	[C_WORD_SIZE-1:0]		mem_dout_4,
	output	logic	[C_WORD_SIZE-1:0]		mem_dout_5,
	output	logic	[C_WORD_SIZE-1:0]		mem_dout_6,
	output	logic	[C_WORD_SIZE-1:0]		mem_dout_7,
	output			[2:0]					dummy);
	// ============================================================
	// CasHMC DPI interface
	// ============================================================

	import	"DPI-C"	function	bit		HMC_Init();
		
    import	"DPI-C"	function	void	HMC_Shutdown();
		
    import	"DPI-C"	function	void	HMC_Update();


    import	"DPI-C"	function	bit		HMC_Read(
        int unsigned vaultID,
        longint unsigned address,
        int unsigned bytes
    );


    import	"DPI-C"	function	bit		HMC_Write(
        int unsigned vaultID,
        longint unsigned address,
        int unsigned bytes
    );


    // Check response availability for a specific vault.
    import	"DPI-C"	function	bit		HMC_HasResponse(
        int unsigned vaultID
    );


    // Get one response from a specific vault.
    import	"DPI-C"	function	bit		HMC_GetResponse(
        int unsigned vaultID,
        output bit writeAck,
        output int unsigned tag,
        output longint unsigned address,
        output int unsigned bytes,
        output int unsigned responseVaultID
    );
	

	//============================================================
    // Parameters
    //============================================================

    localparam int NUM_VAULTS = 16;

    localparam int MAX_CYCLES = 1000;


    //============================================================
    // Request information
    //============================================================

    longint unsigned req_address [NUM_VAULTS];

    int unsigned req_bytes [NUM_VAULTS];

    bit req_write [NUM_VAULTS];

    bit completed [NUM_VAULTS];
	
	
    bit has_response_previous [NUM_VAULTS];
	
	
	
    //============================================================
    // OTHER parameters
    //============================================================
	
	integer				log_fid;
	bit					writeAck;
	int unsigned	 	tag;
	int unsigned	 	byte_count;
	longint unsigned 	responseAddress;
	int unsigned	 	responseBytes;
	int unsigned	 	responseVaultID;
	bit init_ok;
	bit write_ok;
	bit read_ok;
	bit response_ok;
	int cycle;


	// ---------------------------------------------------------------------
	// FSM state type
	// ---------------------------------------------------------------------
	//typedef enum logic [2:0] {3'b000, 3'b001, 3'b010, 3'b011, 3'b100, 3'b101} fsm_t;
	//typedef enum logic [2:0] {IDLE, LD, PUT, RESP, MEM, COMP} fsm_t;
	//fsm_t p_s, n_s;
	logic [2:0] p_s;
	logic [2:0] n_s;


	logic [C_PHY_ADD_SIZE-1:0]	addr;
	logic [C_PHY_CNT_SIZE:0]	cntr;	// one bit wider than bus_cnt, as in original
	logic load, cnt, eq, eqRd128;
	logic sdout_rdy;
	(* keep = "true" *) logic [2:0]	fsm_ps;

	// ============================================================
	// HMC Clock
	// ============================================================
	always @(posedge clk)
	begin
		HMC_Update();
	end 


	// ---------------------------------------------------------------------
	// State register (async reset)
	// ---------------------------------------------------------------------
	always_ff @(posedge clk or posedge rst) begin
		if (rst)
			p_s <= 3'b000;
		else
			p_s <= n_s;
	end


	// ---------------------------------------------------------------------
	// Next-state logic + Moore/Mealy output logic
	// ---------------------------------------------------------------------
	always_comb begin
		bus_done	= 1'b0;
		load		= 1'b0;
		cnt			= 1'b0;
		sdout_rdy	= 1'b0;
		bus_wait	= 1'b1;
		mem_wen		= 1'b0;
		n_s			= p_s;
		byte_count	= 128;

		unique case (p_s)
			3'b000: begin
				fsm_ps	= 0;
				n_s		= bus_cs ? 3'b001 : 3'b000;
				bus_done = 1'b1;
			end

			3'b001: begin
				fsm_ps	= 1;
				n_s	= 3'b010;
				load = 1'b1;
			end

			3'b010: begin
				fsm_ps	= 2;
				n_s	= 3'b011;

				if (bus_read)
				begin
					read_ok = HMC_Read(handler_id, addr, byte_count);
					$fwrite		(log_fid, "FIOH %3d, @%12t: HMC Read	Command Issued.\n", handler_id, $time);
					if (!read_ok)
					begin
						////log_fid	=	$fopen("report/DLL_Log.txt", "a");
						$display("ERROR: HMC_Read() FAILED");
						HMC_Shutdown();
						$fwrite		(log_fid, "FIOH %3d, @%12t: HMC Read	Command Failed.\n", handler_id, $time);
						//$fclose	(log_fid);
						$fatal(1);
					end
				end

				if (bus_write)
				begin
					write_ok = HMC_Write(handler_id, addr, byte_count);
						$fwrite		(log_fid, "FIOH %3d, @%12t: HMC Write Command Issued.\n", handler_id, $time);
					if (!write_ok)
					begin
						////log_fid	=	$fopen("report/DLL_Log.txt", "a");
						$display("ERROR: HMC_Write() FAILED");
						HMC_Shutdown();
						$fwrite		(log_fid, "FIOH %3d, @%12t: HMC Write Command Failed.\n", handler_id, $time);
						//$fclose	(log_fid);
						$fatal(1);
					end
				end
			end

			3'b011: begin
				fsm_ps	= 3;
				n_s = 3'b011;
				if (HMC_HasResponse(handler_id))
				begin
					
					writeAck		= 0;
					tag				= 0;
					responseAddress	= 0;
					responseBytes	= 0;

					if (HMC_GetResponse(handler_id, writeAck, tag, responseAddress, responseBytes, responseVaultID)) begin
						// ------------------------------------------------
						// Verify response
						// ------------------------------------------------

						if (writeAck !== bus_write) begin
							//log_fid	=	$fopen("report/DLL_Log.txt", "a");
							HMC_Shutdown();
							$fwrite		(log_fid, "FIOH %3d, @%12t: ERROR: Unexpected writeAck!, Expected %1d, Received %1d.\n", handler_id, $time, bus_write, writeAck);
							//$fclose	(log_fid);
							$display("");
							$display("ERROR: Unexpected writeAck!");
							$display("Expected = %0d", bus_write);
							$display("Received = %0d", writeAck);
							$fatal(1);
						end

						if (responseAddress !== addr) begin
							//log_fid	=	$fopen("report/DLL_Log.txt", "a");
							HMC_Shutdown();
							$fwrite		(log_fid, "FIOH %3d, @%12t: ERROR: Unexpected response address!, Expected 0x%8h, Received 0x%8h.\n", handler_id, $time, addr, responseAddress);
							//$fclose	(log_fid);
							$display("");
							$display("ERROR: Unexpected response address!");
							$display("Expected = 0x%0h", addr);
							$display("Received = 0x%0h", responseAddress);
							//$fatal(1);
						end

						if (responseBytes !== byte_count) begin
							//log_fid	=	$fopen("report/DLL_Log.txt", "a");
							HMC_Shutdown();
							$fwrite		(log_fid, "FIOH %3d, @%12t: ERROR: Unexpected response size!, Expected 0x%2d, Received 0x%2s.\n", handler_id, $time, byte_count, responseBytes);
							//$fclose	(log_fid);
							$display("");
							$display("ERROR: Unexpected response size!");
							$display("Expected = %0d", byte_count);
							$display("Received = %0d", responseBytes);
							$fatal(1);
						end

						if (handler_id !== responseVaultID) begin
							//log_fid	=	$fopen("report/DLL_Log.txt", "a");
							HMC_Shutdown();
							$fwrite		(log_fid, "FIOH %3d, @%12t: ERROR: Unexpected response Vault I!, Expected 0x%2d, Received 0x%2s.\n", handler_id, $time, handler_id, responseVaultID);
							//$fclose	(log_fid);
							$display("");
							$display("ERROR: Unexpected response vault ID!");
							$display("Expected = %0d", handler_id);
							$display("Received = %0d", responseVaultID);
							$fatal(1);
						end

						n_s = 3'b100;
						$fwrite		(log_fid, "FIOH %3d, @%12t: HMC Response Receive.\n", handler_id, $time);
					end
				end
			end

			3'b100: begin
				fsm_ps		= 4;
				n_s			= eq	?	3'b101	:	(eqRd128	?	3'b010		:	3'b100);
				sdout_rdy	= bus_read;
				bus_wait	= 1'b0;
				cnt			= bus_read ? 1'b1 : bus_sd_in_rdy;
				mem_wen		= bus_write & bus_sd_in_rdy;
			end

			3'b101: begin
				fsm_ps		= 5;
				n_s			= bus_cs ? 3'b101 : 3'b000;
				bus_done	= 1'b1;
			end

			default: n_s	= p_s;
		endcase
	end

	// ---------------------------------------------------------------------
	// Registered bus-side read data path
	// ---------------------------------------------------------------------
	always_ff @(posedge clk or posedge rst) begin
		if (rst) begin
			bus_sd_out_rdy <= 1'b0;
			bus_sd_out_0	<= '0;
			bus_sd_out_1	<= '0;
			bus_sd_out_2	<= '0;
			bus_sd_out_3	<= '0;
			bus_sd_out_4	<= '0;
			bus_sd_out_5	<= '0;
			bus_sd_out_6	<= '0;
			bus_sd_out_7	<= '0;
		end else begin
			bus_sd_out_rdy	<= sdout_rdy;
			bus_sd_out_0	<= mem_din_0;
			bus_sd_out_1	<= mem_din_1;
			bus_sd_out_2	<= mem_din_2;
			bus_sd_out_3	<= mem_din_3;
			bus_sd_out_4	<= mem_din_4;
			bus_sd_out_5	<= mem_din_5;
			bus_sd_out_6	<= mem_din_6;
			bus_sd_out_7	<= mem_din_7;
		end
	end

	// ---------------------------------------------------------------------
	// Address / count (burst) register
	// ---------------------------------------------------------------------
	always_ff @(posedge clk or posedge rst) begin
		if (rst) begin
			addr		<= '0;
			cntr		<= '0;
		end else if (load) begin
			addr		<= bus_add;
			cntr		<= {1'b0, bus_cnt} + 1'b1;
		end else if (cnt) begin
			addr		<= addr + 4'b1000;
			cntr		<= cntr - 4'b1000;
		end
	end

	// ---------------------------------------------------------------------
	// Combinational assigns
	// ---------------------------------------------------------------------
	assign eq			= (cntr == 8)		?	1'b1	:	1'b0;
	assign eqRd128		= (cntr[2:0] == 0)	?	1'b1	:	1'b0;
	assign mem_dout_0	= bus_sd_in_0;
	assign mem_dout_1	= bus_sd_in_1;
	assign mem_dout_2	= bus_sd_in_2;
	assign mem_dout_3	= bus_sd_in_3;
	assign mem_dout_4	= bus_sd_in_4;
	assign mem_dout_5	= bus_sd_in_5;
	assign mem_dout_6	= bus_sd_in_6;
	assign mem_dout_7	= bus_sd_in_7;
	assign mem_add		= addr;
	assign mem_read_op	= bus_read;
	assign mem_write_op	= bus_write;
	assign dummy		= fsm_ps;

	// ---------------------------------------------------------------------
	// Initializing CasHMC
	// ---------------------------------------------------------------------
	initial 
	begin
		log_fid	=	$fopen("report/DLL_Log.txt", "w");
		$fclose	(log_fid);
		#1;
		init_ok =	HMC_Init();
		log_fid	=	$fopen("report/DLL_Log.txt", "a");
		if (!init_ok)
		begin
			$fwrite	(log_fid, "FIOH %3d, @%12t: HMC initialization FAILED!  \n", handler_id, $time);
			$fatal(1);
		end;
		$fwrite		(log_fid, "FIOH %3d, @%12t: HMC initialization SUCCEEDED! \n", handler_id, $time);
		//$fclose	(log_fid);
	end





endmodule
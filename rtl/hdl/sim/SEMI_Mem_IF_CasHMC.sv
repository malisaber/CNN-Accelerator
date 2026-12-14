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
	output	logic							bus_done,
	output	logic							bus_wait,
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
	output	logic	[2:0]					dummy,
	output	logic	[C_PHY_ADD_SIZE-1:0]	out_Maxs,
	output	logic	[C_PHY_ADD_SIZE-1:0]	out_cntr,
	output	logic							out_eq,
	output	logic							out_eq_RD128
);

	// ============================================================
	// CasHMC DPI interface
	// ============================================================
	import "DPI-C" function bit  HMC_Init();
	import "DPI-C" function void HMC_Shutdown();
	import "DPI-C" function void HMC_Update();

	import "DPI-C" function bit HMC_Read(
		int unsigned     vaultID,
		longint unsigned address,
		int unsigned     bytes
	);

	import "DPI-C" function bit HMC_Write(
		int unsigned     vaultID,
		longint unsigned address,
		int unsigned     bytes
	);

	// Check response availability for a specific vault.
	import "DPI-C" function bit HMC_HasResponse(
		int unsigned vaultID
	);

	// Get one response from a specific vault.
	import "DPI-C" function bit HMC_GetResponse(
		int unsigned     vaultID,
		output bit       writeAck,
		output int unsigned tag,
		output longint unsigned address,
		output int unsigned bytes,
		output int unsigned responseVaultID
	);

	// ============================================================
	// Parameters / constants
	// ============================================================
	localparam int NUM_VAULTS = 16;
	localparam int BYTE_COUNT = 112;	// bytes per HMC request (was 'byte_count')

	localparam logic [2:0] S_IDLE     = 3'b000;
	localparam logic [2:0] S_LOAD     = 3'b001;
	localparam logic [2:0] S_ISSUE    = 3'b010;
	localparam logic [2:0] S_WAITRESP = 3'b011;
	localparam logic [2:0] S_XFER     = 3'b100;
	localparam logic [2:0] S_DONE     = 3'b101;

	localparam int FIFO_W     = 8 * C_WORD_SIZE;		// one beat = 8 words
	localparam int FIFO_DEPTH = 64;						// one beat = 8 words

	// ============================================================
	// Internal signals
	// ============================================================
	integer				log_fid;
	integer				log_fid2;

	// Variables used by the DPI calls (written ONLY from the clocked block)
	bit					writeAck;
	int unsigned		tag;
	longint unsigned	responseAddress;
	int unsigned		responseBytes;
	int unsigned		responseVaultID;
	bit					init_ok;
	bit					write_ok;
	bit					read_ok;
	bit					ok;

	// Registered result of the DPI polling: a verified response was received.
	// This is a real signal, so always_comb is sensitive to it.
	logic				hmc_resp_valid;

	logic [2:0]			p_s = 3'b000;
	logic [2:0]			n_s;

	logic [C_PHY_ADD_SIZE-1:0]	addr;
	logic [C_PHY_CNT_SIZE:0]	Maxs;	// total words of the burst (bus_cnt + 1)
	logic [C_PHY_CNT_SIZE:0]	cntr;	// words already transferred
	logic load, cnt, eq, eqRd128;
	logic sdout_rdy;
	(* keep = "true" *) logic [2:0]	fsm_ps;

	// ---- write FIFO signals ----
	logic					fifo_push;
	logic					fifo_pop;
	logic					fifo_full;
	logic					fifo_empty;
	logic [FIFO_W-1:0]		fifo_din;
	logic [FIFO_W-1:0]		fifo_dout;

	// ============================================================
	// Helper: log a message, shut the model down, and abort.
	// ============================================================
	task automatic hmc_fail(input string msg);
		integer fid;
		begin
			fid = $fopen("report/DLL_Log.txt", "a");
			$fwrite(fid, "FIOH %3d, @%12t: %s\n", handler_id, $time, msg);
			$fclose(fid);
			$display("ERROR (handler %0d): %s", handler_id, msg);
			HMC_Shutdown();
			$fatal(1, "%s", msg);
		end
	endtask

	// Helper: append a line to the log.
	task automatic hmc_log(input string msg);
		integer fid;
		begin
			fid = $fopen("report/DLL_Log.txt", "a");
			$fwrite(fid, "FIOH %3d, @%12t: %s\n", handler_id, $time, msg);
			$fclose(fid);
		end
	endtask

	// ============================================================
	// Write FIFO (VHDL FIFO_v2, show-ahead read: data_out = head word)
	// ============================================================
	assign fifo_din = {bus_sd_in_7, bus_sd_in_6, bus_sd_in_5, bus_sd_in_4,
	                   bus_sd_in_3, bus_sd_in_2, bus_sd_in_1, bus_sd_in_0};

	FIFO_v2 #(
		.depth        (FIFO_DEPTH),
		.word_size    (FIFO_W),
		.reged_output (0)
	) u_wr_fifo (
		.clk      (clk),
		.rst      (rst),
		.push     (fifo_push),
		.data_in  (fifo_din),
		.full     (fifo_full),
		.pop      (fifo_pop),
		.data_out (fifo_dout),
		.empty    (fifo_empty)
	);


	// ---------------------------------------------------------------------
	// State register (async reset)
	// ---------------------------------------------------------------------
	always_ff @(posedge clk or posedge rst) begin
		if (rst)
			p_s <= S_IDLE;
		else
			p_s <= n_s;
	end

	// ---------------------------------------------------------------------
	// HMC interaction: ALL DPI calls live here, once per clock edge.
	// The combinational FSM below only sees the registered result.
	// ---------------------------------------------------------------------
	always_ff @(posedge clk or posedge rst) begin
		if (rst) begin
			hmc_resp_valid <= 1'b0;
		end else begin
			hmc_resp_valid <= 1'b0;		// default: single-cycle pulse

			case (p_s)
				// ----------------------------------------------------
				// Issue the command (addr is already registered here)
				// ----------------------------------------------------
				S_ISSUE: begin
					if (bus_read) begin
						read_ok = HMC_Read(handler_id, addr, BYTE_COUNT);
						hmc_log("HMC Read Command Issued.");
						if (!read_ok)
							hmc_fail("HMC Read Command Failed.");
					end

					if (bus_write) begin
						write_ok = HMC_Write(handler_id, addr, BYTE_COUNT);
						hmc_log("HMC Write Command Issued.");
						if (!write_ok)
							hmc_fail("HMC Write Command Failed.");
					end
				end

				// ----------------------------------------------------
				// Poll for the response (skip if one was just accepted)
				// ----------------------------------------------------
				S_WAITRESP: begin
					if (!hmc_resp_valid && HMC_HasResponse(handler_id)) begin
						writeAck        = 0;
						tag             = 0;
						responseAddress = 0;
						responseBytes   = 0;
						responseVaultID = 0;

						ok = HMC_GetResponse(handler_id, writeAck, tag,
						                     responseAddress, responseBytes,
						                     responseVaultID);

						if (ok) begin
							//$display("[%0t] handler %0d: writeAck=%0d tag=%0d addr=0x%0h bytes=%0d vault=%0d",
							//         $time, handler_id, writeAck, tag,
							//         responseAddress, responseBytes, responseVaultID);

							// ---- Verify response ----
							if (writeAck !== bus_write)
								hmc_fail($sformatf("Unexpected writeAck! Expected %0d, Received %0d.",
								                   bus_write, writeAck));

							if (responseAddress !== 64'(addr)) begin
								// Original code had $fatal commented out here: warn only.
								hmc_log($sformatf("WARNING: Unexpected response address! Expected 0x%0h, Received 0x%0h.",
								                  addr, responseAddress));
								$display("WARNING: Unexpected response address! Expected = 0x%0h, Received = 0x%0h",
								         addr, responseAddress);
							end

							if (responseBytes !== BYTE_COUNT)
								hmc_fail($sformatf("Unexpected response size! Expected %0d, Received %0d.",
								                   BYTE_COUNT, responseBytes));

							if (responseVaultID !== handler_id)
								hmc_fail($sformatf("Unexpected response vault ID! Expected %0d, Received %0d.",
								                   handler_id, responseVaultID));

							hmc_log("HMC Response Receive.");
							hmc_resp_valid <= 1'b1;
						end
					end
				end

				default: ;
			endcase
		end
	end

	// ---------------------------------------------------------------------
	// Next-state logic + Moore/Mealy output logic  (pure combinational,
	// no DPI calls, no file I/O, no side effects)
	// ---------------------------------------------------------------------
	always_comb begin
		bus_done	= 1'b0;
		load		= 1'b0;
		cnt			= 1'b0;
		sdout_rdy	= 1'b0;
		bus_wait	= 1'b1;
		mem_wen		= 1'b0;
		fifo_push	= 1'b0;
		fifo_pop	= 1'b0;
		n_s			= p_s;
		fsm_ps		= p_s;

		case (p_s)
			S_IDLE: begin
				n_s      = bus_cs ? S_LOAD : S_IDLE;
				bus_done = 1'b1;
			end

			S_LOAD: begin
				n_s  = S_ISSUE;
				load = 1'b1;
				// writes: the FIFO already accepts data, so release the sender
				bus_wait = 1'b0;
				fifo_push = bus_sd_in_rdy;
			end

			S_ISSUE: begin
				n_s = S_WAITRESP;	// command is issued by the clocked block
				bus_wait = 1'b0;
				fifo_push = bus_sd_in_rdy;
			end

			S_WAITRESP: begin
				n_s = hmc_resp_valid ? S_XFER : S_WAITRESP;
				bus_wait = 1'b0;
				fifo_push = bus_sd_in_rdy;
			end

			S_XFER: begin
				fifo_push	= bus_write & bus_sd_in_rdy;
				fifo_pop	= bus_write & (!fifo_empty);
				sdout_rdy	= bus_read;
				bus_wait	= 1'b0;
				cnt			= bus_read ? 1'b1 : !fifo_empty;
				mem_wen		= bus_write & (!fifo_empty);
				n_s			= eq ? S_DONE : (eqRd128 ? S_ISSUE : S_XFER);
			end

			S_DONE: begin
				n_s      = bus_cs ? S_DONE : S_IDLE;
				bus_done = 1'b1;
			end

			default: begin
				n_s = S_IDLE;
			end
		endcase
	end

	// ---------------------------------------------------------------------
	// Registered bus-side read data path
	// ---------------------------------------------------------------------
	always_ff @(posedge clk or posedge rst) begin
		if (rst) begin
			bus_sd_out_rdy	<= 1'b0;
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
			addr <= '0;
			cntr <= '0;
			Maxs <= '0;
		end else if (load) begin
			addr <= bus_add;
			Maxs <= {1'b0, bus_cnt} + 1'b1;
			cntr <= '0;
		end else if (cnt) begin
			addr <= addr + 4'b1000;
			cntr <= cntr + 4'b1000;
		end
	end

	// ---------------------------------------------------------------------
	// Combinational assigns
	// ---------------------------------------------------------------------
	assign eq			= (cntr 		== (Maxs-8))	? 1'b1 : 1'b0;
	assign eqRd128		= (cntr[5:0]	== 6'b111000)	? 1'b1 : 1'b0;

	// Memory write data now comes from the FIFO head (show-ahead output)
	assign mem_dout_0	= fifo_dout[0*C_WORD_SIZE +: C_WORD_SIZE];
	assign mem_dout_1	= fifo_dout[1*C_WORD_SIZE +: C_WORD_SIZE];
	assign mem_dout_2	= fifo_dout[2*C_WORD_SIZE +: C_WORD_SIZE];
	assign mem_dout_3	= fifo_dout[3*C_WORD_SIZE +: C_WORD_SIZE];
	assign mem_dout_4	= fifo_dout[4*C_WORD_SIZE +: C_WORD_SIZE];
	assign mem_dout_5	= fifo_dout[5*C_WORD_SIZE +: C_WORD_SIZE];
	assign mem_dout_6	= fifo_dout[6*C_WORD_SIZE +: C_WORD_SIZE];
	assign mem_dout_7	= fifo_dout[7*C_WORD_SIZE +: C_WORD_SIZE];

	assign mem_add		= addr;
	assign mem_read_op	= bus_read;
	assign mem_write_op	= bus_write;
	assign dummy		= fsm_ps;

	assign out_Maxs		= Maxs;
	assign out_cntr		= cntr;
	assign out_eq		= eq;
	assign out_eq_RD128	= eqRd128;

	// ---------------------------------------------------------------------
	// Initializing CasHMC
	// ---------------------------------------------------------------------
	initial begin
		log_fid2 = $fopen("report/DLL_Log.txt", "w");
		$fclose(log_fid2);
		#1;
		init_ok  = HMC_Init();
		log_fid2 = $fopen("report/DLL_Log.txt", "a");
		if (!init_ok) begin
			$fwrite(log_fid2, "FIOH %3d, @%12t: HMC initialization FAILED!\n", handler_id, $time);
			$fclose(log_fid2);		// close BEFORE $fatal
			$fatal(1, "HMC initialization FAILED");
		end
		$fwrite(log_fid2, "FIOH %3d, @%12t: HMC initialization SUCCEEDED!\n", handler_id, $time);
		$fclose(log_fid2);
	end

endmodule
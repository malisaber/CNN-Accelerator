

module semi_mem_if_cashmc #(
    parameter int handler_id     = 32,
    parameter int C_PHY_ADD_SIZE = 32,
    parameter int C_PHY_CNT_SIZE = 8,
    parameter int C_WORD_SIZE    = 32
)(
    input  logic clk,
    input  logic rst,

    // Bus-side interface
    input  logic                          bus_cs,
    output logic                          bus_done,
    output logic                          bus_wait,
    input  logic                          bus_read,
    input  logic                          bus_write,
    input  logic [C_PHY_ADD_SIZE-1:0]     bus_add,
    input  logic [C_PHY_CNT_SIZE-1:0]     bus_cnt,
    output logic [C_WORD_SIZE-1:0]        bus_sd_out,
    output logic                          bus_sd_out_rdy,
    input  logic [C_WORD_SIZE-1:0]        bus_sd_in,
    input  logic                          bus_sd_in_rdy,

    // Memory-side interface
    output logic                          mem_read_op,
    output logic                          mem_write_op,
    output logic [C_PHY_ADD_SIZE-1:0]     mem_add,
    output logic                          mem_wen,
    input  logic [C_WORD_SIZE-1:0]        mem_din,
    output logic [C_WORD_SIZE-1:0]        mem_dout
);
	// ============================================================
    // CasHMC DPI interface
    // ============================================================

    import "DPI-C" function bit HMC_Init();
    import "DPI-C" function void HMC_Shutdown();
    import "DPI-C" function void HMC_Update();
    import "DPI-C" function void HMC_Reset();

    import "DPI-C" function bit HMC_Read(
        longint unsigned address,
        int unsigned bytes
    );

    import "DPI-C" function bit HMC_Write(
        longint unsigned address,
        int unsigned bytes
    );

    import "DPI-C" function bit HMC_HasResponse();

    import "DPI-C" function bit HMC_GetResponse(
        output bit writeAck,
        output int unsigned tag,
        output longint unsigned address,
        output int unsigned bytes
    );
	

    // ============================================================
    // CasHMC parameters
    // ============================================================
	integer				log_fid;
    bit              	writeAck;
    int unsigned     	tag;
    int unsigned     	byte_count;
    longint unsigned 	responseAddress;
    int unsigned     	responseBytes;
    bit init_ok;
    bit write_ok;
    bit read_ok;
    bit response_ok;
    int cycle;


    // ---------------------------------------------------------------------
    // FSM state type
    // ---------------------------------------------------------------------
    typedef enum logic [1:0] {IDLE, LD, PUT, RESP, MEM, COMP} fsm_t;
    fsm_t p_s, n_s;


    logic [C_PHY_ADD_SIZE-1:0] addr;
    logic [C_PHY_CNT_SIZE:0]   cntr;   // one bit wider than bus_cnt, as in original
    logic load, cnt, eq;
    logic sdout_rdy;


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
            p_s <= IDLE;
        else
            p_s <= n_s;
    end


    // ---------------------------------------------------------------------
    // Next-state logic + Moore/Mealy output logic
    // ---------------------------------------------------------------------
    always_comb begin
        bus_done   = 1'b0;
        load       = 1'b0;
        cnt        = 1'b0;
        sdout_rdy  = 1'b0;
        bus_wait   = 1'b1;
        mem_wen    = 1'b0;
        n_s        = p_s;
		byte_count = 512;

        unique case (p_s)
            IDLE: begin
                n_s      = bus_cs ? LD : IDLE;
                bus_done = 1'b1;
            end

            LD: begin
                n_s  = PUT;
                load = 1'b1;
            end

			PUT: begin
				n_s  = RESP;

				if (bus_read)
				begin
					read_ok = HMC_Read(addr, byte_count);
					if (!read_ok)
					begin
						log_fid	=	$fopen("report/DLL_Log.txt", "a");
        			    $display("ERROR: HMC_Read() FAILED");
        			    HMC_Shutdown();
						$fwrite		(log_fid, "FIOH %3d, @%12t: HMC Read  Command Failed.", handler_id, $time);
						$fclose		(log_fid);
        			    $fatal(1);
        			end
				end

				if (bus_write)
				begin
					write_ok = HMC_Write(addr, byte_count);
					if (!write_ok)
					begin
						log_fid	=	$fopen("report/DLL_Log.txt", "a");
        			    $display("ERROR: HMC_Write() FAILED");
        			    HMC_Shutdown();
						$fwrite		(log_fid, "FIOH %3d, @%12t: HMC Write Command Failed.", handler_id, $time);
						$fclose		(log_fid);
        			    $fatal(1);
        			end
				end
			end

			RESP: begin
				n_s = Resp;
				if (HMC_HasResponse())
				begin
					
                	writeAck      = 0;
                	tag           = 0;
                	responseAddress = 0;
                	responseBytes = 0;

                	if (HMC_GetResponse( writeAck, tag, responseAddress, responseBytes)) begin
                	    // ------------------------------------------------
                	    // Verify response
                	    // ------------------------------------------------

                	    if (writeAck !== bus_write) begin
							log_fid	=	$fopen("report/DLL_Log.txt", "a");
							HMC_Shutdown();
							$fwrite		(log_fid, "FIOH %3d, @%12t: ERROR: Unexpected writeAck!, Expected %1d, Received %1d.", handler_id, $time, bus_write, writeAck);
							$fclose		(log_fid);
                	        $display("");
                	        $display("ERROR: Unexpected writeAck!");
                	        $display("Expected = %0d", bus_write);
                	        $display("Received = %0d", writeAck);
                	        $fatal(1);
                	    end

                	    if (responseAddress !== addr) begin
							log_fid	=	$fopen("report/DLL_Log.txt", "a");
							HMC_Shutdown();
							$fwrite		(log_fid, "FIOH %3d, @%12t: ERROR: Unexpected response address!, Expected 0x%8h, Received 0x%8h.", handler_id, $time, addr, responseAddress);
							$fclose		(log_fid);
							$display("");
							$display("ERROR: Unexpected response address!");
							$display("Expected = 0x%0h", addr);
							$display("Received = 0x%0h", responseAddress);
							$fatal(1);
                	    end

                	    if (responseBytes !== TEST_BYTES) begin
							log_fid	=	$fopen("report/DLL_Log.txt", "a");
							HMC_Shutdown();
							$fwrite		(log_fid, "FIOH %3d, @%12t: ERROR: Unexpected response size!, Expected 0x%2d, Received 0x%2s.", handler_id, $time, byte_count, responseBytes);
							$fclose		(log_fid);
                	        $display("");
                	        $display("ERROR: Unexpected response size!");
                	        $display("Expected = %0d", byte_count);
                	        $display("Received = %0d", responseBytes);
                	        $fatal(1);
                	    end

                	    n_s = MEM;
                	end
				end
			end

            MEM: begin
                n_s       = eq ? COMP : MEM;
                sdout_rdy = bus_read;
                bus_wait  = 1'b0;
                cnt       = bus_read ? 1'b1 : bus_sd_in_rdy;
                mem_wen   = bus_write & bus_sd_in_rdy;
            end

            COMP: begin
                n_s      = bus_cs ? COMP : IDLE;
                bus_done = 1'b1;
            end

            default: n_s = p_s;
        endcase
    end

    // ---------------------------------------------------------------------
    // Registered bus-side read data path
    // ---------------------------------------------------------------------
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            bus_sd_out_rdy <= 1'b0;
            bus_sd_out     <= '0;
        end else begin
            bus_sd_out_rdy <= sdout_rdy;
            bus_sd_out     <= mem_din;
        end
    end

    // ---------------------------------------------------------------------
    // Address / count (burst) register
    // ---------------------------------------------------------------------
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            addr <= '0;
            cntr <= '0;
        end else if (load) begin
            addr <= bus_add;
            cntr <= {1'b0, bus_cnt} + 1'b1;
        end else if (cnt) begin
            addr <= addr + 1'b1;
            cntr <= cntr - 1'b1;
        end
    end

    // ---------------------------------------------------------------------
    // Combinational assigns
    // ---------------------------------------------------------------------
    assign eq           = (cntr == 1) ? 1'b1 : 1'b0;
    assign mem_dout      = bus_sd_in;
    assign mem_add       = addr;
    assign mem_read_op   = bus_read;
    assign mem_write_op  = bus_write;


	// ---------------------------------------------------------------------
    // Initializing CasHMC
    // ---------------------------------------------------------------------
    initial 
	begin
    	init_ok = HMC_Init();
		log_fid	=	$fopen("report/DLL_Log.txt", "w");
		if (!init_ok)
		begin
			$fwrite	(log_fid, "FIOH %3d, @%12t: Initializing the HMC: FAILED!", handler_id, $time);
			$fatal(1);
		end;
		$fwrite		(log_fid, "FIOH %3d, @%12t: Initializing the HMC: OK!", handler_id, $time);
		$fclose		(log_fid);
	end





endmodule
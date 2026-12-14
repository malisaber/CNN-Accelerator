library IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.my_pack_v2.ALL;
USE work.MEM_MAPS.ALL;
USE IEEE.math_real.ALL;

entity SIM_SYSTEM is 
	--GENERIC();
end SIM_SYSTEM;
 
architecture Behavioral of SIM_SYSTEM is
	--------------------------------------------------------------------------
	--		CONSTANTs
	--------------------------------------------------------------------------
	CONSTANT	clk_per					:	TIME	:=	10 NS;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	--		COMPONENTS
	--------------------------------------------------------------------------
	COMPONENT	SYSTEM
	GENERIC(
		DNoC_BASE_ADDRESS				:	INTEGER			:=	my_to_uint(X"00000000"));
	PORT(
		clk								:	IN	std_logic;
		rst								:	IN	std_logic;
		
		--	CONFIG
		ACCELERATOR_CONNECT				:	OUT	std_logic;
		
		
		--	Tx line
		Rx_Rx							:	IN	std_logic;
		Tx_Tx							:	OUT	std_logic;
		
		--	NoC
		------	DRAM MEMORY NoC
		--DNoC_PORT_clk					:	IN	std_logic;
		--DNoC_PORT_Dot_Rdy				:	OUT	std_logic;
		--DNoC_PORT_SEL_This				:	OUT	std_logic;
		--DNoC_PORT_Address				:	IN	std_logic_vector(31	DOWNTO	0);
		--DNoC_PORT_Data_in				:	IN	std_logic_vector(31	DOWNTO	0);
		--DNoC_PORT_WEN					:	IN	std_logic;
		--DNoC_PORT_OEN					:	IN	std_logic;
		--DNoC_PORT_Data_out				:	OUT	std_logic_vector(31	DOWNTO	0);
		------	MAIN PORT
		MEM_MAIN_PORT_clk				:	OUT	std_logic;
		MEM_MAIN_PORT_Dot_Rdy			:	IN	std_logic;
		MEM_MAIN_PORT_SEL_This			:	IN	std_logic;
		MEM_MAIN_PORT_Address			:	OUT	std_logic_vector(31	DOWNTO	0);
		MEM_MAIN_PORT_Data_in			:	OUT	std_logic_vector(31	DOWNTO	0);
		MEM_MAIN_PORT_WEN				:	OUT	std_logic;
		MEM_MAIN_PORT_OEN				:	OUT	std_logic;
		MEM_MAIN_PORT_Data_out			:	IN	std_logic_vector(31	DOWNTO	0);
		------	uProcessor PORT
		uPROC_PORT_clk					:	OUT	std_logic;
		uPROC_PORT_rst					:	OUT	std_logic;
		uPROC_PORT_rd_o					:	OUT	std_logic;
		uPROC_PORT_flush_o				:	OUT	std_logic;
		uPROC_PORT_invalidate_o			:	OUT	std_logic;
		uPROC_PORT_valid_i				:	IN	std_logic;
		uPROC_PORT_error_i				:	IN	std_logic;
		uPROC_PORT_accept_i				:	IN	std_logic;
		uPROC_PORT_Address_o			:	OUT	std_logic_vector(31	DOWNTO	0);
		uPROC_PORT_Data_out_i			:	IN	std_logic_vector(63	DOWNTO	0);
		------	CONTROL
		RUN_SYS_ALLOW					:	IN	std_logic;
		INT_REQ_SYS_PC					:	IN	std_logic;
		INT_ACK_SYS_PC					:	OUT	std_logic;
		
		
		--	To Vault Controller 
		--	OCM	Memory	(to out of chip memory controller)
		------	Out Gate	to Memory Controller Unit
		OGM_2VCU_req					:	OUT	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_grant					:	IN	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_done					:	IN	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_wait					:	IN	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_read					:	OUT	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_write					:	OUT	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_Add					:	OUT	Unc_2D_P_Addr_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_Cnt					:	OUT	Unc_2D_P_Cont_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_in_0				:	IN	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_in_1				:	IN	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_in_2				:	IN	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_in_3				:	IN	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_in_4				:	IN	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_in_5				:	IN	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_in_6				:	IN	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_in_7				:	IN	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_in_rdy				:	IN	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_out_0				:	OUT	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_out_1				:	OUT	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_out_2				:	OUT	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_out_3				:	OUT	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_out_4				:	OUT	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_out_5				:	OUT	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_out_6				:	OUT	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_out_7				:	OUT	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
		OGM_2VCU_MD_out_rdy				:	OUT	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0));
	END	COMPONENT;
	--------------------------------------------------------------------------
	COMPONENT	Semi_serializer
	GENERIC(
		BASE_ADDRESS					:	INTEGER			:=	my_to_uint(X"00000000");
		ENDx_ADDRESS					:	INTEGER			:=	my_to_uint(X"00000000");
		handler_id						:	INTEGER			:=	0);
	PORT(
		clk								:	IN	std_logic;
		rst								:	IN	std_logic;
		--	To Vault Controller 
		--	OCM	Memory	(to out of chip memory controller)
		------	Out Gate	to Memory Controller Unit
		OGM_2VCU_req					:	IN	std_logic;
		OGM_2VCU_grant					:	OUT	std_logic;
		OGM_2VCU_done					:	OUT	std_logic;
		OGM_2VCU_wait					:	OUT	std_logic;
		OGM_2VCU_read					:	IN	std_logic;
		OGM_2VCU_write					:	IN	std_logic;
		OGM_2VCU_Add					:	IN	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		OGM_2VCU_Cnt					:	IN	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_0				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_1				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_2				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_3				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_4				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_5				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_6				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_7				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_rdy				:	IN	std_logic;
		OGM_2VCU_MD_out_0				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_1				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_2				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_3				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_4				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_5				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_6				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_7				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_rdy				:	OUT	std_logic);
	END	COMPONENT;
	--------------------------------------------------------------------------
	COMPONENT	Semi_serializer_CasHMC
	GENERIC(
		BASE_ADDRESS					:	INTEGER			:=	my_to_uint(X"00000000");
		ENDx_ADDRESS					:	INTEGER			:=	my_to_uint(X"00000000");
		handler_id						:	INTEGER			:=	0);
	PORT(
		clk								:	IN	std_logic;
		rst								:	IN	std_logic;
		--	To Vault Controller 
		--	OCM	Memory	(to out of chip memory controller)
		------	Out Gate	to Memory Controller Unit
		OGM_2VCU_req					:	IN	std_logic;
		OGM_2VCU_grant					:	OUT	std_logic;
		OGM_2VCU_done					:	OUT	std_logic;
		OGM_2VCU_wait					:	OUT	std_logic;
		OGM_2VCU_read					:	IN	std_logic;
		OGM_2VCU_write					:	IN	std_logic;
		OGM_2VCU_Add					:	IN	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		OGM_2VCU_Cnt					:	IN	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_0				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_1				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_2				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_3				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_4				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_5				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_6				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_7				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_in_rdy				:	IN	std_logic;
		OGM_2VCU_MD_out_0				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_1				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_2				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_3				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_4				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_5				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_6				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_7				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2VCU_MD_out_rdy				:	OUT	std_logic);
	END	COMPONENT;
	--------------------------------------------------------------------------
	COMPONENT	Scheduler_Main_Memory
	GENERIC(
		MAIN_BASE_ADDRESS				:	INTEGER	:=	to_integer(SIGNED(X_check(X"FFFF0000")));
		DNoC_BASE_ADDRESS				:	INTEGER	:=	to_integer(SIGNED(X_check(X"FFFF0000")));
		LINE_COUNT						:	INTEGER	:=	2048);
	PORT(
		--	MAIN PORT
		MAIN_PORT_clk					:	IN	std_logic;
		MAIN_PORT_Dot_Rdy				:	OUT	std_logic;
		MAIN_PORT_SEL_This				:	OUT	std_logic;
		MAIN_PORT_Address				:	IN	std_logic_vector(31	DOWNTO	0);
		MAIN_PORT_Data_in				:	IN	std_logic_vector(31	DOWNTO	0);
		MAIN_PORT_WEN					:	IN	std_logic;
		MAIN_PORT_OEN					:	IN	std_logic;
		MAIN_PORT_Data_out				:	OUT	std_logic_vector(31	DOWNTO	0);
		--	DRAM NoC PORT
		DNoC_PORT_clk					:	IN	std_logic;
		DNoC_PORT_Dot_Rdy				:	OUT	std_logic;
		DNoC_PORT_SEL_This				:	OUT	std_logic;
		DNoC_PORT_Address				:	IN	std_logic_vector(31	DOWNTO	0);
		DNoC_PORT_Data_in				:	IN	std_logic_vector(31	DOWNTO	0);
		DNoC_PORT_WEN					:	IN	std_logic;
		DNoC_PORT_OEN					:	IN	std_logic;
		DNoC_PORT_Data_out				:	OUT	std_logic_vector(31	DOWNTO	0));
	END	COMPONENT;
	--------------------------------------------------------------------------
	COMPONENT	Scheduler_Main_Memory_64x
	GENERIC(
		MAIN_BASE_ADDRESS				:	INTEGER	:=	to_integer(SIGNED(X_check(X"FFFF0000")));
		DNoC_BASE_ADDRESS				:	INTEGER	:=	to_integer(SIGNED(X_check(X"FFFF0000")));
		LINE_COUNT						:	INTEGER	:=	4096);
	PORT(
		--	MAIN PORT
		MAIN_PORT_clk					:	IN	std_logic;
		MAIN_PORT_Dot_Rdy				:	OUT	std_logic;
		MAIN_PORT_SEL_This				:	OUT	std_logic;
		MAIN_PORT_Address				:	IN	std_logic_vector(31	DOWNTO	0);
		MAIN_PORT_Data_in				:	IN	std_logic_vector(31	DOWNTO	0);
		MAIN_PORT_WEN					:	IN	std_logic;
		MAIN_PORT_OEN					:	IN	std_logic;
		MAIN_PORT_Data_out				:	OUT	std_logic_vector(31	DOWNTO	0);
		--	DNoC PORT
		DNoC_PORT_clk					:	IN	std_logic;
		DNoC_PORT_Dot_Rdy				:	OUT	std_logic;
		DNoC_PORT_SEL_This				:	OUT	std_logic;
		DNoC_PORT_Address				:	IN	std_logic_vector(31	DOWNTO	0);
		DNoC_PORT_Data_in				:	IN	std_logic_vector(31	DOWNTO	0);
		DNoC_PORT_WEN					:	IN	std_logic;
		DNoC_PORT_OEN					:	IN	std_logic;
		DNoC_PORT_Data_out				:	OUT	std_logic_vector(31	DOWNTO	0);
		--	uProcessor PORT
		uPROC_PORT_clk					:	IN	std_logic;
		uPROC_PORT_rst					:	IN	std_logic;
		uPROC_PORT_rd_i					:	IN	std_logic;
		uPROC_PORT_flush_i				:	IN	std_logic;
		uPROC_PORT_invalidate_i			:	IN	std_logic;
		uPROC_PORT_valid_o				:	OUT	std_logic;
		uPROC_PORT_error_o				:	OUT	std_logic;
		uPROC_PORT_accept_o				:	OUT	std_logic;
		uPROC_PORT_Address				:	IN	std_logic_vector(31	DOWNTO	0);
		uPROC_PORT_Data_out				:	OUT	std_logic_vector(63	DOWNTO	0));
	END	COMPONENT;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	COMPONENT	CasHMC_Clocking
	PORT(
		clk								:	IN	std_logic);
	END	COMPONENT;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	--		SIGNALS
	--------------------------------------------------------------------------
	SIGNAL	clk							:	std_logic;
	SIGNAL	rst							:	std_logic;
	SIGNAL	Rx_Rx						:	std_logic	:=	'1';
	SIGNAL	Tx_Tx						:	std_logic;
	SIGNAL	ACCELERATOR_CONNECT			:	std_logic;
	SIGNAL	DNoC_PORT_clk				:	std_logic;
	SIGNAL	DNoC_PORT_Dot_Rdy			:	std_logic;
	SIGNAL	DNoC_PORT_SEL_This			:	std_logic;
	SIGNAL	DNoC_PORT_Address			:	std_logic_vector(31	DOWNTO	0);
	SIGNAL	DNoC_PORT_Data_in			:	std_logic_vector(31	DOWNTO	0);
	SIGNAL	DNoC_PORT_WEN				:	std_logic;
	SIGNAL	DNoC_PORT_OEN				:	std_logic;
	SIGNAL	DNoC_PORT_Data_out			:	std_logic_vector(31	DOWNTO	0);
	--	DNoC PORT
	SIGNAL	MEM_MAIN_PORT_clk			:	std_logic;
	SIGNAL	MEM_MAIN_PORT_Dot_Rdy		:	std_logic;
	SIGNAL	MEM_MAIN_PORT_SEL_This		:	std_logic;
	SIGNAL	MEM_MAIN_PORT_Address		:	std_logic_vector(31	DOWNTO	0);
	SIGNAL	MEM_MAIN_PORT_Data_in		:	std_logic_vector(31	DOWNTO	0);
	SIGNAL	MEM_MAIN_PORT_WEN			:	std_logic;
	SIGNAL	MEM_MAIN_PORT_OEN			:	std_logic;
	SIGNAL	MEM_MAIN_PORT_Data_out		:	std_logic_vector(31	DOWNTO	0);
	--	uProcessor PORT
	SIGNAL	uPROC_PORT_clk				:	std_logic;
	SIGNAL	uPROC_PORT_rst				:	std_logic;
	SIGNAL	uPROC_PORT_rd_o				:	std_logic;
	SIGNAL	uPROC_PORT_flush_o			:	std_logic;
	SIGNAL	uPROC_PORT_invalidate_o		:	std_logic;
	SIGNAL	uPROC_PORT_valid_i			:	std_logic;
	SIGNAL	uPROC_PORT_error_i			:	std_logic;
	SIGNAL	uPROC_PORT_accept_i			:	std_logic;
	SIGNAL	uPROC_PORT_Address_o		:	std_logic_vector(31	DOWNTO	0);
	SIGNAL	uPROC_PORT_Data_out_i		:	std_logic_vector(63	DOWNTO	0);
	SIGNAL	RUN_SYS_ALLOW				:	std_logic;
	SIGNAL	INT_REQ_SYS_PC				:	std_logic;
	SIGNAL	INT_ACK_SYS_PC				:	std_logic;
	SIGNAL	OGM_2VCU_req				:	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_grant				:	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_done				:	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_wait				:	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_read				:	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_write				:	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_Add				:	Unc_2D_P_Addr_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_Cnt				:	Unc_2D_P_Cont_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_in_0			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_in_1			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_in_2			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_in_3			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_in_4			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_in_5			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_in_6			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_in_7			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_in_rdy			:	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_0			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_1			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_2			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_3			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_4			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_5			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_6			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_7			:	Unc_2D_P_MEMD_array	(3	DOWNTO	0,	3	DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_rdy			:	Unc_2D_array		(3	DOWNTO	0,	3	DOWNTO 0);
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
BEGIN
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	UUT									:	SYSTEM
	GENERIC	MAP(
		DNoC_BASE_ADDRESS				=>	my_to_uint(X"00000000"))
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	CONFIG
		ACCELERATOR_CONNECT				=>	ACCELERATOR_CONNECT,
		--	Tx line
		Rx_Rx							=>	Rx_Rx,
		Tx_Tx							=>	Tx_Tx,
		--	NoC
		------	DRAM MEMORY NoC
		--DNoC_PORT_clk					=>	DNoC_PORT_clk,
		--DNoC_PORT_Dot_Rdy				=>	DNoC_PORT_Dot_Rdy,
		--DNoC_PORT_SEL_This				=>	DNoC_PORT_SEL_This,
		--DNoC_PORT_Address				=>	DNoC_PORT_Address,
		--DNoC_PORT_Data_in				=>	DNoC_PORT_Data_in,
		--DNoC_PORT_WEN					=>	DNoC_PORT_WEN,
		--DNoC_PORT_OEN					=>	DNoC_PORT_OEN,
		--DNoC_PORT_Data_out				=>	DNoC_PORT_Data_out,
		------	MAIN PORT
		MEM_MAIN_PORT_clk				=>	MEM_MAIN_PORT_clk,
		MEM_MAIN_PORT_Dot_Rdy			=>	MEM_MAIN_PORT_Dot_Rdy,
		MEM_MAIN_PORT_SEL_This			=>	MEM_MAIN_PORT_SEL_This,
		MEM_MAIN_PORT_Address			=>	MEM_MAIN_PORT_Address,
		MEM_MAIN_PORT_Data_in			=>	MEM_MAIN_PORT_Data_in,
		MEM_MAIN_PORT_WEN				=>	MEM_MAIN_PORT_WEN,
		MEM_MAIN_PORT_OEN				=>	MEM_MAIN_PORT_OEN,
		MEM_MAIN_PORT_Data_out			=>	MEM_MAIN_PORT_Data_out,
		------	uProcessor PORT
		uPROC_PORT_clk					=>	uPROC_PORT_clk,
		uPROC_PORT_rst					=>	uPROC_PORT_rst,
		uPROC_PORT_rd_o					=>	uPROC_PORT_rd_o	,
		uPROC_PORT_flush_o				=>	uPROC_PORT_flush_o,
		uPROC_PORT_invalidate_o			=>	uPROC_PORT_invalidate_o,
		uPROC_PORT_valid_i				=>	uPROC_PORT_valid_i,
		uPROC_PORT_error_i				=>	uPROC_PORT_error_i,
		uPROC_PORT_accept_i				=>	uPROC_PORT_accept_i,
		uPROC_PORT_Address_o			=>	uPROC_PORT_Address_o,
		uPROC_PORT_Data_out_i			=>	uPROC_PORT_Data_out_i,
		------	CONTROL
		RUN_SYS_ALLOW					=>	RUN_SYS_ALLOW,
		INT_REQ_SYS_PC					=>	INT_REQ_SYS_PC,
		INT_ACK_SYS_PC					=>	INT_ACK_SYS_PC,
		--	To Vault Controller
		OGM_2VCU_req					=>	OGM_2VCU_req,
		OGM_2VCU_grant					=>	OGM_2VCU_grant,
		OGM_2VCU_done					=>	OGM_2VCU_done,
		OGM_2VCU_wait					=>	OGM_2VCU_wait,
		OGM_2VCU_read					=>	OGM_2VCU_read,
		OGM_2VCU_write					=>	OGM_2VCU_write,
		OGM_2VCU_Add					=>	OGM_2VCU_Add,
		OGM_2VCU_Cnt					=>	OGM_2VCU_Cnt,
		OGM_2VCU_MD_in_0				=>	OGM_2VCU_MD_out_0,
		OGM_2VCU_MD_in_1				=>	OGM_2VCU_MD_out_1,
		OGM_2VCU_MD_in_2				=>	OGM_2VCU_MD_out_2,
		OGM_2VCU_MD_in_3				=>	OGM_2VCU_MD_out_3,
		OGM_2VCU_MD_in_4				=>	OGM_2VCU_MD_out_4,
		OGM_2VCU_MD_in_5				=>	OGM_2VCU_MD_out_5,
		OGM_2VCU_MD_in_6				=>	OGM_2VCU_MD_out_6,
		OGM_2VCU_MD_in_7				=>	OGM_2VCU_MD_out_7,
		OGM_2VCU_MD_in_rdy				=>	OGM_2VCU_MD_out_rdy,
		OGM_2VCU_MD_out_0				=>	OGM_2VCU_MD_in_0,
		OGM_2VCU_MD_out_1				=>	OGM_2VCU_MD_in_1,
		OGM_2VCU_MD_out_2				=>	OGM_2VCU_MD_in_2,
		OGM_2VCU_MD_out_3				=>	OGM_2VCU_MD_in_3,
		OGM_2VCU_MD_out_4				=>	OGM_2VCU_MD_in_4,
		OGM_2VCU_MD_out_5				=>	OGM_2VCU_MD_in_5,
		OGM_2VCU_MD_out_6				=>	OGM_2VCU_MD_in_6,
		OGM_2VCU_MD_out_7				=>	OGM_2VCU_MD_in_7,
		OGM_2VCU_MD_out_rdy				=>	OGM_2VCU_MD_in_rdy);
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	Scheduler_Main_Memory_GEN			:	IF	P_uProcessor_in_use = P_USE_AFTAB	GENERATE
		Scheduler_Main_Memory_Unit		:	Scheduler_Main_Memory
		GENERIC	MAP(
			MAIN_BASE_ADDRESS			=>	SING_MEMx_BASE_ADDRESS,
			DNoC_BASE_ADDRESS			=>	my_to_uint(X"00000000"),
			LINE_COUNT					=>	P_Main_MEMx_LINE_COUNT)
		PORT	MAP(
			--	MAIN PORT
			MAIN_PORT_clk				=>	MEM_MAIN_PORT_clk,
			MAIN_PORT_Dot_Rdy			=>	MEM_MAIN_PORT_Dot_Rdy,
			MAIN_PORT_SEL_This			=>	MEM_MAIN_PORT_SEL_This,
			MAIN_PORT_Address			=>	MEM_MAIN_PORT_Address,
			MAIN_PORT_Data_in			=>	MEM_MAIN_PORT_Data_in,
			MAIN_PORT_WEN				=>	MEM_MAIN_PORT_WEN,
			MAIN_PORT_OEN				=>	MEM_MAIN_PORT_OEN,
			MAIN_PORT_Data_out			=>	MEM_MAIN_PORT_Data_out,
			--	MAIN PORT
			DNoC_PORT_clk				=>	DNoC_PORT_clk,
			DNoC_PORT_Dot_Rdy			=>	DNoC_PORT_Dot_Rdy,
			DNoC_PORT_SEL_This			=>	DNoC_PORT_SEL_This,
			DNoC_PORT_Address			=>	DNoC_PORT_Address,
			DNoC_PORT_Data_in			=>	DNoC_PORT_Data_in,
			DNoC_PORT_WEN				=>	DNoC_PORT_WEN,
			DNoC_PORT_OEN				=>	DNoC_PORT_OEN,
			DNoC_PORT_Data_out			=>	DNoC_PORT_Data_out);
		uPROC_PORT_valid_i				<=	'0';
		uPROC_PORT_error_i				<=	'0';
		uPROC_PORT_accept_i				<=	'0';
		uPROC_PORT_Data_out_i			<=	(OTHERS => '0');
	END GENERATE;
	--------------------------------------------------------------------------
	Scheduler_Main_Memory_x64_GEN		:	IF	P_uProcessor_in_use = P_USE_BIRISC	GENERATE
		Scheduler_Main_Memory_Unit		:	Scheduler_Main_Memory_64x
		GENERIC	MAP(
			MAIN_BASE_ADDRESS			=>	SING_MEMx_BASE_ADDRESS,
			DNoC_BASE_ADDRESS			=>	my_to_uint(X"00000000"),
			LINE_COUNT					=>	P_Main_MEMx_LINE_COUNT)
		PORT	MAP(
			--	MAIN PORT
			MAIN_PORT_clk				=>	MEM_MAIN_PORT_clk,
			MAIN_PORT_Dot_Rdy			=>	MEM_MAIN_PORT_Dot_Rdy,
			MAIN_PORT_SEL_This			=>	MEM_MAIN_PORT_SEL_This,
			MAIN_PORT_Address			=>	MEM_MAIN_PORT_Address,
			MAIN_PORT_Data_in			=>	MEM_MAIN_PORT_Data_in,
			MAIN_PORT_WEN				=>	MEM_MAIN_PORT_WEN,
			MAIN_PORT_OEN				=>	MEM_MAIN_PORT_OEN,
			MAIN_PORT_Data_out			=>	MEM_MAIN_PORT_Data_out,
			--	MAIN PORT
			DNoC_PORT_clk				=>	DNoC_PORT_clk,
			DNoC_PORT_Dot_Rdy			=>	DNoC_PORT_Dot_Rdy,
			DNoC_PORT_SEL_This			=>	DNoC_PORT_SEL_This,
			DNoC_PORT_Address			=>	DNoC_PORT_Address,
			DNoC_PORT_Data_in			=>	DNoC_PORT_Data_in,
			DNoC_PORT_WEN				=>	DNoC_PORT_WEN,
			DNoC_PORT_OEN				=>	DNoC_PORT_OEN,
			DNoC_PORT_Data_out			=>	DNoC_PORT_Data_out,
			--	uProcessor PORT
			uPROC_PORT_clk				=>	uPROC_PORT_clk,
			uPROC_PORT_rst				=>	uPROC_PORT_rst,
			uPROC_PORT_rd_i				=>	uPROC_PORT_rd_o,
			uPROC_PORT_flush_i			=>	uPROC_PORT_flush_o,
			uPROC_PORT_invalidate_i		=>	uPROC_PORT_invalidate_o,
			uPROC_PORT_valid_o			=>	uPROC_PORT_valid_i,
			uPROC_PORT_error_o			=>	uPROC_PORT_error_i,
			uPROC_PORT_accept_o			=>	uPROC_PORT_accept_i,
			uPROC_PORT_Address			=>	uPROC_PORT_Address_o,
			uPROC_PORT_Data_out			=>	uPROC_PORT_Data_out_i);
	END GENERATE;
	--------------------------------------------------------------------------
	SEMI_SERIALIZER_GEN_ROW				:	FOR	r	IN	3	DOWNTO	0							GENERATE
		SEMI_SERIALIZER_GEN_COL			:	FOR	c	IN	3	DOWNTO	0							GENERATE

			-- Generating the raw    semi mem interface
			SEMI_MEM_IF_GEN_Raw			:	IF P_SEMI_MEM_IF_in_use = P_SEMI_MEM_IF_USE_Raw		GENERATE
				semi_ser				:	Semi_serializer
				GENERIC	MAP(
					BASE_ADDRESS		=>	1,
					ENDx_ADDRESS		=>	1,
					handler_id			=>	4*r+c)
				PORT	MAP(
					clk					=>	clk,
					rst					=>	rst,
					--	To Vault Controller 
					--	OCM	Memory	(to out of chip memory controller)
					------	Out Gate	to Memory Controller Unit
					OGM_2VCU_req		=>	OGM_2VCU_req			(r,c),
					OGM_2VCU_grant		=>	OGM_2VCU_grant			(r,c),
					OGM_2VCU_done		=>	OGM_2VCU_done			(r,c),
					OGM_2VCU_wait		=>	OGM_2VCU_wait			(r,c),
					OGM_2VCU_read		=>	OGM_2VCU_read			(r,c),
					OGM_2VCU_write		=>	OGM_2VCU_write			(r,c),
					OGM_2VCU_Add		=>	OGM_2VCU_Add			(r,c),
					OGM_2VCU_Cnt		=>	OGM_2VCU_Cnt			(r,c),
					OGM_2VCU_MD_in_0	=>	OGM_2VCU_MD_in_0		(r,c),
					OGM_2VCU_MD_in_1	=>	OGM_2VCU_MD_in_1		(r,c),
					OGM_2VCU_MD_in_2	=>	OGM_2VCU_MD_in_2		(r,c),
					OGM_2VCU_MD_in_3	=>	OGM_2VCU_MD_in_3		(r,c),
					OGM_2VCU_MD_in_4	=>	OGM_2VCU_MD_in_4		(r,c),
					OGM_2VCU_MD_in_5	=>	OGM_2VCU_MD_in_5		(r,c),
					OGM_2VCU_MD_in_6	=>	OGM_2VCU_MD_in_6		(r,c),
					OGM_2VCU_MD_in_7	=>	OGM_2VCU_MD_in_7		(r,c),
					OGM_2VCU_MD_in_rdy	=>	OGM_2VCU_MD_in_rdy		(r,c),
					OGM_2VCU_MD_out_0	=>	OGM_2VCU_MD_out_0		(r,c),
					OGM_2VCU_MD_out_1	=>	OGM_2VCU_MD_out_1		(r,c),
					OGM_2VCU_MD_out_2	=>	OGM_2VCU_MD_out_2		(r,c),
					OGM_2VCU_MD_out_3	=>	OGM_2VCU_MD_out_3		(r,c),
					OGM_2VCU_MD_out_4	=>	OGM_2VCU_MD_out_4		(r,c),
					OGM_2VCU_MD_out_5	=>	OGM_2VCU_MD_out_5		(r,c),
					OGM_2VCU_MD_out_6	=>	OGM_2VCU_MD_out_6		(r,c),
					OGM_2VCU_MD_out_7	=>	OGM_2VCU_MD_out_7		(r,c),
					OGM_2VCU_MD_out_rdy	=>	OGM_2VCU_MD_out_rdy		(r,c));
			END GENERATE;
			
			-- Generating the CasHMC semi mem interface
			SEMI_MEM_IF_GEN_CasHMC		:	IF P_SEMI_MEM_IF_in_use = P_SEMI_MEM_IF_USE_CasHMC	GENERATE
				semi_ser_CasHMC			:	Semi_serializer_CasHMC
				GENERIC	MAP(
					BASE_ADDRESS		=>	1,
					ENDx_ADDRESS		=>	1,
					handler_id			=>	4*r+c)
				PORT	MAP(
					clk					=>	clk,
					rst					=>	rst,
					--	To Vault Controller 
					--	OCM	Memory	(to out of chip memory controller)
					------	Out Gate	to Memory Controller Unit
					OGM_2VCU_req		=>	OGM_2VCU_req			(r,c),
					OGM_2VCU_grant		=>	OGM_2VCU_grant			(r,c),
					OGM_2VCU_done		=>	OGM_2VCU_done			(r,c),
					OGM_2VCU_wait		=>	OGM_2VCU_wait			(r,c),
					OGM_2VCU_read		=>	OGM_2VCU_read			(r,c),
					OGM_2VCU_write		=>	OGM_2VCU_write			(r,c),
					OGM_2VCU_Add		=>	OGM_2VCU_Add			(r,c),
					OGM_2VCU_Cnt		=>	OGM_2VCU_Cnt			(r,c),
					OGM_2VCU_MD_in_0	=>	OGM_2VCU_MD_in_0		(r,c),
					OGM_2VCU_MD_in_1	=>	OGM_2VCU_MD_in_1		(r,c),
					OGM_2VCU_MD_in_2	=>	OGM_2VCU_MD_in_2		(r,c),
					OGM_2VCU_MD_in_3	=>	OGM_2VCU_MD_in_3		(r,c),
					OGM_2VCU_MD_in_4	=>	OGM_2VCU_MD_in_4		(r,c),
					OGM_2VCU_MD_in_5	=>	OGM_2VCU_MD_in_5		(r,c),
					OGM_2VCU_MD_in_6	=>	OGM_2VCU_MD_in_6		(r,c),
					OGM_2VCU_MD_in_7	=>	OGM_2VCU_MD_in_7		(r,c),
					OGM_2VCU_MD_in_rdy	=>	OGM_2VCU_MD_in_rdy		(r,c),
					OGM_2VCU_MD_out_0	=>	OGM_2VCU_MD_out_0		(r,c),
					OGM_2VCU_MD_out_1	=>	OGM_2VCU_MD_out_1		(r,c),
					OGM_2VCU_MD_out_2	=>	OGM_2VCU_MD_out_2		(r,c),
					OGM_2VCU_MD_out_3	=>	OGM_2VCU_MD_out_3		(r,c),
					OGM_2VCU_MD_out_4	=>	OGM_2VCU_MD_out_4		(r,c),
					OGM_2VCU_MD_out_5	=>	OGM_2VCU_MD_out_5		(r,c),
					OGM_2VCU_MD_out_6	=>	OGM_2VCU_MD_out_6		(r,c),
					OGM_2VCU_MD_out_7	=>	OGM_2VCU_MD_out_7		(r,c),
					OGM_2VCU_MD_out_rdy	=>	OGM_2VCU_MD_out_rdy		(r,c));
				-------------------------------------------------------------------------
				HMC_Clock				:	CasHMC_Clocking
				PORT	MAP(
					clk					=>	clk);
			END GENERATE;

		END GENERATE;
	END GENERATE;
	--------------------------------------------------------------------------
	PROCESS
	BEGIN
		clk	<=	'0';
		WAIT FOR clk_per/2;
		clk	<=	'1';
		WAIT FOR clk_per/2;
	END PROCESS;
	--------------------------------------------------------------------------
	PROCESS
	BEGIN
		rst					<=	'1';
		WAIT FOR 5 * clk_per;
		rst					<=	'0';
		WAIT;
	END PROCESS;
	--------------------------------------------------------------------------
	PROCESS
	BEGIN
		RUN_SYS_ALLOW		<=	'0';
		WAIT FOR 10 * clk_per;
		RUN_SYS_ALLOW		<=	'1';
		WAIT;
	END PROCESS;
	--------------------------------------------------------------------------
	DNoC_PORT_clk			<=	clk;	--:	IN	std_logic;
	DNoC_PORT_WEN			<=	'0';
	DNoC_PORT_OEN			<=	'0';
	DNoC_PORT_Address		<=	(OTHERS	=>	'0');
	DNoC_PORT_Data_in		<=	(OTHERS	=>	'0');
	--------------------------------------------------------------------------
	PROCESS
	BEGIN
		INT_REQ_SYS_PC		<=	'0';
		WAIT FOR 20 US;
		INT_REQ_SYS_PC		<=	'1';
		WAIT ON	 INT_ACK_SYS_PC;
		WAIT FOR clk_per;
		INT_REQ_SYS_PC		<=	'0';
		WAIT;
	END PROCESS;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	heartbeat_proc : process
	begin
		loop
			wait for 100 us;
			report "HEARTBEAT: t = " & time'image(now);
		end loop;
	end process;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
END Behavioral;
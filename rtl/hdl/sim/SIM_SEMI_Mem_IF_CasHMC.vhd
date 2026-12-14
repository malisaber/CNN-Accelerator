library IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.my_pack_v2.ALL;
USE IEEE.math_real.ALL;

entity SIM_SEMI_Mem_IF_CasHMC is 
end SIM_SEMI_Mem_IF_CasHMC;
 
architecture Behavioral of SIM_SEMI_Mem_IF_CasHMC is
	--------------------------------------------------------------------------
	--		CONSTANTs
	--------------------------------------------------------------------------
	CONSTANT	clk_per					:	TIME	:=	10 NS;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	--	COMPONENTS
	--------------------------------------------------------------------------
	COMPONENT	semi_mem_if_cashmc
	GENERIC(
		handler_id						:	INTEGER	:=	0;
		C_PHY_ADD_SIZE					:	INTEGER	:=	32;
		C_PHY_CNT_SIZE					:	INTEGER	:=	8;
		C_WORD_SIZE						:	INTEGER	:=	32);
	PORT(
		clk								:	IN	std_logic;
		rst								:	IN	std_logic;
						
		BUS_CS							:	IN	std_logic;
		BUS_done						:	OUT	std_logic;
		BUS_wait						:	OUT	std_logic;
		BUS_read						:	IN	std_logic;
		BUS_write						:	IN	std_logic;
		BUS_Add							:	IN	std_logic_vector(C_Phy_Add_size-1	DOWNTO 0);
		BUS_Cnt							:	IN	std_logic_vector(C_Phy_Cnt_size-1	DOWNTO 0);
		BUS_SD_out_0					:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_out_1					:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_out_2					:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_out_3					:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_out_4					:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_out_5					:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_out_6					:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_out_7					:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_out_rdy					:	OUT	std_logic;
		BUS_SD_in_0						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_in_1						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_in_2						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_in_3						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_in_4						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_in_5						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_in_6						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_in_7						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		BUS_SD_in_rdy					:	IN	std_logic;
						
		MEM_READ_OP						:	OUT	std_logic;
		MEM_WRITE_OP					:	OUT	std_logic;
		MEM_Add							:	OUT	std_logic_vector(C_Phy_Add_size-1	DOWNTO 0);
		MEM_wen							:	OUT	std_logic;
		MEM_Din_0						:	IN	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Din_1						:	IN	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Din_2						:	IN	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Din_3						:	IN	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Din_4						:	IN	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Din_5						:	IN	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Din_6						:	IN	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Din_7						:	IN	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Dout_0						:	OUT	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Dout_1						:	OUT	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Dout_2						:	OUT	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Dout_3						:	OUT	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Dout_4						:	OUT	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Dout_5						:	OUT	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Dout_6						:	OUT	std_logic_vector(C_word_size-1 DOWNTO 0);
		MEM_Dout_7						:	OUT	std_logic_vector(C_word_size-1 DOWNTO 0);
		dummy							:	OUT	std_logic_vector(2			   DOWNTO 0);
		out_Maxs						:	OUT	std_logic_vector(C_Phy_Add_size-1	DOWNTO 0);
		out_cntr						:	OUT	std_logic_vector(C_Phy_Add_size-1	DOWNTO 0);
		out_eq							:	OUT	std_logic;
		out_eq_RD128					:	OUT	std_logic);
	END	COMPONENT;
	--------------------------------------------------------------------------
	COMPONENT	CasHMC_Clocking
	PORT(
		clk								:	IN	std_logic);
	END	COMPONENT;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	--	SIGNALs
	--------------------------------------------------------------------------
	SIGNAL	clk								:	std_logic;
	SIGNAL	rst								:	std_logic;
	SIGNAL	BUS_CS							:	std_logic;
	SIGNAL	BUS_done						:	std_logic;
	SIGNAL	BUS_wait						:	std_logic;
	SIGNAL	BUS_read						:	std_logic;
	SIGNAL	BUS_write						:	std_logic;
	SIGNAL	BUS_Add							:	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
	SIGNAL	BUS_Cnt							:	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
	SIGNAL	BUS_SD_out_0					:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_out_1					:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_out_2					:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_out_3					:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_out_4					:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_out_5					:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_out_6					:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_out_7					:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_out_rdy					:	std_logic;
	SIGNAL	BUS_SD_in_0						:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_in_1						:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_in_2						:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_in_3						:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_in_4						:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_in_5						:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_in_6						:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_in_7						:	std_logic_vector(P_word_size-1		DOWNTO 0);
	SIGNAL	BUS_SD_in_rdy					:	std_logic;
	SIGNAL	MEM_READ_OP						:	std_logic;
	SIGNAL	MEM_WRITE_OP					:	std_logic;
	SIGNAL	MEM_Add							:	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
	SIGNAL	MEM_wen							:	std_logic;
	SIGNAL	MEM_Din_0						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Din_1						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Din_2						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Din_3						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Din_4						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Din_5						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Din_6						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Din_7						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Dout_0						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Dout_1						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Dout_2						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Dout_3						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Dout_4						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Dout_5						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Dout_6						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	MEM_Dout_7						:	std_logic_vector(P_word_size-1 DOWNTO 0);
	SIGNAL	dummy							:	std_logic_vector(2			   DOWNTO 0);
	SIGNAL	out_Maxs						:	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
	SIGNAL	out_cntr						:	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
	SIGNAL	out_eq							:	std_logic;
	SIGNAL	out_eq_RD128					:	std_logic;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
begin
	--------------------------------------------------------------------------
	--	INSTANCEs
	--------------------------------------------------------------------------
	mem_if_CasHMC						:	semi_mem_if_cashmc
	GENERIC	MAP(
		handler_id						=>	0,
		C_PHY_ADD_SIZE					=>	P_PHY_ADD_SIZE,
		C_PHY_CNT_SIZE					=>	P_PHY_CNT_SIZE,
		C_WORD_SIZE						=>	P_MEMH_word_size)
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	BUS	
		BUS_CS							=>	BUS_CS			,
		BUS_done						=>	BUS_done		,
		BUS_wait						=>	BUS_wait		,
		BUS_read						=>	BUS_read		,
		BUS_write						=>	BUS_write		,
		BUS_Add							=>	BUS_Add			,
		BUS_Cnt							=>	BUS_Cnt			,
		BUS_SD_out_0					=>	BUS_SD_out_0	,
		BUS_SD_out_1					=>	BUS_SD_out_1	,
		BUS_SD_out_2					=>	BUS_SD_out_2	,
		BUS_SD_out_3					=>	BUS_SD_out_3	,
		BUS_SD_out_4					=>	BUS_SD_out_4	,
		BUS_SD_out_5					=>	BUS_SD_out_5	,
		BUS_SD_out_6					=>	BUS_SD_out_6	,
		BUS_SD_out_7					=>	BUS_SD_out_7	,
		BUS_SD_out_rdy					=>	BUS_SD_out_rdy	,
		BUS_SD_in_0						=>	BUS_SD_in_0		,
		BUS_SD_in_1						=>	BUS_SD_in_1		,
		BUS_SD_in_2						=>	BUS_SD_in_2		,
		BUS_SD_in_3						=>	BUS_SD_in_3		,
		BUS_SD_in_4						=>	BUS_SD_in_4		,
		BUS_SD_in_5						=>	BUS_SD_in_5		,
		BUS_SD_in_6						=>	BUS_SD_in_6		,
		BUS_SD_in_7						=>	BUS_SD_in_7		,
		BUS_SD_in_rdy					=>	BUS_SD_in_rdy	,
		--	MEM
		MEM_READ_OP						=>	MEM_READ_OP		,
		MEM_WRITE_OP					=>	MEM_WRITE_OP	,
		MEM_Add							=>	MEM_Add			,
		MEM_wen							=>	MEM_wen			,
		MEM_Din_0						=>	MEM_Din_0		,
		MEM_Din_1						=>	MEM_Din_1		,
		MEM_Din_2						=>	MEM_Din_2		,
		MEM_Din_3						=>	MEM_Din_3		,
		MEM_Din_4						=>	MEM_Din_4		,
		MEM_Din_5						=>	MEM_Din_5		,
		MEM_Din_6						=>	MEM_Din_6		,
		MEM_Din_7						=>	MEM_Din_7		,
		MEM_Dout_0						=>	MEM_Dout_0		,
		MEM_Dout_1						=>	MEM_Dout_1		,
		MEM_Dout_2						=>	MEM_Dout_2		,
		MEM_Dout_3						=>	MEM_Dout_3		,
		MEM_Dout_4						=>	MEM_Dout_4		,
		MEM_Dout_5						=>	MEM_Dout_5		,
		MEM_Dout_6						=>	MEM_Dout_6		,
		MEM_Dout_7						=>	MEM_Dout_7		,
		dummy							=>	dummy			,
		out_Maxs						=>	out_Maxs		,
		out_cntr						=>	out_cntr		,
		out_eq							=>	out_eq			,
		out_eq_RD128					=>	out_eq_RD128);
	--------------------------------------------------------------------------
	clocking							:	CasHMC_Clocking
	PORT	MAP(
		clk								=>	clk);
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	-- SIGNALING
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
	BUS_Cnt							<=	X"0FF";
	BUS_SD_in_0						<=	X"0001";
	BUS_SD_in_1						<=	X"0002";
	BUS_SD_in_2						<=	X"0003";
	BUS_SD_in_3						<=	X"0004";
	BUS_SD_in_4						<=	X"0005";
	BUS_SD_in_5						<=	X"0006";
	BUS_SD_in_6						<=	X"0007";
	BUS_SD_in_7						<=	X"0008";
	MEM_Din_0						<=	X"0010";
	MEM_Din_1						<=	X"0020";
	MEM_Din_2						<=	X"0030";
	MEM_Din_3						<=	X"0040";
	MEM_Din_4						<=	X"0050";
	MEM_Din_5						<=	X"0060";
	MEM_Din_6						<=	X"0070";
	MEM_Din_7						<=	X"0080";
	--------------------------------------------------------------------------
	PROCESS
	BEGIN
		BUS_CS						<=	'0';
		BUS_read					<=	'0';
		BUS_write					<=	'0';
	BUS_SD_in_rdy					<=	'0';
		BUS_Add						<=	X"00000000";
		WAIT FOR 10 * clk_per;

		BUS_CS						<=	'1';
		BUS_read					<=	'1';
		BUS_write					<=	'0';
		BUS_Add						<=	X"00010000";
		WAIT FOR 10 * clk_per;
		WAIT ON BUS_done;
		BUS_CS						<=	'0';
		WAIT FOR 100 * clk_per;

		
		BUS_CS						<=	'1';
		BUS_read					<=	'0';
		BUS_write					<=	'1';
		BUS_Add						<=	X"00020000";
		WAIT ON BUS_wait;
		BUS_SD_in_rdy				<=	'1';
		WAIT FOR 32 * clk_per;
		BUS_SD_in_rdy				<=	'0';
		WAIT ON BUS_done;
		BUS_CS						<=	'0';
		WAIT FOR 100 * clk_per;


		
		
		
		WAIT;
	END PROCESS;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
end Behavioral;


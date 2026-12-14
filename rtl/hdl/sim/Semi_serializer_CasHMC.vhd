library IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.my_pack_v2.ALL;
USE IEEE.math_real.ALL;

entity Semi_serializer_CasHMC is 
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
end Semi_serializer_CasHMC;
 
architecture Behavioral of Semi_serializer_CasHMC is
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
		MEM_Din_0						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Din_1						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Din_2						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Din_3						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Din_4						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Din_5						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Din_6						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Din_7						:	IN	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Dout_0						:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Dout_1						:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Dout_2						:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Dout_3						:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Dout_4						:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Dout_5						:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Dout_6						:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		MEM_Dout_7						:	OUT	std_logic_vector(C_word_size-1		DOWNTO 0);
		dummy							:	OUT	std_logic_vector(2			  		DOWNTO 0);
		out_Maxs						:	OUT	std_logic_vector(C_Phy_Add_size-1	DOWNTO 0);
		out_cntr						:	OUT	std_logic_vector(C_Phy_Add_size-1	DOWNTO 0);
		out_eq							:	OUT	std_logic;
		out_eq_RD128					:	OUT	std_logic);
	END	COMPONENT;
	--------------------------------------------------------------------------
	COMPONENT	FILE_IO_Handler	
	GENERIC(
		per_file_width					:	INTEGER	:=	10;
		handler_id						:	INTEGER	:=	0);
	PORT(
		clk								:	IN	std_logic;
		cs								:	IN	std_logic;
		MEM_READ_OP						:	IN	std_logic;
		MEM_WRITE_OP					:	IN	std_logic;
		MEM_Add							:	IN	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		MEM_wen							:	IN	std_logic;
		MEM_Din_0						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Din_1						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Din_2						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Din_3						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Din_4						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Din_5						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Din_6						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Din_7						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Dout_0						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Dout_1						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Dout_2						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Dout_3						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Dout_4						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Dout_5						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Dout_6						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MEM_Dout_7						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0));
	END	COMPONENT;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	--	SIGNALs
	--------------------------------------------------------------------------
	SIGNAL	MEM_READ_OP					:	std_logic;
	SIGNAL	MEM_WRITE_OP				:	std_logic;
	SIGNAL	MEM_Add						:	std_logic_vector(P_Phy_Add_size-1		DOWNTO 0);
	SIGNAL	MEM_wen						:	std_logic;
	SIGNAL	MEM_Din_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Din_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Din_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Din_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Din_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Din_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Din_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Din_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Dout_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Dout_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Dout_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Dout_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Dout_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Dout_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Dout_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	MEM_Dout_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_temp_0		:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_temp_1		:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_temp_2		:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_temp_3		:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_temp_4		:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_temp_5		:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_temp_6		:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_temp_7		:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OGM_2VCU_MD_out_rdy_tmp		:	std_logic;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
begin
	--------------------------------------------------------------------------
	--	INSTANCEs
	--------------------------------------------------------------------------
	mem_if_CasHMC						:	semi_mem_if_cashmc
	GENERIC	MAP(
		handler_id						=>	handler_id,
		C_PHY_ADD_SIZE					=>	P_PHY_ADD_SIZE,
		C_PHY_CNT_SIZE					=>	P_PHY_CNT_SIZE,
		C_WORD_SIZE						=>	P_MEMH_word_size)
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	BUS	
		BUS_CS							=>	OGM_2VCU_req,
		BUS_done						=>	OGM_2VCU_done,
		BUS_wait						=>	OGM_2VCU_wait,
		BUS_read						=>	OGM_2VCU_read,
		BUS_write						=>	OGM_2VCU_write,
		BUS_Add							=>	OGM_2VCU_Add,
		BUS_Cnt							=>	OGM_2VCU_Cnt,
		BUS_SD_out_0					=>	OGM_2VCU_MD_out_temp_0,
		BUS_SD_out_1					=>	OGM_2VCU_MD_out_temp_1,
		BUS_SD_out_2					=>	OGM_2VCU_MD_out_temp_2,
		BUS_SD_out_3					=>	OGM_2VCU_MD_out_temp_3,
		BUS_SD_out_4					=>	OGM_2VCU_MD_out_temp_4,
		BUS_SD_out_5					=>	OGM_2VCU_MD_out_temp_5,
		BUS_SD_out_6					=>	OGM_2VCU_MD_out_temp_6,
		BUS_SD_out_7					=>	OGM_2VCU_MD_out_temp_7,
		BUS_SD_out_rdy					=>	OGM_2VCU_MD_out_rdy_tmp,
		BUS_SD_in_0						=>	OGM_2VCU_MD_in_0,
		BUS_SD_in_1						=>	OGM_2VCU_MD_in_1,
		BUS_SD_in_2						=>	OGM_2VCU_MD_in_2,
		BUS_SD_in_3						=>	OGM_2VCU_MD_in_3,
		BUS_SD_in_4						=>	OGM_2VCU_MD_in_4,
		BUS_SD_in_5						=>	OGM_2VCU_MD_in_5,
		BUS_SD_in_6						=>	OGM_2VCU_MD_in_6,
		BUS_SD_in_7						=>	OGM_2VCU_MD_in_7,
		BUS_SD_in_rdy					=>	OGM_2VCU_MD_in_rdy,
		--	MEM
		MEM_READ_OP						=>	MEM_READ_OP,
		MEM_WRITE_OP					=>	MEM_WRITE_OP,
		MEM_Add							=>	MEM_Add,
		MEM_wen							=>	MEM_wen,
		MEM_Din_0						=>	MEM_Dout_0,
		MEM_Din_1						=>	MEM_Dout_1,
		MEM_Din_2						=>	MEM_Dout_2,
		MEM_Din_3						=>	MEM_Dout_3,
		MEM_Din_4						=>	MEM_Dout_4,
		MEM_Din_5						=>	MEM_Dout_5,
		MEM_Din_6						=>	MEM_Dout_6,
		MEM_Din_7						=>	MEM_Dout_7,
		MEM_Dout_0						=>	MEM_Din_0,
		MEM_Dout_1						=>	MEM_Din_1,
		MEM_Dout_2						=>	MEM_Din_2,
		MEM_Dout_3						=>	MEM_Din_3,
		MEM_Dout_4						=>	MEM_Din_4,
		MEM_Dout_5						=>	MEM_Din_5,
		MEM_Dout_6						=>	MEM_Din_6,
		MEM_Dout_7						=>	MEM_Din_7,
		dummy							=>	OPEN,
		out_Maxs						=>	OPEN,
		out_cntr						=>	OPEN,
		out_eq							=>	OPEN,
		out_eq_RD128					=>	OPEN);
	--------------------------------------------------------------------------
	FILE_HANDLER						:	FILE_IO_Handler
	GENERIC	MAP(
		per_file_width					=>	8,
		handler_id						=>	handler_id)
	PORT	MAP(
		clk								=>	clk,
		cs								=>	OGM_2VCU_req,
		MEM_READ_OP						=>	MEM_READ_OP,
		MEM_WRITE_OP					=>	MEM_WRITE_OP,
		MEM_Add							=>	MEM_Add,
		MEM_wen							=>	MEM_wen,
		MEM_Din_0						=>	MEM_Din_0,
		MEM_Din_1						=>	MEM_Din_1,
		MEM_Din_2						=>	MEM_Din_2,
		MEM_Din_3						=>	MEM_Din_3,
		MEM_Din_4						=>	MEM_Din_4,
		MEM_Din_5						=>	MEM_Din_5,
		MEM_Din_6						=>	MEM_Din_6,
		MEM_Din_7						=>	MEM_Din_7,
		MEM_Dout_0						=>	MEM_Dout_0,
		MEM_Dout_1						=>	MEM_Dout_1,
		MEM_Dout_2						=>	MEM_Dout_2,
		MEM_Dout_3						=>	MEM_Dout_3,
		MEM_Dout_4						=>	MEM_Dout_4,
		MEM_Dout_5						=>	MEM_Dout_5,
		MEM_Dout_6						=>	MEM_Dout_6,
		MEM_Dout_7						=>	MEM_Dout_7);
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	OGM_2VCU_grant						<=	OGM_2VCU_req;
	--------------------------------------------------------------------------
	OGM_2VCU_MD_out_0					<=	OGM_2VCU_MD_out_temp_0;
	OGM_2VCU_MD_out_1					<=	OGM_2VCU_MD_out_temp_1;
	OGM_2VCU_MD_out_2					<=	OGM_2VCU_MD_out_temp_2;
	OGM_2VCU_MD_out_3					<=	OGM_2VCU_MD_out_temp_3;
	OGM_2VCU_MD_out_4					<=	OGM_2VCU_MD_out_temp_4;
	OGM_2VCU_MD_out_5					<=	OGM_2VCU_MD_out_temp_5;
	OGM_2VCU_MD_out_6					<=	OGM_2VCU_MD_out_temp_6;
	OGM_2VCU_MD_out_7					<=	OGM_2VCU_MD_out_temp_7;
	OGM_2VCU_MD_out_rdy					<=	OGM_2VCU_MD_out_rdy_tmp;
	--------------------------------------------------------------------------
end Behavioral;


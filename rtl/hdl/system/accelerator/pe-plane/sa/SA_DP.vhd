library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.my_pack_v2.ALL;

entity SA_DP is
	PORT(
		clk_w							:	IN	std_logic;
		rst_w							:	IN	std_logic;
		
		
		--	Config
		CNF_MAX_Kern					:	IN	std_logic_vector(P_kernel_size-1		DOWNTO 0);
		CNF_MAX_Colm					:	IN	std_logic_vector(P_column_size-1		DOWNTO 0);
		CNF_MAX_mode					:	IN	std_logic;
		
		
		--	TOP Level	(scheduler)
		TOP_Bias_val					:	IN	std_logic_vector(P_word_size-1			DOWNTO 0);
		TOP_Bias_Add					:	IN	std_logic_vector(P_kernel_size-1		DOWNTO 0);
		TOP_Addresses					:	IN	std_logic_vector(P_USA_Add_size-1		DOWNTO 0);
		TOP_Target_add					:	IN	std_logic_vector(0						DOWNTO 0);
		TOP_Base_Wen					:	IN	std_logic;
		TOP_Count_Wen					:	IN	std_logic;
		TOP_IntVal_Wen					:	IN	std_logic;
		TOP_Bias_Wen					:	IN	std_logic;
		
		
		--	TO LMN
		LMN_add							:	OUT	std_logic_vector(P_USA_Add_size-1		DOWNTO 0);
		LMN_cnt							:	OUT	std_logic_vector(P_USA_Cnt_size-1		DOWNTO 0);
		LMN_data_in_0					:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_in_1					:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_in_2					:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_in_3					:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_in_4					:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_in_5					:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_in_6					:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_in_7					:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_rdy					:	IN	std_logic;
		LMN_data_out_0					:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_out_1					:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_out_2					:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_out_3					:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_out_4					:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_out_5					:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_out_6					:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		LMN_data_out_7					:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		
		
		--	Output Buffer
		------	Data, Address
		OBM_DATA_0						:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		OBM_DATA_1						:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		OBM_DATA_2						:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		OBM_DATA_3						:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		OBM_DATA_4						:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		OBM_DATA_5						:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		OBM_DATA_6						:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		OBM_DATA_7						:	IN	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
		OBM_ADD							:	OUT	std_logic_vector(P_OFM_Add_size-1		DOWNTO 0);
		
		
		
		
		--	Controller 
		------	input
		CNU_init						:	IN	std_logic;
		CNU_Kern_inc					:	IN	std_logic;
		CNU_Colm_inc					:	IN	std_logic;
		CNU_MEM_en						:	IN	std_logic;
		CNU_OFM_en						:	IN	std_logic;
		CNU_BIS_en						:	IN	std_logic;
		CNU_Stat_Wen					:	IN	std_logic;
		CNU_ACT_en						:	IN	std_logic;
		CNU_LSbar						:	IN	std_logic;
		CNU_Load_UA_en					:	IN	std_logic;
		CNU_Stor_UA_en					:	IN	std_logic;
		
		------	Output
		CNU_Kern_eq						:	OUT	std_logic;
		CNU_Colm_eq						:	OUT	std_logic);
end SA_DP;

architecture Behavioral of SA_DP is
	------------------------------------------------------------------------
	--	Components 
	------------------------------------------------------------------------
	COMPONENT	LMN_memory_8_32X16_2_P 
	PORT(
		clk								:	IN	std_logic;
		MEM_1_Add						:	IN	std_logic_vector(7		DOWNTO 0);
		MEM_1_wen						:	IN	std_logic;
		MEM_1_Dout_0					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_1					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_2					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_3					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_4					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_5					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_6					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_7					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_0						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_1						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_2						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_3						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_4						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_5						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_6						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_7						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Add						:	IN	std_logic_vector(7		DOWNTO 0);
		MEM_2_wen						:	IN	std_logic;
		MEM_2_Dout_0					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_1					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_2					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_3					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_4					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_5					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_6					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_7					:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_0						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_1						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_2						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_3						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_4						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_5						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_6						:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_7						:	IN	std_logic_vector(15		DOWNTO 0));
	END COMPONENT;
	------------------------------------------------------------------------
	COMPONENT	MOP_ACC
	GENERIC(
		word_size						:	INTEGER		:=	16);
	PORT(
		OP_1							:	IN	std_logic_vector(word_size-1		DOWNTO 0);
		OP_2							:	IN	std_logic_vector(word_size-1		DOWNTO 0);
		OP_3							:	IN	std_logic_vector(word_size-1		DOWNTO 0);
		mode							:	IN	std_logic;
		OP_out							:	OUT	std_logic_vector(word_size-1		DOWNTO 0));
	END	COMPONENT;
	------------------------------------------------------------------------
	COMPONENT	Activation
	GENERIC(
		size							:	INTEGER		:=	P_word_size);
	PORT(
		enable							:	IN	std_logic;
		mode							:	IN	std_logic;
		Din								:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		Dout							:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0));
	END COMPONENT;
	------------------------------------------------------------------------
	COMPONENT	SA_Add_gen
	PORT(
		clk								:	IN	std_logic;
		rst								:	IN	std_logic;
		ini								:	IN	std_logic;
		Kern_Max						:	IN	std_logic_vector(3					DOWNTO 0);
		Kern_inc						:	IN	std_logic;
		Kern_val						:	OUT	std_logic_vector(3					DOWNTO 0);
		Kern_eq							:	OUT	std_logic;
		Colm_Max						:	IN	std_logic_vector(3					DOWNTO 0);
		Colm_inc						:	IN	std_logic;
		Colm_val						:	OUT	std_logic_vector(3					DOWNTO 0);
		Colm_eq							:	OUT	std_logic);
	END COMPONENT;
	------------------------------------------------------------------------
	COMPONENT	Bias_buffer
	PORT(
		clk								:	IN	std_logic;
		wen								:	IN	std_logic;
		write_add						:	IN	std_logic_vector(3					DOWNTO	0);
		wide_R_addr						:	IN	std_logic_vector(3					DOWNTO	0);
		data_in							:	IN	std_logic_vector(15					DOWNTO	0);
		wide_R_data_0					:	OUT	std_logic_vector(15					DOWNTO	0);
		wide_R_data_1					:	OUT	std_logic_vector(15					DOWNTO	0);
		wide_R_data_2					:	OUT	std_logic_vector(15					DOWNTO	0);
		wide_R_data_3					:	OUT	std_logic_vector(15					DOWNTO	0);
		wide_R_data_4					:	OUT	std_logic_vector(15					DOWNTO	0);
		wide_R_data_5					:	OUT	std_logic_vector(15					DOWNTO	0);
		wide_R_data_6					:	OUT	std_logic_vector(15					DOWNTO	0);
		wide_R_data_7					:	OUT	std_logic_vector(15					DOWNTO	0));
	END	COMPONENT;
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	--	Constants
	------------------------------------------------------------------------
	CONSTANT	All_0s					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0) := (OTHERS => '0');
	------------------------------------------------------------------------
	--	Signals
	------------------------------------------------------------------------
	SIGNAL	Kern_val					:	std_logic_vector(P_kernel_size-1		DOWNTO 0);
	SIGNAL	Colm_val					:	std_logic_vector(P_column_size-1		DOWNTO 0);
	SIGNAL	Srce_add					:	std_logic_vector(P_USA_Add_size-1		DOWNTO 0);
	SIGNAL	Srce_cnt					:	std_logic_vector(P_USA_Cnt_size-1		DOWNTO 0);
	SIGNAL	Srce_Ivl					:	std_logic_vector(P_USA_Add_size-1		DOWNTO 0);
	SIGNAL	dest_add					:	std_logic_vector(P_USA_Add_size-1		DOWNTO 0);
	SIGNAL	dest_cnt					:	std_logic_vector(P_USA_Cnt_size-1		DOWNTO 0);
	SIGNAL	dest_Ivl					:	std_logic_vector(P_USA_Add_size-1		DOWNTO 0);
	------------------------------------------------------------------------
	SIGNAL	Stat_ADD					:	std_logic_vector(7						DOWNTO 0);
	SIGNAL	Stat_ADD_R					:	std_logic_vector(7						DOWNTO 0);
	SIGNAL	Stat_ADD_R2					:	std_logic_vector(7						DOWNTO 0);
	------------------------------------------------------------------------
	SIGNAL	OP_MEM_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_MEM_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_MEM_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_MEM_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_MEM_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_MEM_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_MEM_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_MEM_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_OFM_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_OFM_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_OFM_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_OFM_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_OFM_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_OFM_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_OFM_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_OFM_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_BIS_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_BIS_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_BIS_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_BIS_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_BIS_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_BIS_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_BIS_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	OP_BIS_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	------------------------------------------------------------------------
	SIGNAL	ACC_OP1_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP1_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP1_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP1_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP1_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP1_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP1_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP1_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP2_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP2_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP2_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP2_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP2_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP2_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP2_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP2_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP3_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP3_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP3_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP3_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP3_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP3_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP3_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OP3_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_R_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_R_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_R_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_R_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_R_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_R_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_R_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACC_OUT_R_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	------------------------------------------------------------------------
	SIGNAL	ACT_out_0					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACT_out_1					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACT_out_2					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACT_out_3					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACT_out_4					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACT_out_5					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACT_out_6					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	SIGNAL	ACT_out_7					:	std_logic_vector(P_MEMH_word_size-1		DOWNTO 0);
	------------------------------------------------------------------------
	SIGNAL	Load_BAS					:	std_logic_vector(P_USA_Add_size-1		DOWNTO 0);
	SIGNAL	Load_CNT					:	std_logic_vector(P_USA_Cnt_size-1		DOWNTO 0);
	SIGNAL	Load_IVL					:	std_logic_vector(P_USA_Add_size-1		DOWNTO 0);
	SIGNAL	Stor_BAS					:	std_logic_vector(P_USA_Add_size-1		DOWNTO 0);
	SIGNAL	Stor_CNT					:	std_logic_vector(P_USA_Cnt_size-1		DOWNTO 0);
	SIGNAL	Stor_IVL					:	std_logic_vector(P_USA_Add_size-1		DOWNTO 0);
	------------------------------------------------------------------------
	SIGNAL	N_Colm_val					:	std_logic_vector(P_column_size-1		DOWNTO 0);
	------------------------------------------------------------------------
	------------------------------------------------------------------------
begin
	------------------------------------------------------------------------
	State_Memory						:	LMN_memory_8_32X16_2_P 
	PORT	MAP(
		clk								=>	clk_w,
		MEM_1_Add						=>	Stat_ADD,
		MEM_1_wen						=>	LMN_data_rdy,
		MEM_1_Dout_0					=>	OP_MEM_0,
		MEM_1_Dout_1					=>	OP_MEM_1,
		MEM_1_Dout_2					=>	OP_MEM_2,
		MEM_1_Dout_3					=>	OP_MEM_3,
		MEM_1_Dout_4					=>	OP_MEM_4,
		MEM_1_Dout_5					=>	OP_MEM_5,
		MEM_1_Dout_6					=>	OP_MEM_6,
		MEM_1_Dout_7					=>	OP_MEM_7,
		MEM_1_Din_0						=>	LMN_data_in_0,
		MEM_1_Din_1						=>	LMN_data_in_1,
		MEM_1_Din_2						=>	LMN_data_in_2,
		MEM_1_Din_3						=>	LMN_data_in_3,
		MEM_1_Din_4						=>	LMN_data_in_4,
		MEM_1_Din_5						=>	LMN_data_in_5,
		MEM_1_Din_6						=>	LMN_data_in_6,
		MEM_1_Din_7						=>	LMN_data_in_7,
		MEM_2_Add						=>	Stat_ADD_R2,
		MEM_2_wen						=>	CNU_Stat_Wen,
		MEM_2_Dout_0					=>	OPEN,
		MEM_2_Dout_1					=>	OPEN,
		MEM_2_Dout_2					=>	OPEN,
		MEM_2_Dout_3					=>	OPEN,
		MEM_2_Dout_4					=>	OPEN,
		MEM_2_Dout_5					=>	OPEN,
		MEM_2_Dout_6					=>	OPEN,
		MEM_2_Dout_7					=>	OPEN,
		MEM_2_Din_0						=>	ACC_OUT_R_0,
		MEM_2_Din_1						=>	ACC_OUT_R_1,
		MEM_2_Din_2						=>	ACC_OUT_R_2,
		MEM_2_Din_3						=>	ACC_OUT_R_3,
		MEM_2_Din_4						=>	ACC_OUT_R_4,
		MEM_2_Din_5						=>	ACC_OUT_R_5,
		MEM_2_Din_6						=>	ACC_OUT_R_6,
		MEM_2_Din_7						=>	ACC_OUT_R_7);
	------------------------------------------------------------------------
	Bias_Memory							:	Bias_buffer
	PORT	MAP(
		clk								=>	clk_w,
		wen								=>	TOP_Bias_Wen,
		write_add						=>	TOP_Bias_Add,
		wide_R_addr						=>	Kern_val,
		data_in							=>	TOP_Bias_val,
		wide_R_data_0					=>	OP_BIS_0,
		wide_R_data_1					=>	OP_BIS_1,
		wide_R_data_2					=>	OP_BIS_2,
		wide_R_data_3					=>	OP_BIS_3,
		wide_R_data_4					=>	OP_BIS_4,
		wide_R_data_5					=>	OP_BIS_5,
		wide_R_data_6					=>	OP_BIS_6,
		wide_R_data_7					=>	OP_BIS_7);
	------------------------------------------------------------------------
	--Bias_Memory						:	LMN_memory_2_P 
	--GENERIC	MAP(
	--	depth							=>	2**P_kernel_size,
	--	size							=>	P_MEMH_word_size)
	--PORT	MAP(
	--	clk								=>	clk_w,
	--	MEM_1_Add						=>	TOP_Bias_Add,
	--	MEM_1_wen						=>	TOP_Bias_Wen,
	--	MEM_1_Dout						=>	OPEN,
	--	MEM_1_Din						=>	TOP_Bias_val,
	--	MEM_2_Add						=>	Kern_val,
	--	MEM_2_wen						=>	'0',
	--	MEM_2_Dout						=>	OP_BIS,
	--	MEM_2_Din						=>	All_0s);
	------------------------------------------------------------------------
	add_gen								:	SA_Add_gen
	PORT	MAP(
		clk								=>	clk_w,
		rst								=>	rst_w,
		ini								=>	CNU_init,
		Kern_Max						=>	CNF_MAX_Kern,
		Kern_inc						=>	CNU_Kern_inc,
		Kern_val						=>	Kern_val,
		Kern_eq							=>	CNU_Kern_eq,
		Colm_Max						=>	N_Colm_val,
		Colm_inc						=>	CNU_Colm_inc,
		Colm_val						=>	Colm_val,
		Colm_eq							=>	CNU_Colm_eq);
	N_Colm_val							<=	"000" & CNF_MAX_Colm(3);
	Stat_ADD							<=	Kern_val & Colm_val(0) & "000";
	------------------------------------------------------------------------
	PROCESS(clk_w, rst_w)
	BEGIN
		IF rst_w = '1' THEN
			Stat_ADD_R					<=	(OTHERS => '0');
			Stat_ADD_R2					<=	(OTHERS => '0');
		ELSIF clk_w = '1' AND clk_w'EVENT THEN
			Stat_ADD_R					<=	Stat_ADD;
			Stat_ADD_R2					<=	Stat_ADD_R;
		END IF;
	END PROCESS;
	------------------------------------------------------------------------
	OP_OFM_0							<=	OBM_DATA_0;
	OP_OFM_1							<=	OBM_DATA_1;
	OP_OFM_2							<=	OBM_DATA_2;
	OP_OFM_3							<=	OBM_DATA_3;
	OP_OFM_4							<=	OBM_DATA_4;
	OP_OFM_5							<=	OBM_DATA_5;
	OP_OFM_6							<=	OBM_DATA_6;
	OP_OFM_7							<=	OBM_DATA_7;
	ACC_OP1_0							<=	OP_MEM_0	WHEN CNU_MEM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP1_1							<=	OP_MEM_1	WHEN CNU_MEM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP1_2							<=	OP_MEM_2	WHEN CNU_MEM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP1_3							<=	OP_MEM_3	WHEN CNU_MEM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP1_4							<=	OP_MEM_4	WHEN CNU_MEM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP1_5							<=	OP_MEM_5	WHEN CNU_MEM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP1_6							<=	OP_MEM_6	WHEN CNU_MEM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP1_7							<=	OP_MEM_7	WHEN CNU_MEM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP2_0							<=	OP_OFM_0	WHEN CNU_OFM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP2_1							<=	OP_OFM_1	WHEN CNU_OFM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP2_2							<=	OP_OFM_2	WHEN CNU_OFM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP2_3							<=	OP_OFM_3	WHEN CNU_OFM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP2_4							<=	OP_OFM_4	WHEN CNU_OFM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP2_5							<=	OP_OFM_5	WHEN CNU_OFM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP2_6							<=	OP_OFM_6	WHEN CNU_OFM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP2_7							<=	OP_OFM_7	WHEN CNU_OFM_en	= '1' ElSE (OTHERS => '0');
	ACC_OP3_0							<=	OP_BIS_0	WHEN CNU_BIS_en	= '1' ElSE (OTHERS => '0');
	ACC_OP3_1							<=	OP_BIS_1	WHEN CNU_BIS_en	= '1' ElSE (OTHERS => '0');
	ACC_OP3_2							<=	OP_BIS_2	WHEN CNU_BIS_en	= '1' ElSE (OTHERS => '0');
	ACC_OP3_3							<=	OP_BIS_3	WHEN CNU_BIS_en	= '1' ElSE (OTHERS => '0');
	ACC_OP3_4							<=	OP_BIS_4	WHEN CNU_BIS_en	= '1' ElSE (OTHERS => '0');
	ACC_OP3_5							<=	OP_BIS_5	WHEN CNU_BIS_en	= '1' ElSE (OTHERS => '0');
	ACC_OP3_6							<=	OP_BIS_6	WHEN CNU_BIS_en	= '1' ElSE (OTHERS => '0');
	ACC_OP3_7							<=	OP_BIS_7	WHEN CNU_BIS_en	= '1' ElSE (OTHERS => '0');
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	ACC_0								:	MOP_ACC
	GENERIC	MAP(
		word_size						=>	P_MEMH_word_size)
	PORT	MAP(
		OP_1							=>	ACC_OP1_0,
		OP_2							=>	ACC_OP2_0,
		OP_3							=>	ACC_OP3_0,
		mode							=>	CNF_MAX_mode,
		OP_out							=>	ACC_OUT_0);
	------------------------------------------------------------------------
	ACC_1								:	MOP_ACC
	GENERIC	MAP(
		word_size						=>	P_MEMH_word_size)
	PORT	MAP(
		OP_1							=>	ACC_OP1_1,
		OP_2							=>	ACC_OP2_1,
		OP_3							=>	ACC_OP3_1,
		mode							=>	CNF_MAX_mode,
		OP_out							=>	ACC_OUT_1);
	------------------------------------------------------------------------
	ACC_2								:	MOP_ACC
	GENERIC	MAP(
		word_size						=>	P_MEMH_word_size)
	PORT	MAP(
		OP_1							=>	ACC_OP1_2,
		OP_2							=>	ACC_OP2_2,
		OP_3							=>	ACC_OP3_2,
		mode							=>	CNF_MAX_mode,
		OP_out							=>	ACC_OUT_2);
	------------------------------------------------------------------------
	ACC_3								:	MOP_ACC
	GENERIC	MAP(
		word_size						=>	P_MEMH_word_size)
	PORT	MAP(
		OP_1							=>	ACC_OP1_3,
		OP_2							=>	ACC_OP2_3,
		OP_3							=>	ACC_OP3_3,
		mode							=>	CNF_MAX_mode,
		OP_out							=>	ACC_OUT_3);
	------------------------------------------------------------------------
	ACC_4								:	MOP_ACC
	GENERIC	MAP(
		word_size						=>	P_MEMH_word_size)
	PORT	MAP(
		OP_1							=>	ACC_OP1_4,
		OP_2							=>	ACC_OP2_4,
		OP_3							=>	ACC_OP3_4,
		mode							=>	CNF_MAX_mode,
		OP_out							=>	ACC_OUT_4);
	------------------------------------------------------------------------
	ACC_5								:	MOP_ACC
	GENERIC	MAP(
		word_size						=>	P_MEMH_word_size)
	PORT	MAP(
		OP_1							=>	ACC_OP1_5,
		OP_2							=>	ACC_OP2_5,
		OP_3							=>	ACC_OP3_5,
		mode							=>	CNF_MAX_mode,
		OP_out							=>	ACC_OUT_5);
	------------------------------------------------------------------------
	ACC_6								:	MOP_ACC
	GENERIC	MAP(
		word_size						=>	P_MEMH_word_size)
	PORT	MAP(
		OP_1							=>	ACC_OP1_6,
		OP_2							=>	ACC_OP2_6,
		OP_3							=>	ACC_OP3_6,
		mode							=>	CNF_MAX_mode,
		OP_out							=>	ACC_OUT_6);
	------------------------------------------------------------------------
	ACC_7								:	MOP_ACC
	GENERIC	MAP(
		word_size						=>	P_MEMH_word_size)
	PORT	MAP(
		OP_1							=>	ACC_OP1_7,
		OP_2							=>	ACC_OP2_7,
		OP_3							=>	ACC_OP3_7,
		mode							=>	CNF_MAX_mode,
		OP_out							=>	ACC_OUT_7);
	------------------------------------------------------------------------
	PROCESS (clk_w, rst_w)
	BEGIN
		IF rst_w = '1' THEN
			ACC_OUT_R_0					<=	(OTHERS => '0');
			ACC_OUT_R_1					<=	(OTHERS => '0');
			ACC_OUT_R_2					<=	(OTHERS => '0');
			ACC_OUT_R_3					<=	(OTHERS => '0');
			ACC_OUT_R_4					<=	(OTHERS => '0');
			ACC_OUT_R_5					<=	(OTHERS => '0');
			ACC_OUT_R_6					<=	(OTHERS => '0');
			ACC_OUT_R_7					<=	(OTHERS => '0');
		ELSIF clk_w = '1' AND clk_w'EVENT THEN
			ACC_OUT_R_0					<=	ACC_OUT_0;
			ACC_OUT_R_1					<=	ACC_OUT_1;
			ACC_OUT_R_2					<=	ACC_OUT_2;
			ACC_OUT_R_3					<=	ACC_OUT_3;
			ACC_OUT_R_4					<=	ACC_OUT_4;
			ACC_OUT_R_5					<=	ACC_OUT_5;
			ACC_OUT_R_6					<=	ACC_OUT_6;
			ACC_OUT_R_7					<=	ACC_OUT_7;
		END IF;
	END PROCESS;
	------------------------------------------------------------------------
	OBM_ADD								<=	Kern_val & Colm_val;
	------------------------------------------------------------------------
	ReLu_0								:	Activation
	GENERIC	MAP(
		size							=>	P_MEMH_word_size)
	PORT	MAP(
		enable							=>	CNU_ACT_en,
		mode							=>	CNF_MAX_mode,
		Din								=>	ACC_OUT_R_0,
		Dout							=>	ACT_out_0);
	------------------------------------------------------------------------
	ReLu_1								:	Activation
	GENERIC	MAP(
		size							=>	P_MEMH_word_size)
	PORT	MAP(
		enable							=>	CNU_ACT_en,
		mode							=>	CNF_MAX_mode,
		Din								=>	ACC_OUT_R_1,
		Dout							=>	ACT_out_1);
	------------------------------------------------------------------------
	ReLu_2								:	Activation
	GENERIC	MAP(
		size							=>	P_MEMH_word_size)
	PORT	MAP(
		enable							=>	CNU_ACT_en,
		mode							=>	CNF_MAX_mode,
		Din								=>	ACC_OUT_R_2,
		Dout							=>	ACT_out_2);
	------------------------------------------------------------------------
	ReLu_3								:	Activation
	GENERIC	MAP(
		size							=>	P_MEMH_word_size)
	PORT	MAP(
		enable							=>	CNU_ACT_en,
		mode							=>	CNF_MAX_mode,
		Din								=>	ACC_OUT_R_3,
		Dout							=>	ACT_out_3);
	------------------------------------------------------------------------
	ReLu_4								:	Activation
	GENERIC	MAP(
		size							=>	P_MEMH_word_size)
	PORT	MAP(
		enable							=>	CNU_ACT_en,
		mode							=>	CNF_MAX_mode,
		Din								=>	ACC_OUT_R_4,
		Dout							=>	ACT_out_4);
	------------------------------------------------------------------------
	ReLu_5								:	Activation
	GENERIC	MAP(
		size							=>	P_MEMH_word_size)
	PORT	MAP(
		enable							=>	CNU_ACT_en,
		mode							=>	CNF_MAX_mode,
		Din								=>	ACC_OUT_R_5,
		Dout							=>	ACT_out_5);
	------------------------------------------------------------------------
	ReLu_6								:	Activation
	GENERIC	MAP(
		size							=>	P_MEMH_word_size)
	PORT	MAP(
		enable							=>	CNU_ACT_en,
		mode							=>	CNF_MAX_mode,
		Din								=>	ACC_OUT_R_6,
		Dout							=>	ACT_out_6);
	------------------------------------------------------------------------
	ReLu_7								:	Activation
	GENERIC	MAP(
		size							=>	P_MEMH_word_size)
	PORT	MAP(
		enable							=>	CNU_ACT_en,
		mode							=>	CNF_MAX_mode,
		Din								=>	ACC_OUT_R_7,
		Dout							=>	ACT_out_7);
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	LMN_data_out_0						<=	ACT_out_0;
	LMN_data_out_1						<=	ACT_out_1;
	LMN_data_out_2						<=	ACT_out_2;
	LMN_data_out_3						<=	ACT_out_3;
	LMN_data_out_4						<=	ACT_out_4;
	LMN_data_out_5						<=	ACT_out_5;
	LMN_data_out_6						<=	ACT_out_6;
	LMN_data_out_7						<=	ACT_out_7;
	------------------------------------------------------------------------
	PROCESS(clk_w)
	BEGIN
		IF clk_w = '1' AND clk_w'EVENT THEN
			IF TOP_Target_add = "0" THEN
				IF TOP_Base_Wen			= '1'	THEN	Load_BAS	<=	TOP_Addresses;												END IF;
				IF TOP_Count_Wen		= '1'	THEN	Load_CNT	<=	TOP_Addresses(P_USA_Cnt_size-1 DOWNTO 0);					END IF;
				IF TOP_IntVal_Wen		= '1'	THEN	Load_IVL	<=	TOP_Addresses;												END IF;
			ELSE	
				IF TOP_Base_Wen			= '1'	THEN	Stor_BAS	<=	TOP_Addresses;												END IF;
				IF TOP_Count_Wen		= '1'	THEN	Stor_CNT	<=	TOP_Addresses(P_USA_Cnt_size-1 DOWNTO 0);					END IF;
				IF TOP_IntVal_Wen		= '1'	THEN	Stor_IVL	<=	TOP_Addresses;												END IF;
			END IF;	
			IF	CNU_Load_UA_en			= '1' 	THEN	Load_BAS	<= std_logic_vector(unsigned(Load_BAS) + unsigned(Load_IVL));	END IF;
			IF	CNU_Stor_UA_en			= '1' 	THEN	Stor_BAS	<= std_logic_vector(unsigned(Stor_BAS) + unsigned(Stor_IVL));	END IF;
		END IF;
	END PROCESS;
	------------------------------------------------------------------------
	LMN_add								<=	Load_BAS	WHEN	CNU_LSbar	=	'1'	ELSE	Stor_BAS;
	LMN_cnt								<=	Load_CNT	WHEN	CNU_LSbar	=	'1'	ELSE	Stor_CNT;
	------------------------------------------------------------------------
end Behavioral;

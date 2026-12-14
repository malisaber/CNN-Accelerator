library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE work.my_pack_v2.ALL;

entity Memory_Bank is
	GENERIC(
		ifm_wfm			:	INTEGER	:=	0;
		row_pos			:	INTEGER	:=	1;
		col_pos			:	INTEGER	:=	1;
		wid_pos			:	INTEGER	:=	1);
	PORT(
		clk				:	IN	std_logic;
		clk_w			:	IN	std_logic;
		rst				:	IN	std_logic;
		
		F_clr			:	IN	std_logic;
		F_set			:	IN	std_logic; 
		F_val			:	OUT	std_logic;
		
		M_wen			:	IN	std_logic;
		M_Radd			:	IN	std_logic_vector(P_IFM_Add_size-1	DOWNTO 0);
		M_Wadd			:	IN	std_logic_vector(P_IFM_Add_size-1	DOWNTO 0);
		M_Din_0			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		M_Din_1			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		M_Din_2			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		M_Din_3			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		M_Din_4			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		M_Din_5			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		M_Din_6			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		M_Din_7			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		M_Dout			:	OUT	std_logic_vector(P_word_size-1		DOWNTO 0));
end Memory_Bank;

architecture Behavioral of Memory_Bank is
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	--		COMPONENTs
	--------------------------------------------------------------------------
	COMPONENT	CH_buffer_8_32X16
	PORT(
		clk				:	IN	std_logic;
		clk_w			:	IN	std_logic;
		rst				:	IN	std_logic;
		wen				:	IN	std_logic;
		read_add		:	IN	std_logic_vector(P_IFM_Add_size-1	DOWNTO 0);
		write_add		:	IN	std_logic_vector(P_IFM_Add_size-1	DOWNTO 0);
		data_in_0		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_1		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_2		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_3		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_4		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_5		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_6		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_7		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_out		:	OUT	std_logic_vector(P_word_size-1		DOWNTO 0));
	END COMPONENT;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	--		SIGNALs
	--------------------------------------------------------------------------
	SIGNAL	flag		:	std_logic;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
begin
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	--		INSTANCES
	--------------------------------------------------------------------------
	Bank				:	CH_buffer_8_32X16
	PORT	MAP(
		clk				=>	clk,
		clk_w			=>	clk_w,
		rst				=>	rst,
		wen				=>	M_wen,
		read_add		=>	M_Radd,
		write_add		=>	M_Wadd,
		data_in_0		=>	M_Din_0,
		data_in_1		=>	M_Din_1,
		data_in_2		=>	M_Din_2,
		data_in_3		=>	M_Din_3,
		data_in_4		=>	M_Din_4,
		data_in_5		=>	M_Din_5,
		data_in_6		=>	M_Din_6,
		data_in_7		=>	M_Din_7,
		data_out		=>	M_Dout);
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
	--		SIGNALING
	--------------------------------------------------------------------------
	PROCESS (clk, rst)
	BEGIN
		IF rst = '1' THEN
			flag		<=	'0';
		ELSIF clk = '1' AND clk'EVENT THEN
			IF F_clr = '1' THEN
				flag	<=	'0';
			ELSIF F_set = '1' THEN
				flag	<=	'1';
			END IF;
		END IF;
	END PROCESS;
	--------------------------------------------------------------------------
	F_val				<=	flag;
	--------------------------------------------------------------------------
	--------------------------------------------------------------------------
end Behavioral;


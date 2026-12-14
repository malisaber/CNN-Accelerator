library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Bias_buffer is
	PORT(
		clk					:	IN	std_logic;
		wen					:	IN	std_logic;
		write_add			:	IN	std_logic_vector(3		DOWNTO	0);
		wide_R_addr			:	IN	std_logic_vector(3		DOWNTO	0);
		data_in				:	IN	std_logic_vector(15		DOWNTO	0);
		wide_R_data_0		:	OUT	std_logic_vector(15		DOWNTO	0);
		wide_R_data_1		:	OUT	std_logic_vector(15		DOWNTO	0);
		wide_R_data_2		:	OUT	std_logic_vector(15		DOWNTO	0);
		wide_R_data_3		:	OUT	std_logic_vector(15		DOWNTO	0);
		wide_R_data_4		:	OUT	std_logic_vector(15		DOWNTO	0);
		wide_R_data_5		:	OUT	std_logic_vector(15		DOWNTO	0);
		wide_R_data_6		:	OUT	std_logic_vector(15		DOWNTO	0);
		wide_R_data_7		:	OUT	std_logic_vector(15		DOWNTO	0));
end Bias_buffer;

architecture Behavioral of Bias_buffer is
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	--	SIGNALs
	------------------------------------------------------------------------
	SIGNAL	bias_H_0		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_H_1		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_H_2		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_H_3		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_H_4		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_H_5		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_H_6		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_H_7		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_L_0		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_L_1		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_L_2		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_L_3		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_L_4		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_L_5		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_L_6		:	std_logic_vector(15		DOWNTO	0);
	SIGNAL	bias_L_7		:	std_logic_vector(15		DOWNTO	0);
	------------------------------------------------------------------------
	------------------------------------------------------------------------
begin
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	--	SIGNALING
	------------------------------------------------------------------------
	PROCESS (clk)
	BEGIN
		IF clk = '1' and clk'EVENT THEN
			IF wen = '1' THEN
				CASE	write_add	IS
					WHEN	X"0"	=>	bias_L_0	<=	data_in;
					WHEN	X"1"	=>	bias_L_1	<=	data_in;
					WHEN	X"2"	=>	bias_L_2	<=	data_in;
					WHEN	X"3"	=>	bias_L_3	<=	data_in;
					WHEN	X"4"	=>	bias_L_4	<=	data_in;
					WHEN	X"5"	=>	bias_L_5	<=	data_in;
					WHEN	X"6"	=>	bias_L_6	<=	data_in;
					WHEN	X"7"	=>	bias_L_7	<=	data_in;
					WHEN	X"8"	=>	bias_H_0	<=	data_in;
					WHEN	X"9"	=>	bias_H_1	<=	data_in;
					WHEN	X"A"	=>	bias_H_2	<=	data_in;
					WHEN	X"B"	=>	bias_H_3	<=	data_in;
					WHEN	X"C"	=>	bias_H_4	<=	data_in;
					WHEN	X"D"	=>	bias_H_5	<=	data_in;
					WHEN	X"E"	=>	bias_H_6	<=	data_in;
					WHEN	X"F"	=>	bias_H_7	<=	data_in;
					WHEN	OTHERS	=>	NULL;	
				END CASE;
			END IF;
		END IF;
	END PROCESS;
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	wide_R_data_0	<=	bias_H_0		WHEN	wide_R_addr(3) = '1'	ELSE	bias_L_0;
	wide_R_data_1	<=	bias_H_1		WHEN	wide_R_addr(3) = '1'	ELSE	bias_L_1;
	wide_R_data_2	<=	bias_H_2		WHEN	wide_R_addr(3) = '1'	ELSE	bias_L_2;
	wide_R_data_3	<=	bias_H_3		WHEN	wide_R_addr(3) = '1'	ELSE	bias_L_3;
	wide_R_data_4	<=	bias_H_4		WHEN	wide_R_addr(3) = '1'	ELSE	bias_L_4;
	wide_R_data_5	<=	bias_H_5		WHEN	wide_R_addr(3) = '1'	ELSE	bias_L_5;
	wide_R_data_6	<=	bias_H_6		WHEN	wide_R_addr(3) = '1'	ELSE	bias_L_6;
	wide_R_data_7	<=	bias_H_7		WHEN	wide_R_addr(3) = '1'	ELSE	bias_L_7;
	------------------------------------------------------------------------
	------------------------------------------------------------------------
end Behavioral;



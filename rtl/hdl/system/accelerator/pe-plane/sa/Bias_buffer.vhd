library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Bias_buffer is
	PORT(
		clk					:	IN	std_logic;
		wen					:	IN	std_logic;
		write_add			:	IN	std_logic_vector(3		DOWNTO	0);
		wide_R_addr			:	IN	std_logic_vector(3		DOWNTO	0);
		data_in				:	IN	std_logic_vector(15		DOWNTO	0);
		wide_R_data			:	OUT	std_logic_vector(127	DOWNTO	0));
end Bias_buffer;

architecture Behavioral of Bias_buffer is
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	--	SIGNALs
	------------------------------------------------------------------------
	SIGNAL	bias_H			:	std_logic_vector(127		DOWNTO	0);
	SIGNAL	bias_L			:	std_logic_vector(127		DOWNTO	0);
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
					WHEN	X"0"	=>	bias_L(15	DOWNTO	0	)	<=	data_in;
					WHEN	X"1"	=>	bias_L(31	DOWNTO	16	)	<=	data_in;
					WHEN	X"2"	=>	bias_L(47	DOWNTO	32	)	<=	data_in;
					WHEN	X"3"	=>	bias_L(63	DOWNTO	48	)	<=	data_in;
					WHEN	X"4"	=>	bias_L(79	DOWNTO	64	)	<=	data_in;
					WHEN	X"5"	=>	bias_L(95	DOWNTO	80	)	<=	data_in;
					WHEN	X"6"	=>	bias_L(111	DOWNTO	96	)	<=	data_in;
					WHEN	X"7"	=>	bias_L(127	DOWNTO	112	)	<=	data_in;
					WHEN	X"8"	=>	bias_H(15	DOWNTO	0	)	<=	data_in;
					WHEN	X"9"	=>	bias_H(31	DOWNTO	16	)	<=	data_in;
					WHEN	X"A"	=>	bias_H(47	DOWNTO	32	)	<=	data_in;
					WHEN	X"B"	=>	bias_H(63	DOWNTO	48	)	<=	data_in;
					WHEN	X"C"	=>	bias_H(79	DOWNTO	64	)	<=	data_in;
					WHEN	X"D"	=>	bias_H(95	DOWNTO	80	)	<=	data_in;
					WHEN	X"E"	=>	bias_H(111	DOWNTO	96	)	<=	data_in;
					WHEN	X"F"	=>	bias_H(127	DOWNTO	112	)	<=	data_in;
					WHEN	OTHERS	=>	NULL;	
				END CASE;
			END IF;
		END IF;
	END PROCESS;
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	wide_R_data		<=	bias_H		WHEN	wide_R_addr(3) = '1'	ELSE	bias_L;
	------------------------------------------------------------------------
	------------------------------------------------------------------------
end Behavioral;



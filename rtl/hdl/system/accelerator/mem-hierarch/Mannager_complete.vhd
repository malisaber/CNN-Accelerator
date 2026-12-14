library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE IEEE.math_real.ALL;
USE work.my_pack_v2.ALL;

entity Manager_complete is
	GENERIC(
		ways					:	INTEGER	:=	7);
	PORT(	
		clk						:	IN	std_logic;
		rst						:	IN	std_logic; 

		This_Busy				:	IN	std_logic_vector(ways-1 DOWNTO 0); 
		This_Done				:	IN	std_logic_vector(ways-1 DOWNTO 0);
		Prev_Busy				:	OUT	std_logic_vector(ways-1 DOWNTO 0));
end Manager_complete;

architecture Behavioral of Manager_complete is
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	SIGNAL	Sig_Busy			:	std_logic_vector(ways-1 DOWNTO 0);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
begin
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	-------------------------------------------------------------------------------------
	PROCESS(clk, rst)
		variable	N2C_val				:	INTEGER		:=	0;
		variable	N2D_val				:	INTEGER		:=	0;
		variable	ACC_val				:	INTEGER		:=	0;
		variable	inc					:	INTEGER		:=	0;
		variable	dec					:	INTEGER		:=	0;
	BEGIN
		IF rst = '1' THEN
			N2C_val						:=	0;
			N2D_val						:=	0;
			ACC_val						:=	0;
			inc							:=	0;
			dec							:=	0;
			Sig_Busy					<=	(OTHERS	=>	'0');
		ELSIF clk = '1' AND clk'EVENT THEN
			inc							:=	0;
			dec							:=	0;

			IF Sig_Busy 				=	(ways-1 DOWNTO 0 => '0')	THEN
				Sig_Busy(N2D_val)		<=	'1';
			ELSE
				IF This_Busy(N2C_val) 	=	'1' THEN
					Sig_Busy(N2C_val)	<=	'1';
					N2C_val 			:=	N2C_val + 1;
					inc					:=	1;
					IF N2C_val 			>=	ways THEN
						N2C_val 		:=	0;
					END IF;
				END IF;

				IF This_Done(N2D_val) 	=	'1'	AND	ACC_val > 0	THEN
					Sig_Busy(N2C_val)	<=	'0';
					N2D_val				:=	N2D_val + 1;
					dec					:=	1;
					IF N2D_val 			>=	ways THEN
						N2D_val 		:=	0;
					END IF;
				END IF;

				ACC_val					:=	ACC_val + inc - dec;
			END IF;
		END IF;
		--WAIT ON clk, rst;
	END PROCESS;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	Prev_Busy						<=	Sig_Busy;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
end Behavioral;



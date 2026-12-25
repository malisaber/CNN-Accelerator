library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE work.my_pack_v2.ALL;

entity LMN_Master is
	PORT(
		clk				:	IN	std_logic;
		rst				:	IN	std_logic;
		
		--	BUS Side
		BUS_req			:	OUT	std_logic;
		BUS_grant		:	IN	std_logic;
		BUS_done		:	IN	std_logic;
		BUS_wait		:	IN	std_logic;
		BUS_read		:	OUT	std_logic;
		BUS_write		:	OUT	std_logic;
		BUS_Add			:	OUT	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		BUS_cnt			:	OUT	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		BUS_MD_in_0		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_1		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_2		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_3		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_4		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_5		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_6		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_7		:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_rdy	:	IN	std_logic;
		BUS_MD_out_0	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_1	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_2	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_3	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_4	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_5	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_6	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_7	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_rdy	:	OUT	std_logic;
		
		--	Native side
		NAT_ready		:	OUT	std_logic;
		NAT_wait		:	OUT	std_logic;
		NAT_push		:	IN	std_logic;
		NAT_ack			:	OUT	std_logic;
		NAT_read		:	IN	std_logic;
		NAT_write		:	IN	std_logic;
		NAT_Add			:	IN	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		NAT_Cnt			:	IN	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		NAT_data_out_0	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_1	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_2	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_3	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_4	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_5	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_6	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_7	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_rdy	:	OUT	std_logic;
		NAT_data_in_0	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_1	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_2	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_3	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_4	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_5	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_6	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_7	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_wen	:	IN	std_logic);
end LMN_Master;

architecture Behavioral of LMN_Master is
	
	TYPE	FSM			IS (idle, load, comp, accept, trans, cmpTR0, cmpTR1, cmpTR2, cmpTR3, cmpTR4);
	
	SIGNAL	P_S			:	FSM;
	SIGNAL	N_S			:	FSM;
	
	SIGNAL	REG_read	:	std_logic;
	SIGNAL	REG_write	:	std_logic;
	SIGNAL	REG_Add		:	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
	SIGNAL	REG_Cnt		:	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
	--SIGNAL	REG_data_out:	std_logic_vector(P_word_size-1		DOWNTO 0);
	--SIGNAL	REG_data_rdy:	std_logic;
	--SIGNAL	REG_data_in	:	std_logic_vector(P_word_size-1 DOWNTO 0);
	--SIGNAL	REG_data_wen:	std_logic;
	
	SIGNAL	load_cmd	:	std_logic;
	SIGNAL	load_Data	:	std_logic;
	SIGNAL	clar_CD		:	std_logic;
	-- Two-beat elastic stage for native write data.
	SIGNAL	write_q_count : INTEGER RANGE 0 TO 2;
	SIGNAL	write_q_full : std_logic;
	SIGNAL	write_q_b0	: std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_b1	: std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_b2	: std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_b3	: std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_b4	: std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_b5	: std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_b6	: std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_b7	: std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_0	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_1	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_2	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_3	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_4	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_5	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_6	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	write_q_7	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	
begin
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	PROCESS (clk, rst)
	BEGIN
		IF rst = '1' THEN
			P_S			<=	idle;
		ELSIF clk = '1' AND clk'EVENT THEN
			P_S			<=	N_S;
		END IF;
	END PROCESS;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	PROCESS (P_S, NAT_push, BUS_grant, BUS_done)
	BEGIN
		NAT_ready		<=	'0';
		N_S				<=	P_S;
		BUS_req			<=	'0';
		NAT_ack			<=	'0';
		load_cmd		<=	'0';
		load_Data		<=	'0';
		clar_CD			<=	'0';

		CASE P_S IS
			WHEN	idle	=>	IF NAT_push = '1'	THEN	N_S	<=	load;							END IF;
			WHEN	load	=>								N_S	<=	comp;
			WHEN	comp	=>								N_S	<=	accept;
			WHEN	accept	=>	IF BUS_grant = '1'	THEN	N_S	<=	trans;							END IF;
			WHEN	trans	=>	IF BUS_done = '1'	THEN	N_S	<=	cmpTR0;							END IF;
			WHEN	cmpTR0	=>								N_S	<=	cmpTR1;
			WHEN	cmpTR1	=>								N_S	<=	cmpTR2;
			WHEN	cmpTR2	=>								N_S	<=	cmpTR3;
			WHEN	cmpTR3	=>								N_S	<=	cmpTR4;
			WHEN	cmpTR4	=>								N_S	<=	idle;
			END CASE;
		
		CASE P_S IS	
			WHEN	idle	=>	clar_CD		<=	'1';
								NAT_ready	<=	'1';
			WHEN	load	=>	NAT_ack		<=	'1';
								load_cmd	<=	'1';
			WHEN	comp	=>	NULL;
			WHEN	accept	=>	BUS_req		<=	'1';
			WHEN	trans	=>	BUS_req		<=	'1';
								load_Data	<=	'1';
			WHEN	cmpTR0	=>	NULL;
			WHEN	cmpTR1	=>	NULL;
			WHEN	cmpTR2	=>	NULL;
			WHEN	cmpTR3	=>	NULL;
			WHEN	cmpTR4	=>	NULL;
			END CASE;
	END PROCESS;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	PROCESS (clk, rst)
	BEGIN
		IF rst = '1' THEN
			REG_read			<=	'0';
			REG_write			<=	'0';
			REG_Add				<=	(OTHERS => '0');
			REG_Cnt				<=	(OTHERS => '0');
		ELSIF clk = '1' AND clk'EVENT THEN
			IF clar_CD = '1' THEN
				REG_read		<=	'0';
				REG_write		<=	'0';
				REG_Add			<=	(OTHERS => '0');
				REG_Cnt			<=	(OTHERS => '0');
			ELSE
				IF load_cmd = '1' THEN
					REG_read	<=	NAT_read;
					REG_write	<=	NAT_write;
					REG_Add		<=	NAT_Add;
					REG_Cnt		<=	NAT_Cnt;
				END IF;
			END IF;
		END IF;
	END PROCESS;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	BUS_read		<=	REG_read;
	BUS_write		<=	REG_write;
	BUS_Add			<=	REG_Add;
	BUS_cnt			<=	REG_Cnt;
	NAT_wait		<= '1' WHEN P_S /= trans ELSE
						'1' WHEN REG_write = '1' AND write_q_full = '1' ELSE
						'0' WHEN REG_write = '1' ELSE BUS_wait;
	write_q_full <= '1' WHEN write_q_count = 2 ELSE '0';
	
	NAT_data_out_0	<=	BUS_MD_in_0		WHEN	load_Data = '1'	ELSE	(OTHERS => '0');
	NAT_data_out_1	<=	BUS_MD_in_1		WHEN	load_Data = '1'	ELSE	(OTHERS => '0');
	NAT_data_out_2	<=	BUS_MD_in_2		WHEN	load_Data = '1'	ELSE	(OTHERS => '0');
	NAT_data_out_3	<=	BUS_MD_in_3		WHEN	load_Data = '1'	ELSE	(OTHERS => '0');
	NAT_data_out_4	<=	BUS_MD_in_4		WHEN	load_Data = '1'	ELSE	(OTHERS => '0');
	NAT_data_out_5	<=	BUS_MD_in_5		WHEN	load_Data = '1'	ELSE	(OTHERS => '0');
	NAT_data_out_6	<=	BUS_MD_in_6		WHEN	load_Data = '1'	ELSE	(OTHERS => '0');
	NAT_data_out_7	<=	BUS_MD_in_7		WHEN	load_Data = '1'	ELSE	(OTHERS => '0');
	NAT_data_rdy	<=	BUS_MD_in_rdy	WHEN	load_Data = '1'	ELSE	'0';
	PROCESS (clk, rst)
		VARIABLE pop_q : BOOLEAN;
		VARIABLE push_q : BOOLEAN;
	BEGIN
		IF rst = '1' THEN
			write_q_count <= 0;
			write_q_0 <= (OTHERS => '0'); write_q_1 <= (OTHERS => '0');
			write_q_2 <= (OTHERS => '0'); write_q_3 <= (OTHERS => '0');
			write_q_4 <= (OTHERS => '0'); write_q_5 <= (OTHERS => '0');
			write_q_6 <= (OTHERS => '0'); write_q_7 <= (OTHERS => '0');
			write_q_b0 <= (OTHERS => '0'); write_q_b1 <= (OTHERS => '0');
			write_q_b2 <= (OTHERS => '0'); write_q_b3 <= (OTHERS => '0');
			write_q_b4 <= (OTHERS => '0'); write_q_b5 <= (OTHERS => '0');
			write_q_b6 <= (OTHERS => '0'); write_q_b7 <= (OTHERS => '0');
		ELSIF rising_edge(clk) THEN
			IF clar_CD = '1' THEN
				write_q_count <= 0;
			ELSE
				pop_q := write_q_count > 0 AND load_Data = '1' AND BUS_wait = '0';
				push_q := write_q_count < 2 AND load_Data = '1' AND REG_write = '1' AND NAT_data_wen = '1';
				IF pop_q AND push_q THEN
					IF write_q_count = 1 THEN
						write_q_0 <= NAT_data_in_0; write_q_1 <= NAT_data_in_1;
						write_q_2 <= NAT_data_in_2; write_q_3 <= NAT_data_in_3;
						write_q_4 <= NAT_data_in_4; write_q_5 <= NAT_data_in_5;
						write_q_6 <= NAT_data_in_6; write_q_7 <= NAT_data_in_7;
					END IF;
				ELSIF pop_q THEN
					IF write_q_count = 2 THEN
						write_q_0 <= write_q_b0; write_q_1 <= write_q_b1;
						write_q_2 <= write_q_b2; write_q_3 <= write_q_b3;
						write_q_4 <= write_q_b4; write_q_5 <= write_q_b5;
						write_q_6 <= write_q_b6; write_q_7 <= write_q_b7;
						write_q_count <= 1;
					ELSE
						write_q_count <= 0;
					END IF;
				ELSIF push_q THEN
					IF write_q_count = 0 THEN
						write_q_0 <= NAT_data_in_0; write_q_1 <= NAT_data_in_1;
						write_q_2 <= NAT_data_in_2; write_q_3 <= NAT_data_in_3;
						write_q_4 <= NAT_data_in_4; write_q_5 <= NAT_data_in_5;
						write_q_6 <= NAT_data_in_6; write_q_7 <= NAT_data_in_7;
						write_q_count <= 1;
					ELSE
						write_q_b0 <= NAT_data_in_0; write_q_b1 <= NAT_data_in_1;
						write_q_b2 <= NAT_data_in_2; write_q_b3 <= NAT_data_in_3;
						write_q_b4 <= NAT_data_in_4; write_q_b5 <= NAT_data_in_5;
						write_q_b6 <= NAT_data_in_6; write_q_b7 <= NAT_data_in_7;
						write_q_count <= 2;
					END IF;
				END IF;
			END IF;
		END IF;
	END PROCESS;
	BUS_MD_out_0 <= write_q_0 WHEN write_q_count > 0 AND load_Data = '1' ELSE (OTHERS => '0');
	BUS_MD_out_1 <= write_q_1 WHEN write_q_count > 0 AND load_Data = '1' ELSE (OTHERS => '0');
	BUS_MD_out_2 <= write_q_2 WHEN write_q_count > 0 AND load_Data = '1' ELSE (OTHERS => '0');
	BUS_MD_out_3 <= write_q_3 WHEN write_q_count > 0 AND load_Data = '1' ELSE (OTHERS => '0');
	BUS_MD_out_4 <= write_q_4 WHEN write_q_count > 0 AND load_Data = '1' ELSE (OTHERS => '0');
	BUS_MD_out_5 <= write_q_5 WHEN write_q_count > 0 AND load_Data = '1' ELSE (OTHERS => '0');
	BUS_MD_out_6 <= write_q_6 WHEN write_q_count > 0 AND load_Data = '1' ELSE (OTHERS => '0');
	BUS_MD_out_7 <= write_q_7 WHEN write_q_count > 0 AND load_Data = '1' ELSE (OTHERS => '0');
	BUS_MD_out_rdy <= '1' WHEN write_q_count > 0 AND load_Data = '1' ELSE '0';
	
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
end Behavioral;


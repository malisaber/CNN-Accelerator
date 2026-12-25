library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE work.my_pack_v2.ALL;

entity LMN_Gate is
	PORT(
		clk				:	IN	std_logic;
		rst				:	IN	std_logic;
		
		--	Slave BUS Side
		SBUS_CS			:	IN	std_logic;
		SBUS_done		:	OUT	std_logic;
		SBUS_wait		:	OUT	std_logic;
		SBUS_read		:	IN	std_logic;
		SBUS_write		:	IN	std_logic;
		SBUS_Add		:	IN	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		SBUS_Cnt		:	IN	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		SBUS_SD_out_0	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_1	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_2	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_3	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_4	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_5	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_6	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_7	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_rdy	:	OUT	std_logic;
		SBUS_SD_in_0	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_1	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_2	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_3	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_4	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_5	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_6	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_7	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_rdy	:	IN	std_logic;
		
		
		--	Master BUS Side
		MBUS_req		:	OUT	std_logic;
		MBUS_grant		:	IN	std_logic;
		MBUS_done		:	IN	std_logic;
		MBUS_wait		:	IN	std_logic;
		MBUS_read		:	OUT	std_logic;
		MBUS_write		:	OUT	std_logic;
		MBUS_Add		:	OUT	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		MBUS_Cnt		:	OUT	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		MBUS_MD_in_0	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_1	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_2	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_3	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_4	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_5	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_6	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_7	:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_rdy	:	IN	std_logic;
		MBUS_MD_out_0	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_1	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_2	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_3	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_4	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_5	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_6	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_7	:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_rdy	:	OUT	std_logic);
end LMN_Gate;

architecture Behavioral of LMN_Gate is
	
	TYPE	FSM			IS (idle, load, ld_cmp, acc, tra, cs_wait, tr_cmp0, tr_cmp1, tr_cmp2, tr_cmp3, tr_cmp4);
	
	SIGNAL	P_S					:	FSM;
	SIGNAL	N_S					:	FSM;
	
	SIGNAL	load_SS				:	std_logic;
	SIGNAL	load_MS				:	std_logic;
	SIGNAL	trans_data			:	std_logic;
	-- Registered return stage: keep wait and read payload/valid aligned.
	SIGNAL response_active_reg : std_logic;
	-- Two-beat elastic stage for writes crossing this gate.
	SIGNAL write_q_full : std_logic;
	SIGNAL write_q_count : INTEGER RANGE 0 TO 2;
	SIGNAL write_q_0 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_1 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_2 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_3 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_4 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_5 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_6 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_7 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_b0 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_b1 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_b2 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_b3 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_b4 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_b5 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_b6 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL write_q_b7 : std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	SBUS_wait_reg		:	std_logic;
	SIGNAL	SBUS_SD_out_rdy_reg	:	std_logic;
	SIGNAL	SBUS_SD_out_0_reg	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	SBUS_SD_out_1_reg	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	SBUS_SD_out_2_reg	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	SBUS_SD_out_3_reg	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	SBUS_SD_out_4_reg	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	SBUS_SD_out_5_reg	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	SBUS_SD_out_6_reg	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	SIGNAL	SBUS_SD_out_7_reg	:	std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	
	SIGNAL	SReg_read			:	std_logic;
	SIGNAL	SReg_write			:	std_logic;
	SIGNAL	SReg_add			:	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
	SIGNAL	SReg_cnt			:	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
	
	SIGNAL	MReg_read			:	std_logic;
	SIGNAL	MReg_write			:	std_logic;
	SIGNAL	MReg_add			:	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
	SIGNAL	MReg_Cnt			:	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
	
	

	--SIGNAL	TLB_add_in		:	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
	--SIGNAL	TLB_add_out		:	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
begin
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	PROCESS (clk, rst)
	BEGIN
		IF rst = '1' THEN
			SReg_read		<=	'0';
			SReg_write		<=	'0';
			SReg_add		<=	(OTHERS => '0');
			SReg_cnt		<=	(OTHERS => '0');
		ELSIF clk = '1' AND clk'EVENT THEN
			IF load_SS = '1' THEN
				SReg_read	<=	SBUS_read;
				SReg_write	<=	SBUS_write;
				SReg_add	<=	SBUS_Add;
				SReg_cnt	<=	SBUS_Cnt;
			END IF;
		END IF;
	END PROCESS;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	PROCESS (clk, rst)
	BEGIN
		IF rst = '1' THEN
			MReg_Add		<=	(OTHERS => '0');
			MReg_read		<=	'0';
			MReg_write		<=	'0';
			MReg_Cnt		<=	(OTHERS => '0');
		ELSIF clk = '1' AND clk'EVENT THEN
			IF load_MS = '1' THEN
				MReg_Add	<=	SReg_add;
				MReg_read	<=	SReg_read;
				MReg_write	<=	SReg_write;
				MReg_Cnt	<=	SReg_cnt;
			END IF;
		END IF;
	END PROCESS;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	PROCESS (clk, rst)
	BEGIN
		IF rst = '1' THEN
			P_S	<=	idle;
		ELSIF clk = '1' AND clk'EVENT THEN
			P_S	<= N_S;
		END IF;
	END PROCESS;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	PROCESS (P_S,	SBUS_CS,	MBUS_grant,	MBUS_done)
	BEGIN
		load_SS		<=	'0';
		load_MS		<=	'0';
		trans_data	<=	'0';
		SBUS_done	<=	'0';
		MBUS_req	<=	'0';
		N_S			<=	P_S;
		CASE	P_S	IS
			WHEN	idle	=>	IF SBUS_CS = '1'	THEN	N_S <= load;			END IF;
			WHEN	load	=>								N_S <= ld_cmp;
			WHEN	ld_cmp	=>								N_S <= acc;
			WHEN	acc		=>	IF MBUS_grant = '1'	THEN	N_S <= tra;				END IF;
			WHEN	tra		=>	IF MBUS_done = '1'	THEN	N_S <= cs_wait;			END IF;
			WHEN	cs_wait =>	IF SBUS_CS = '0'	THEN	N_S <= idle;			END IF;
			WHEN	tr_cmp0 =>								N_S <= tr_cmp1;
			WHEN	tr_cmp1	=>								N_S <= tr_cmp2;
			WHEN	tr_cmp2	=>								N_S <= tr_cmp3;
			WHEN	tr_cmp3	=>								N_S <= tr_cmp4;
			WHEN	tr_cmp4	=>								N_S <= idle;
			END CASE;
		
		CASE	P_S	IS
			WHEN	idle	=>	IF SBUS_CS = '0' THEN SBUS_done <= '1'; END IF;
			WHEN	load	=>	load_SS		<=	'1';
								load_MS		<=	'1';
			WHEN	ld_cmp	=>	load_MS		<=	'1';
			WHEN	acc		=>	MBUS_req	<=	'1';
			WHEN	tra		=>	trans_data	<=	'1';
								MBUS_req	<=	'1';
			WHEN	cs_wait	=>	SBUS_done	<=	'1';
			WHEN	tr_cmp0	=>	SBUS_done	<=	'1';
			WHEN	tr_cmp1	=>	SBUS_done	<=	'1';
			WHEN	tr_cmp2	=>	SBUS_done	<=	'1';
			WHEN	tr_cmp3	=>	SBUS_done	<=	'1';
			WHEN	tr_cmp4	=>	SBUS_done	<=	'1';
			END CASE;
		
	END PROCESS;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	-- Read-side response outputs are driven by the registered response stage.
	-- Keep the final sampled beat visible for the cycle after the request ends.
	PROCESS (clk, rst)
	BEGIN
		IF rst = '1' THEN
			SBUS_wait_reg		<= '1';
			response_active_reg <= '0';
			SBUS_SD_out_rdy_reg <= '0';
			SBUS_SD_out_0_reg	<= (OTHERS => '0');
			SBUS_SD_out_1_reg	<= (OTHERS => '0');
			SBUS_SD_out_2_reg	<= (OTHERS => '0');
			SBUS_SD_out_3_reg	<= (OTHERS => '0');
			SBUS_SD_out_4_reg	<= (OTHERS => '0');
			SBUS_SD_out_5_reg	<= (OTHERS => '0');
			SBUS_SD_out_6_reg	<= (OTHERS => '0');
			SBUS_SD_out_7_reg	<= (OTHERS => '0');
		ELSIF rising_edge(clk) THEN
			response_active_reg <= trans_data;
			IF trans_data = '1' THEN
				SBUS_wait_reg		<= MBUS_wait;
				SBUS_SD_out_rdy_reg <= MBUS_MD_in_rdy;
				SBUS_SD_out_0_reg	<= MBUS_MD_in_0;
				SBUS_SD_out_1_reg	<= MBUS_MD_in_1;
				SBUS_SD_out_2_reg	<= MBUS_MD_in_2;
				SBUS_SD_out_3_reg	<= MBUS_MD_in_3;
				SBUS_SD_out_4_reg	<= MBUS_MD_in_4;
				SBUS_SD_out_5_reg	<= MBUS_MD_in_5;
				SBUS_SD_out_6_reg	<= MBUS_MD_in_6;
				SBUS_SD_out_7_reg	<= MBUS_MD_in_7;
			ELSE
				SBUS_wait_reg		<= '1';
				SBUS_SD_out_rdy_reg <= '0';
				SBUS_SD_out_0_reg	<= (OTHERS => '0');
				SBUS_SD_out_1_reg	<= (OTHERS => '0');
				SBUS_SD_out_2_reg	<= (OTHERS => '0');
				SBUS_SD_out_3_reg	<= (OTHERS => '0');
				SBUS_SD_out_4_reg	<= (OTHERS => '0');
				SBUS_SD_out_5_reg	<= (OTHERS => '0');
				SBUS_SD_out_6_reg	<= (OTHERS => '0');
				SBUS_SD_out_7_reg	<= (OTHERS => '0');
			END IF;
		END IF;
	END PROCESS;
	SBUS_wait		<= '1' WHEN trans_data = '0' AND response_active_reg = '0' ELSE
						write_q_full WHEN MReg_write = '1' ELSE SBUS_wait_reg;
	SBUS_SD_out_rdy <= SBUS_SD_out_rdy_reg;
	SBUS_SD_out_0	<= SBUS_SD_out_0_reg;
	SBUS_SD_out_1	<= SBUS_SD_out_1_reg;
	SBUS_SD_out_2	<= SBUS_SD_out_2_reg;
	SBUS_SD_out_3	<= SBUS_SD_out_3_reg;
	SBUS_SD_out_4	<= SBUS_SD_out_4_reg;
	SBUS_SD_out_5	<= SBUS_SD_out_5_reg;
	SBUS_SD_out_6	<= SBUS_SD_out_6_reg;
	SBUS_SD_out_7	<= SBUS_SD_out_7_reg;
	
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
			pop_q := write_q_count > 0 AND trans_data = '1' AND MReg_write = '1' AND MBUS_wait = '0';
			push_q := write_q_count < 2 AND trans_data = '1' AND MReg_write = '1' AND SBUS_SD_in_rdy = '1';
			IF pop_q AND push_q THEN
				IF write_q_count = 1 THEN
					write_q_0 <= SBUS_SD_in_0; write_q_1 <= SBUS_SD_in_1;
					write_q_2 <= SBUS_SD_in_2; write_q_3 <= SBUS_SD_in_3;
					write_q_4 <= SBUS_SD_in_4; write_q_5 <= SBUS_SD_in_5;
					write_q_6 <= SBUS_SD_in_6; write_q_7 <= SBUS_SD_in_7;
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
					write_q_0 <= SBUS_SD_in_0; write_q_1 <= SBUS_SD_in_1;
					write_q_2 <= SBUS_SD_in_2; write_q_3 <= SBUS_SD_in_3;
					write_q_4 <= SBUS_SD_in_4; write_q_5 <= SBUS_SD_in_5;
					write_q_6 <= SBUS_SD_in_6; write_q_7 <= SBUS_SD_in_7;
					write_q_count <= 1;
				ELSE
					write_q_b0 <= SBUS_SD_in_0; write_q_b1 <= SBUS_SD_in_1;
					write_q_b2 <= SBUS_SD_in_2; write_q_b3 <= SBUS_SD_in_3;
					write_q_b4 <= SBUS_SD_in_4; write_q_b5 <= SBUS_SD_in_5;
					write_q_b6 <= SBUS_SD_in_6; write_q_b7 <= SBUS_SD_in_7;
					write_q_count <= 2;
				END IF;
			END IF;
		END IF;
	END PROCESS;
	write_q_full <= '1' WHEN write_q_count = 2 ELSE '0';
	MBUS_MD_out_0 <= write_q_0 WHEN trans_data = '1' AND MReg_write = '1' AND write_q_count > 0 ELSE (OTHERS => '0');
	MBUS_MD_out_1 <= write_q_1 WHEN trans_data = '1' AND MReg_write = '1' AND write_q_count > 0 ELSE (OTHERS => '0');
	MBUS_MD_out_2 <= write_q_2 WHEN trans_data = '1' AND MReg_write = '1' AND write_q_count > 0 ELSE (OTHERS => '0');
	MBUS_MD_out_3 <= write_q_3 WHEN trans_data = '1' AND MReg_write = '1' AND write_q_count > 0 ELSE (OTHERS => '0');
	MBUS_MD_out_4 <= write_q_4 WHEN trans_data = '1' AND MReg_write = '1' AND write_q_count > 0 ELSE (OTHERS => '0');
	MBUS_MD_out_5 <= write_q_5 WHEN trans_data = '1' AND MReg_write = '1' AND write_q_count > 0 ELSE (OTHERS => '0');
	MBUS_MD_out_6 <= write_q_6 WHEN trans_data = '1' AND MReg_write = '1' AND write_q_count > 0 ELSE (OTHERS => '0');
	MBUS_MD_out_7 <= write_q_7 WHEN trans_data = '1' AND MReg_write = '1' AND write_q_count > 0 ELSE (OTHERS => '0');
	MBUS_MD_out_rdy <= '1' WHEN trans_data = '1' AND MReg_write = '1' AND write_q_count > 0 ELSE '0';


	MBUS_read			<=	MReg_read;
	MBUS_write			<=	MReg_write;
	MBUS_Add			<=	MReg_Add;
	MBUS_Cnt			<=	MReg_Cnt;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
end Behavioral;


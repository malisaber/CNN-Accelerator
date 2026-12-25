library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.ENV.ALL;
use work.MY_Pack_v2.ALL;

package MemoryHierarchyStress_Pkg is
	constant C_TRANSACTIONS : positive := 16;
	constant C_MIN_BEATS : positive := 128;
	constant C_MAX_BEATS : positive := 255;
	constant C_RESPONDER_STALL_PERIOD : positive := 128;
	constant C_RESPONDER_STALL_CYCLES : positive := 96;

	function target_vault(source_id, transaction_id : natural) return natural;
	function transaction_beats(source_id, transaction_id : natural) return positive;
	function request_address(target, source_id, transaction_id : natural)
		return std_logic_vector;
	function transaction_index_for_vault(target, slot : natural) return natural;
	function expected_word(source_id, transaction_id, beat, lane : natural)
		return std_logic_vector;
end package;

package body MemoryHierarchyStress_Pkg is
	function target_vault(source_id, transaction_id : natural) return natural is
		variable x : unsigned(31 downto 0);
		variable local_vault : natural;
		variable remote_vault : natural;
	begin
		local_vault := source_id / P_Number_of_Planes;
		x := to_unsigned((source_id + 1) * 65537 + (transaction_id + 1) * 104729 + 16#5A5A#, 32);
		x := x XOR shift_left(x, 13);
		x := x XOR shift_right(x, 17);
		x := x XOR shift_left(x, 5);
		IF to_integer(x MOD 20) /= 0 THEN
			RETURN local_vault;
		END IF;
		remote_vault := to_integer((x / 20) MOD 15);
		IF remote_vault >= local_vault THEN
			remote_vault := remote_vault + 1;
		END IF;
		RETURN remote_vault;
	END FUNCTION;

	function transaction_beats(source_id, transaction_id : natural) return positive is
		variable transaction_index : natural;
	begin
		-- The multiplier is coprime to 128, so all lengths 128 through 255
		-- occur evenly across the 1,024 producer/transaction pairs.
		transaction_index := source_id * C_TRANSACTIONS + transaction_id;
		return C_MIN_BEATS + ((transaction_index * 73 + 19) MOD 128);
	end FUNCTION;

	function request_address(target, source_id, transaction_id : natural)
		return std_logic_vector is
		variable offset : natural;
		variable slot : natural := 0;
	begin
		-- Compact each vault's actual destination set into private regions.
		-- A region is exactly large enough for a 255-beat burst.
		FOR sid IN 0 TO 63 LOOP
			FOR tid IN 0 TO C_TRANSACTIONS - 1 LOOP
				IF target_vault(sid, tid) = target AND
					(sid < source_id OR (sid = source_id AND tid < transaction_id)) THEN
					slot := slot + 1;
				END IF;
			END LOOP;
		END LOOP;
		offset := 16#100# + slot * C_MAX_BEATS * 8;
		return std_logic_vector(to_unsigned(target, 4)) &
			std_logic_vector(to_unsigned(offset, P_Phy_Add_size - 4));
	end FUNCTION;

	function expected_word(source_id, transaction_id, beat, lane : natural)
		return std_logic_vector is
		variable value : natural;
	begin
		value := (source_id * 257 + transaction_id * 67 + beat * 31 + lane * 7 + 16#1357#) MOD 65536;
		return std_logic_vector(to_unsigned(value, P_MEMH_word_size));
	end FUNCTION;

	function transaction_index_for_vault(target, slot : natural) return natural is
		variable rank : natural := 0;
	begin
		FOR sid IN 0 TO 63 LOOP
			FOR tid IN 0 TO C_TRANSACTIONS - 1 LOOP
				IF target_vault(sid, tid) = target THEN
					IF rank = slot THEN RETURN sid * C_TRANSACTIONS + tid; END IF;
					rank := rank + 1;
				END IF;
			END LOOP;
		END LOOP;
		RETURN 1024;
	END FUNCTION;
end package body;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.MY_Pack_v2.ALL;
use work.MemoryHierarchyStress_Pkg.ALL;

entity MemoryHierarchyWriteAgent is
	GENERIC (source_id : natural := 0);
	PORT (
		clk, rst : IN std_logic;
		native_ready, native_wait, native_ack : IN std_logic;
		native_push, native_read, native_write : OUT std_logic;
		native_add : OUT std_logic_vector(P_Phy_Add_size-1 DOWNTO 0);
		native_cnt : OUT std_logic_vector(P_Phy_Cnt_size-1 DOWNTO 0);
		native_data_wen : OUT std_logic;
		native_data_0, native_data_1, native_data_2, native_data_3 : OUT std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
		native_data_4, native_data_5, native_data_6, native_data_7 : OUT std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
		finished : OUT std_logic);
end entity;

architecture Test of MemoryHierarchyWriteAgent is
begin
	PROCESS
		variable addr : std_logic_vector(P_Phy_Add_size-1 DOWNTO 0);
		variable beats : positive;
	BEGIN
		native_push <= '0';
		native_read <= '0';
		native_write <= '0';
		native_add <= (OTHERS => '0');
		native_cnt <= (OTHERS => '0');
		native_data_wen <= '0';
		native_data_0 <= (OTHERS => '0'); native_data_1 <= (OTHERS => '0');
		native_data_2 <= (OTHERS => '0'); native_data_3 <= (OTHERS => '0');
		native_data_4 <= (OTHERS => '0'); native_data_5 <= (OTHERS => '0');
		native_data_6 <= (OTHERS => '0'); native_data_7 <= (OTHERS => '0');
		finished <= '0';
		WAIT UNTIL rst = '0';
		FOR t IN 0 TO C_TRANSACTIONS - 1 LOOP
			WHILE native_ready /= '1' LOOP WAIT UNTIL rising_edge(clk); END LOOP;
			beats := transaction_beats(source_id, t);
			addr := request_address(target_vault(source_id, t), source_id, t);
			native_add <= addr;
			native_cnt <= std_logic_vector(to_unsigned(beats * 8 - 1, P_Phy_Cnt_size));
			native_read <= '0';
			native_write <= '1';
			native_push <= '1';
			WAIT UNTIL rising_edge(clk); -- LMN master leaves idle and raises ack.
			native_push <= '0';
			WAIT UNTIL rising_edge(clk); -- request fields are captured in load.
			ASSERT native_ack = '1' REPORT "STA-equivalent request was not acknowledged" SEVERITY FAILURE;
			FOR beat IN 0 TO beats - 1 LOOP
				native_data_0 <= expected_word(source_id, t, beat, 0);
				native_data_1 <= expected_word(source_id, t, beat, 1);
				native_data_2 <= expected_word(source_id, t, beat, 2);
				native_data_3 <= expected_word(source_id, t, beat, 3);
				native_data_4 <= expected_word(source_id, t, beat, 4);
				native_data_5 <= expected_word(source_id, t, beat, 5);
				native_data_6 <= expected_word(source_id, t, beat, 6);
				native_data_7 <= expected_word(source_id, t, beat, 7);
				native_data_wen <= '1';
				LOOP
					WAIT UNTIL rising_edge(clk);
					EXIT WHEN native_wait = '0';
				END LOOP;
				native_data_wen <= '0';
			END LOOP;
			WHILE native_ready /= '1' LOOP WAIT UNTIL rising_edge(clk); END LOOP;
		END LOOP;
		native_write <= '0';
		finished <= '1';
		WAIT;
	END PROCESS;
END architecture;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.MY_Pack_v2.ALL;
use work.MemoryHierarchyStress_Pkg.ALL;

entity MemoryHierarchyReadAgent is
	GENERIC (source_id : natural := 0);
	PORT (
		clk, rst, enable : IN std_logic;
		native_ready, native_wait, native_ack : IN std_logic;
		native_push, native_read, native_write : OUT std_logic;
		native_add : OUT std_logic_vector(P_Phy_Add_size-1 DOWNTO 0);
		native_cnt : OUT std_logic_vector(P_Phy_Cnt_size-1 DOWNTO 0);
		native_data_rdy : IN std_logic;
		native_data_0, native_data_1, native_data_2, native_data_3 : IN std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
		native_data_4, native_data_5, native_data_6, native_data_7 : IN std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
		native_data_wen : OUT std_logic;
		native_data_in_0, native_data_in_1, native_data_in_2, native_data_in_3 : OUT std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
		native_data_in_4, native_data_in_5, native_data_in_6, native_data_in_7 : OUT std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
		finished : OUT std_logic);
end entity;

architecture Test of MemoryHierarchyReadAgent is
begin
	PROCESS
		variable addr : std_logic_vector(P_Phy_Add_size-1 DOWNTO 0);
		variable beat : natural;
		variable beats : positive;
	BEGIN
		native_push <= '0';
		native_read <= '0';
		native_write <= '0';
		native_add <= (OTHERS => '0');
		native_cnt <= (OTHERS => '0');
		native_data_wen <= '0';
		native_data_in_0 <= (OTHERS => '0'); native_data_in_1 <= (OTHERS => '0');
		native_data_in_2 <= (OTHERS => '0'); native_data_in_3 <= (OTHERS => '0');
		native_data_in_4 <= (OTHERS => '0'); native_data_in_5 <= (OTHERS => '0');
		native_data_in_6 <= (OTHERS => '0'); native_data_in_7 <= (OTHERS => '0');
		finished <= '0';
		WAIT UNTIL rst = '0';
		WAIT UNTIL enable = '1';
		FOR t IN 0 TO C_TRANSACTIONS - 1 LOOP
			WHILE native_ready /= '1' LOOP WAIT UNTIL rising_edge(clk); END LOOP;
			beats := transaction_beats(source_id, t);
			addr := request_address(target_vault(source_id, t), source_id, t);
			native_add <= addr;
			native_cnt <= std_logic_vector(to_unsigned(beats * 8 - 1, P_Phy_Cnt_size));
			native_read <= '1';
			native_write <= '0';
			native_push <= '1';
			WAIT UNTIL rising_edge(clk);
			native_push <= '0';
			WAIT UNTIL rising_edge(clk);
			ASSERT native_ack = '1' REPORT "UA-equivalent request was not acknowledged" SEVERITY FAILURE;
			beat := 0;
			WHILE beat < beats LOOP
				WAIT UNTIL rising_edge(clk);
				IF native_data_rdy = '1' THEN
					ASSERT native_data_0 = expected_word(source_id, t, beat, 0) REPORT "read lane 0 mismatch" SEVERITY FAILURE;
					ASSERT native_data_1 = expected_word(source_id, t, beat, 1) REPORT "read lane 1 mismatch" SEVERITY FAILURE;
					ASSERT native_data_2 = expected_word(source_id, t, beat, 2) REPORT "read lane 2 mismatch" SEVERITY FAILURE;
					ASSERT native_data_3 = expected_word(source_id, t, beat, 3) REPORT "read lane 3 mismatch" SEVERITY FAILURE;
					ASSERT native_data_4 = expected_word(source_id, t, beat, 4) REPORT "read lane 4 mismatch" SEVERITY FAILURE;
					ASSERT native_data_5 = expected_word(source_id, t, beat, 5) REPORT "read lane 5 mismatch" SEVERITY FAILURE;
					ASSERT native_data_6 = expected_word(source_id, t, beat, 6) REPORT "read lane 6 mismatch" SEVERITY FAILURE;
					ASSERT native_data_7 = expected_word(source_id, t, beat, 7) REPORT "read lane 7 mismatch" SEVERITY FAILURE;
					beat := beat + 1;
				END IF;
			END LOOP;
			WHILE native_ready /= '1' LOOP WAIT UNTIL rising_edge(clk); END LOOP;
		END LOOP;
		native_read <= '0';
		finished <= '1';
		WAIT;
	END PROCESS;
END architecture;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.ENV.ALL;
use work.MY_Pack_v2.ALL;
use work.MemoryHierarchyStress_Pkg.ALL;

entity MemoryHierarchyStress_tb is
end entity;

architecture Test of MemoryHierarchyStress_tb is
	type t_plane_bits is array (0 TO 15) OF Plane_std_logic;
	type t_plane_addresses is array (0 TO 15) OF Plane_std_logic_vector_Addr;
	type t_plane_counts is array (0 TO 15) OF Plane_std_logic_vector_Cont;
	type t_plane_words is array (0 TO 15) OF Plane_std_logic_vector_MEMD;
	type t_resp_state is (idle, active);
	type t_resp_states is array (0 TO 15) OF t_resp_state;
	type t_integer_array is array (0 TO 15) OF INTEGER;
	type t_vault_word_array is array (0 TO 15) OF std_logic_vector(P_MEMH_word_size-1 DOWNTO 0);
	type t_written_slots is array (0 TO 15) OF std_logic_vector(0 TO 1023);

	SIGNAL clk : std_logic := '0';
	SIGNAL rst : std_logic := '1';
	SIGNAL reads_enable : std_logic := '0';
	CONSTANT C_ALL_FINISHED : std_logic_vector(63 DOWNTO 0) := (OTHERS => '1');
	SIGNAL writes_finished : std_logic_vector(63 DOWNTO 0) := (OTHERS => '0');
	SIGNAL reads_finished : std_logic_vector(63 DOWNTO 0) := (OTHERS => '0');

	SIGNAL upa_ready, upa_wait, upa_push, upa_ack, upa_read, upa_write, upa_data_rdy, upa_data_wen : t_plane_bits;
	SIGNAL upa_add : t_plane_addresses;
	SIGNAL upa_cnt : t_plane_counts;
	SIGNAL upa_out_0, upa_out_1, upa_out_2, upa_out_3, upa_out_4, upa_out_5, upa_out_6, upa_out_7 : t_plane_words;
	SIGNAL upa_in_0, upa_in_1, upa_in_2, upa_in_3, upa_in_4, upa_in_5, upa_in_6, upa_in_7 : t_plane_words;

	SIGNAL sta_ready, sta_wait, sta_push, sta_ack, sta_read, sta_write, sta_data_rdy, sta_data_wen : t_plane_bits;
	SIGNAL sta_add : t_plane_addresses;
	SIGNAL sta_cnt : t_plane_counts;
	SIGNAL sta_in_0, sta_in_1, sta_in_2, sta_in_3, sta_in_4, sta_in_5, sta_in_6, sta_in_7 : t_plane_words;

	SIGNAL vcu_req, vcu_grant, vcu_done, vcu_wait, vcu_read, vcu_write, vcu_in_rdy, vcu_out_rdy : Unc_1D_array(15 DOWNTO 0);
	SIGNAL vcu_add : Unc_1D_P_Addr_array(15 DOWNTO 0);
	SIGNAL vcu_cnt : Unc_1D_P_Cont_array(15 DOWNTO 0);
	SIGNAL vcu_in_0, vcu_in_1, vcu_in_2, vcu_in_3, vcu_in_4, vcu_in_5, vcu_in_6, vcu_in_7 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL vcu_out_0, vcu_out_1, vcu_out_2, vcu_out_3, vcu_out_4, vcu_out_5, vcu_out_6, vcu_out_7 : Unc_1D_P_MEMD_array(15 DOWNTO 0);

	SIGNAL gmn_s_cs, gmn_s_done, gmn_s_wait, gmn_s_read, gmn_s_write, gmn_s_out_rdy, gmn_s_in_rdy : Unc_1D_array(15 DOWNTO 0);
	SIGNAL gmn_s_add : Unc_1D_P_Addr_array(15 DOWNTO 0);
	SIGNAL gmn_s_cnt : Unc_1D_P_Cont_array(15 DOWNTO 0);
	SIGNAL gmn_s_out_0, gmn_s_out_1, gmn_s_out_2, gmn_s_out_3, gmn_s_out_4, gmn_s_out_5, gmn_s_out_6, gmn_s_out_7 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL gmn_s_in_0, gmn_s_in_1, gmn_s_in_2, gmn_s_in_3, gmn_s_in_4, gmn_s_in_5, gmn_s_in_6, gmn_s_in_7 : Unc_1D_P_MEMD_array(15 DOWNTO 0);

	SIGNAL gmn_m_req, gmn_m_grant, gmn_m_done, gmn_m_wait, gmn_m_read, gmn_m_write, gmn_m_in_rdy, gmn_m_out_rdy : Unc_1D_array(15 DOWNTO 0);
	SIGNAL gmn_m_add : Unc_1D_P_Addr_array(15 DOWNTO 0);
	SIGNAL gmn_m_cnt : Unc_1D_P_Cont_array(15 DOWNTO 0);
	SIGNAL gmn_m_in_0, gmn_m_in_1, gmn_m_in_2, gmn_m_in_3, gmn_m_in_4, gmn_m_in_5, gmn_m_in_6, gmn_m_in_7 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL gmn_m_out_0, gmn_m_out_1, gmn_m_out_2, gmn_m_out_3, gmn_m_out_4, gmn_m_out_5, gmn_m_out_6, gmn_m_out_7 : Unc_1D_P_MEMD_array(15 DOWNTO 0);

	SIGNAL responder_state : t_resp_states := (OTHERS => idle);
	SIGNAL responder_is_write : Unc_1D_array(15 DOWNTO 0) := (OTHERS => '0');
	SIGNAL responder_transaction, responder_remaining, responder_total, vault_complete_count, gmn_accept_count : t_integer_array := (OTHERS => 0);
	SIGNAL vault_written : t_written_slots := (OTHERS => (OTHERS => '0'));
	SIGNAL cycle_count : NATURAL := 0;
	SIGNAL native_write_beats, source_gate_beats, destination_gate_beats, vault_write_beats : NATURAL := 0;
	SIGNAL responder_max_wait_run : NATURAL := 0;
BEGIN
	clk <= NOT clk AFTER 5 ns;

	GMN_U : ENTITY work.GMN
		PORT MAP (
			clk_w => clk, rst_w => rst,
			GMN_S_CS => gmn_s_cs, GMN_S_done => gmn_s_done, GMN_S_wait => gmn_s_wait,
			GMN_S_read => gmn_s_read, GMN_S_write => gmn_s_write, GMN_S_Add => gmn_s_add, GMN_S_Cnt => gmn_s_cnt,
			GMN_S_Dout_0 => gmn_s_out_0, GMN_S_Dout_1 => gmn_s_out_1, GMN_S_Dout_2 => gmn_s_out_2, GMN_S_Dout_3 => gmn_s_out_3,
			GMN_S_Dout_4 => gmn_s_out_4, GMN_S_Dout_5 => gmn_s_out_5, GMN_S_Dout_6 => gmn_s_out_6, GMN_S_Dout_7 => gmn_s_out_7,
			GMN_S_Dout_rdy => gmn_s_out_rdy,
			GMN_S_Din_0 => gmn_s_in_0, GMN_S_Din_1 => gmn_s_in_1, GMN_S_Din_2 => gmn_s_in_2, GMN_S_Din_3 => gmn_s_in_3,
			GMN_S_Din_4 => gmn_s_in_4, GMN_S_Din_5 => gmn_s_in_5, GMN_S_Din_6 => gmn_s_in_6, GMN_S_Din_7 => gmn_s_in_7,
			GMN_S_Din_rdy => gmn_s_in_rdy,
			GMN_M_req => gmn_m_req, GMN_M_grant => gmn_m_grant, GMN_M_done => gmn_m_done, GMN_M_wait => gmn_m_wait,
			GMN_M_read => gmn_m_read, GMN_M_write => gmn_m_write, GMN_M_Add => gmn_m_add, GMN_M_Cnt => gmn_m_cnt,
			GMN_M_Din_0 => gmn_m_in_0, GMN_M_Din_1 => gmn_m_in_1, GMN_M_Din_2 => gmn_m_in_2, GMN_M_Din_3 => gmn_m_in_3,
			GMN_M_Din_4 => gmn_m_in_4, GMN_M_Din_5 => gmn_m_in_5, GMN_M_Din_6 => gmn_m_in_6, GMN_M_Din_7 => gmn_m_in_7,
			GMN_M_Din_rdy => gmn_m_in_rdy,
			GMN_M_Dout_0 => gmn_m_out_0, GMN_M_Dout_1 => gmn_m_out_1, GMN_M_Dout_2 => gmn_m_out_2, GMN_M_Dout_3 => gmn_m_out_3,
			GMN_M_Dout_4 => gmn_m_out_4, GMN_M_Dout_5 => gmn_m_out_5, GMN_M_Dout_6 => gmn_m_out_6, GMN_M_Dout_7 => gmn_m_out_7,
			GMN_M_Dout_rdy => gmn_m_out_rdy);

	LMN_GEN : FOR i IN 0 TO 15 GENERATE
		LMN_U : ENTITY work.LMN
			GENERIC MAP (LMN_ROW_POS => i / 4, LMN_COL_POS => i MOD 4)
			PORT MAP (
				clk => clk, rst => rst,
				NAT_UPA_ready => upa_ready(i), NAT_UPA_wait => upa_wait(i), NAT_UPA_push => upa_push(i), NAT_UPA_ack => upa_ack(i),
				NAT_UPA_read => upa_read(i), NAT_UPA_write => upa_write(i), NAT_UPA_Add => upa_add(i), NAT_UPA_Cnt => upa_cnt(i),
				NAT_UPA_data_out_0 => upa_out_0(i), NAT_UPA_data_out_1 => upa_out_1(i), NAT_UPA_data_out_2 => upa_out_2(i), NAT_UPA_data_out_3 => upa_out_3(i),
				NAT_UPA_data_out_4 => upa_out_4(i), NAT_UPA_data_out_5 => upa_out_5(i), NAT_UPA_data_out_6 => upa_out_6(i), NAT_UPA_data_out_7 => upa_out_7(i),
				NAT_UPA_data_rdy => upa_data_rdy(i),
				NAT_UPA_data_in_0 => upa_in_0(i), NAT_UPA_data_in_1 => upa_in_1(i), NAT_UPA_data_in_2 => upa_in_2(i), NAT_UPA_data_in_3 => upa_in_3(i),
				NAT_UPA_data_in_4 => upa_in_4(i), NAT_UPA_data_in_5 => upa_in_5(i), NAT_UPA_data_in_6 => upa_in_6(i), NAT_UPA_data_in_7 => upa_in_7(i),
				NAT_UPA_data_wen => upa_data_wen(i),
				NAT_STA_ready => sta_ready(i), NAT_STA_wait => sta_wait(i), NAT_STA_push => sta_push(i), NAT_STA_ack => sta_ack(i),
				NAT_STA_read => sta_read(i), NAT_STA_write => sta_write(i), NAT_STA_Add => sta_add(i), NAT_STA_Cnt => sta_cnt(i),
				NAT_STA_data_out_0 => OPEN, NAT_STA_data_out_1 => OPEN, NAT_STA_data_out_2 => OPEN, NAT_STA_data_out_3 => OPEN,
				NAT_STA_data_out_4 => OPEN, NAT_STA_data_out_5 => OPEN, NAT_STA_data_out_6 => OPEN, NAT_STA_data_out_7 => OPEN,
				NAT_STA_data_rdy => OPEN,
				NAT_STA_data_in_0 => sta_in_0(i), NAT_STA_data_in_1 => sta_in_1(i), NAT_STA_data_in_2 => sta_in_2(i), NAT_STA_data_in_3 => sta_in_3(i),
				NAT_STA_data_in_4 => sta_in_4(i), NAT_STA_data_in_5 => sta_in_5(i), NAT_STA_data_in_6 => sta_in_6(i), NAT_STA_data_in_7 => sta_in_7(i),
				NAT_STA_data_wen => sta_data_wen(i),
				NAT_MPEU_ready => OPEN, NAT_MPEU_wait => OPEN, NAT_MPEU_push => '0', NAT_MPEU_ack => OPEN,
				NAT_MPEU_read => '0', NAT_MPEU_write => '0', NAT_MPEU_Add => (OTHERS => '0'), NAT_MPEU_Cnt => (OTHERS => '0'),
				NAT_MPEU_data_out_0 => OPEN, NAT_MPEU_data_out_1 => OPEN, NAT_MPEU_data_out_2 => OPEN, NAT_MPEU_data_out_3 => OPEN,
				NAT_MPEU_data_out_4 => OPEN, NAT_MPEU_data_out_5 => OPEN, NAT_MPEU_data_out_6 => OPEN, NAT_MPEU_data_out_7 => OPEN,
				NAT_MPEU_data_rdy => OPEN,
				NAT_MPEU_data_in_0 => (OTHERS => '0'), NAT_MPEU_data_in_1 => (OTHERS => '0'),
				NAT_MPEU_data_in_2 => (OTHERS => '0'), NAT_MPEU_data_in_3 => (OTHERS => '0'),
				NAT_MPEU_data_in_4 => (OTHERS => '0'), NAT_MPEU_data_in_5 => (OTHERS => '0'),
				NAT_MPEU_data_in_6 => (OTHERS => '0'), NAT_MPEU_data_in_7 => (OTHERS => '0'), NAT_MPEU_data_wen => '0',
				OGM_2VCU_req => vcu_req(i), OGM_2VCU_grant => vcu_grant(i), OGM_2VCU_done => vcu_done(i), OGM_2VCU_wait => vcu_wait(i),
				OGM_2VCU_read => vcu_read(i), OGM_2VCU_write => vcu_write(i), OGM_2VCU_Add => vcu_add(i), OGM_2VCU_Cnt => vcu_cnt(i),
				OGM_2VCU_MD_in_0 => vcu_in_0(i), OGM_2VCU_MD_in_1 => vcu_in_1(i), OGM_2VCU_MD_in_2 => vcu_in_2(i), OGM_2VCU_MD_in_3 => vcu_in_3(i),
				OGM_2VCU_MD_in_4 => vcu_in_4(i), OGM_2VCU_MD_in_5 => vcu_in_5(i), OGM_2VCU_MD_in_6 => vcu_in_6(i), OGM_2VCU_MD_in_7 => vcu_in_7(i),
				OGM_2VCU_MD_in_rdy => vcu_in_rdy(i),
				OGM_2VCU_MD_out_0 => vcu_out_0(i), OGM_2VCU_MD_out_1 => vcu_out_1(i), OGM_2VCU_MD_out_2 => vcu_out_2(i), OGM_2VCU_MD_out_3 => vcu_out_3(i),
				OGM_2VCU_MD_out_4 => vcu_out_4(i), OGM_2VCU_MD_out_5 => vcu_out_5(i), OGM_2VCU_MD_out_6 => vcu_out_6(i), OGM_2VCU_MD_out_7 => vcu_out_7(i),
				OGM_2VCU_MD_out_rdy => vcu_out_rdy(i),
				OGM_2GMN_req => gmn_m_req(i), OGM_2GMN_grant => gmn_m_grant(i), OGM_2GMN_done => gmn_m_done(i), OGM_2GMN_wait => gmn_m_wait(i),
				OGM_2GMN_read => gmn_m_read(i), OGM_2GMN_write => gmn_m_write(i), OGM_2GMN_Add => gmn_m_add(i), OGM_2GMN_Cnt => gmn_m_cnt(i),
				OGM_2GMN_MD_in_0 => gmn_m_out_0(i), OGM_2GMN_MD_in_1 => gmn_m_out_1(i), OGM_2GMN_MD_in_2 => gmn_m_out_2(i), OGM_2GMN_MD_in_3 => gmn_m_out_3(i),
				OGM_2GMN_MD_in_4 => gmn_m_out_4(i), OGM_2GMN_MD_in_5 => gmn_m_out_5(i), OGM_2GMN_MD_in_6 => gmn_m_out_6(i), OGM_2GMN_MD_in_7 => gmn_m_out_7(i),
				OGM_2GMN_MD_in_rdy => gmn_m_out_rdy(i),
				OGM_2GMN_MD_out_0 => gmn_m_in_0(i), OGM_2GMN_MD_out_1 => gmn_m_in_1(i), OGM_2GMN_MD_out_2 => gmn_m_in_2(i), OGM_2GMN_MD_out_3 => gmn_m_in_3(i),
				OGM_2GMN_MD_out_4 => gmn_m_in_4(i), OGM_2GMN_MD_out_5 => gmn_m_in_5(i), OGM_2GMN_MD_out_6 => gmn_m_in_6(i), OGM_2GMN_MD_out_7 => gmn_m_in_7(i),
				OGM_2GMN_MD_out_rdy => gmn_m_in_rdy(i),
				IGM_2GMN_CS => gmn_s_cs(i), IGM_2GMN_done => gmn_s_done(i), IGM_2GMN_wait => gmn_s_wait(i),
				IGM_2GMN_read => gmn_s_read(i), IGM_2GMN_write => gmn_s_write(i), IGM_2GMN_Add => gmn_s_add(i), IGM_2GMN_Cnt => gmn_s_cnt(i),
				IGM_2GMN_SD_out_0 => gmn_s_in_0(i), IGM_2GMN_SD_out_1 => gmn_s_in_1(i), IGM_2GMN_SD_out_2 => gmn_s_in_2(i), IGM_2GMN_SD_out_3 => gmn_s_in_3(i),
				IGM_2GMN_SD_out_4 => gmn_s_in_4(i), IGM_2GMN_SD_out_5 => gmn_s_in_5(i), IGM_2GMN_SD_out_6 => gmn_s_in_6(i), IGM_2GMN_SD_out_7 => gmn_s_in_7(i),
				IGM_2GMN_SD_out_rdy => gmn_s_in_rdy(i),
				IGM_2GMN_SD_in_0 => gmn_s_out_0(i), IGM_2GMN_SD_in_1 => gmn_s_out_1(i), IGM_2GMN_SD_in_2 => gmn_s_out_2(i), IGM_2GMN_SD_in_3 => gmn_s_out_3(i),
				IGM_2GMN_SD_in_4 => gmn_s_out_4(i), IGM_2GMN_SD_in_5 => gmn_s_out_5(i), IGM_2GMN_SD_in_6 => gmn_s_out_6(i), IGM_2GMN_SD_in_7 => gmn_s_out_7(i),
				IGM_2GMN_SD_in_rdy => gmn_s_out_rdy(i),
				TR_start => '0', TR_ready => OPEN, TR_R_Add => (OTHERS => '0'), TR_R_Cnt => (OTHERS => '0'),
				TR_W_Add => (OTHERS => '0'), TR_W_Cnt => (OTHERS => '0'));

		PLANE_GEN : FOR p IN 0 TO P_Number_of_Planes - 1 GENERATE
			constant sid : natural := i * P_Number_of_Planes + p;
		BEGIN
			WRITE_AGENT : ENTITY work.MemoryHierarchyWriteAgent
				GENERIC MAP (source_id => sid)
				PORT MAP (
					clk => clk, rst => rst, native_ready => sta_ready(i)(p), native_wait => sta_wait(i)(p), native_ack => sta_ack(i)(p),
					native_push => sta_push(i)(p), native_read => sta_read(i)(p), native_write => sta_write(i)(p),
					native_add => sta_add(i)(p), native_cnt => sta_cnt(i)(p), native_data_wen => sta_data_wen(i)(p),
					native_data_0 => sta_in_0(i)(p), native_data_1 => sta_in_1(i)(p), native_data_2 => sta_in_2(i)(p), native_data_3 => sta_in_3(i)(p),
					native_data_4 => sta_in_4(i)(p), native_data_5 => sta_in_5(i)(p), native_data_6 => sta_in_6(i)(p), native_data_7 => sta_in_7(i)(p),
					finished => writes_finished(sid));
			READ_AGENT : ENTITY work.MemoryHierarchyReadAgent
				GENERIC MAP (source_id => sid)
				PORT MAP (
					clk => clk, rst => rst, enable => reads_enable, native_ready => upa_ready(i)(p), native_wait => upa_wait(i)(p), native_ack => upa_ack(i)(p),
					native_push => upa_push(i)(p), native_read => upa_read(i)(p), native_write => upa_write(i)(p),
					native_add => upa_add(i)(p), native_cnt => upa_cnt(i)(p), native_data_rdy => upa_data_rdy(i)(p), native_data_wen => upa_data_wen(i)(p),
					native_data_0 => upa_out_0(i)(p), native_data_1 => upa_out_1(i)(p), native_data_2 => upa_out_2(i)(p), native_data_3 => upa_out_3(i)(p),
					native_data_4 => upa_out_4(i)(p), native_data_5 => upa_out_5(i)(p), native_data_6 => upa_out_6(i)(p), native_data_7 => upa_out_7(i)(p),
				native_data_in_0 => upa_in_0(i)(p), native_data_in_1 => upa_in_1(i)(p), native_data_in_2 => upa_in_2(i)(p), native_data_in_3 => upa_in_3(i)(p),
				native_data_in_4 => upa_in_4(i)(p), native_data_in_5 => upa_in_5(i)(p), native_data_in_6 => upa_in_6(i)(p), native_data_in_7 => upa_in_7(i)(p),
					finished => reads_finished(sid));
		END GENERATE;
	END GENERATE;

	-- The GMN routes by the high address nibble to one of these 16 LMNs;
	-- each destination LMN's VCU-facing gate terminates the external access.
	GMN_Monitor : PROCESS (clk)
		VARIABLE was_accepted : Unc_1D_array(15 DOWNTO 0) := (OTHERS => '0');
	BEGIN
		IF rising_edge(clk) THEN
			IF rst = '1' THEN
				gmn_accept_count <= (OTHERS => 0);
				was_accepted := (OTHERS => '0');
			ELSE
				FOR i IN 0 TO 15 LOOP
					IF gmn_m_req(i) = '1' AND gmn_m_grant(i) = '1' AND was_accepted(i) = '0' THEN
						gmn_accept_count(i) <= gmn_accept_count(i) + 1;
					END IF;
					was_accepted(i) := gmn_m_req(i) AND gmn_m_grant(i);
				END LOOP;
			END IF;
		END IF;
	END PROCESS;

	Beat_Monitor : PROCESS (clk)
		variable native_count, source_count, destination_count : natural := 0;
	BEGIN
		IF rising_edge(clk) THEN
			IF rst = '1' THEN
				native_count := 0; source_count := 0; destination_count := 0;
				native_write_beats <= 0; source_gate_beats <= 0; destination_gate_beats <= 0;
			ELSE
				FOR i IN 0 TO 15 LOOP
					FOR p IN 0 TO P_Number_of_Planes - 1 LOOP
						IF sta_data_wen(i)(p) = '1' AND sta_wait(i)(p) = '0' THEN native_count := native_count + 1; END IF;
					END LOOP;
					-- Count accepted beats only when the payload-valid and wait handshake agree.
					IF gmn_m_in_rdy(i) = '1' AND gmn_m_write(i) = '1' AND gmn_m_wait(i) = '0' THEN source_count := source_count + 1; END IF;
					IF gmn_s_out_rdy(i) = '1' AND gmn_s_write(i) = '1' AND gmn_s_cs(i) = '1' AND gmn_s_wait(i) = '0' THEN destination_count := destination_count + 1; END IF;
				END LOOP;
				native_write_beats <= native_count;
				source_gate_beats <= source_count;
				destination_gate_beats <= destination_count;
			END IF;
		END IF;
	END PROCESS;

	-- One simple, independently stalled vault responder per LMN.
	Vaults : PROCESS (ALL)
		variable beat_index : natural;
	BEGIN
		FOR i IN 0 TO 15 LOOP
			vcu_grant(i) <= '0';
			vcu_done(i) <= '0';
			vcu_wait(i) <= '1';
			vcu_in_rdy(i) <= '0';
			vcu_in_0(i) <= (OTHERS => '0'); vcu_in_1(i) <= (OTHERS => '0');
			vcu_in_2(i) <= (OTHERS => '0'); vcu_in_3(i) <= (OTHERS => '0');
			vcu_in_4(i) <= (OTHERS => '0'); vcu_in_5(i) <= (OTHERS => '0');
			vcu_in_6(i) <= (OTHERS => '0'); vcu_in_7(i) <= (OTHERS => '0');
			IF responder_state(i) = idle THEN
				IF vcu_req(i) = '1' THEN vcu_grant(i) <= '1'; END IF;
			ELSIF responder_state(i) = active THEN
				IF ((cycle_count + i * 37) MOD C_RESPONDER_STALL_PERIOD) >= C_RESPONDER_STALL_CYCLES THEN
					vcu_wait(i) <= '0';
					IF responder_is_write(i) = '0' THEN
						vcu_in_rdy(i) <= '1';
						beat_index := responder_total(i) - responder_remaining(i);
						vcu_in_0(i) <= expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 0);
						vcu_in_1(i) <= expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 1);
						vcu_in_2(i) <= expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 2);
						vcu_in_3(i) <= expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 3);
						vcu_in_4(i) <= expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 4);
						vcu_in_5(i) <= expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 5);
						vcu_in_6(i) <= expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 6);
						vcu_in_7(i) <= expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 7);
						IF responder_remaining(i) = 1 THEN vcu_done(i) <= '1'; END IF;
					ELSIF vcu_out_rdy(i) = '1' THEN
						IF responder_remaining(i) = 1 THEN vcu_done(i) <= '1'; END IF;
					END IF;
				END IF;
			END IF;
		END LOOP;
	END PROCESS;

	Vault_state : PROCESS (clk)
		variable beats : natural;
		variable slot : natural;
		variable address_target : natural;
		variable transaction_index : natural;
		variable beat_index : natural;
		variable stored_beats : natural := 0;
		variable current_wait_run : t_integer_array := (OTHERS => 0);
		variable max_wait_run : natural := 0;
		variable stalled_valid : Unc_1D_array(15 DOWNTO 0) := (OTHERS => '0');
		variable stalled_0, stalled_1, stalled_2, stalled_3 : t_vault_word_array := (OTHERS => (OTHERS => '0'));
		variable stalled_4, stalled_5, stalled_6, stalled_7 : t_vault_word_array := (OTHERS => (OTHERS => '0'));
	BEGIN
		IF rising_edge(clk) THEN
			IF rst = '1' THEN
				responder_state <= (OTHERS => idle);
				responder_is_write <= (OTHERS => '0');
				responder_transaction <= (OTHERS => 0);
				responder_remaining <= (OTHERS => 0);
				responder_total <= (OTHERS => 0);
				vault_written <= (OTHERS => (OTHERS => '0'));
				vault_complete_count <= (OTHERS => 0);
				stored_beats := 0;
				current_wait_run := (OTHERS => 0);
				max_wait_run := 0;
				stalled_valid := (OTHERS => '0');
				vault_write_beats <= 0;
				responder_max_wait_run <= 0;
				cycle_count <= 0;
			ELSE
				cycle_count <= cycle_count + 1;
				FOR i IN 0 TO 15 LOOP
					IF stalled_valid(i) = '1' THEN
						ASSERT vcu_out_rdy(i) = '1' AND vcu_out_0(i) = stalled_0(i) AND vcu_out_1(i) = stalled_1(i) AND
							vcu_out_2(i) = stalled_2(i) AND vcu_out_3(i) = stalled_3(i) AND vcu_out_4(i) = stalled_4(i) AND
							vcu_out_5(i) = stalled_5(i) AND vcu_out_6(i) = stalled_6(i) AND vcu_out_7(i) = stalled_7(i)
							REPORT "vault write payload changed or valid dropped while responder wait was asserted" SEVERITY FAILURE;
					END IF;
					IF responder_state(i) = active AND responder_is_write(i) = '1' AND vcu_wait(i) = '1' AND vcu_out_rdy(i) = '1' THEN
						IF stalled_valid(i) = '0' THEN
							stalled_0(i) := vcu_out_0(i); stalled_1(i) := vcu_out_1(i);
							stalled_2(i) := vcu_out_2(i); stalled_3(i) := vcu_out_3(i);
							stalled_4(i) := vcu_out_4(i); stalled_5(i) := vcu_out_5(i);
							stalled_6(i) := vcu_out_6(i); stalled_7(i) := vcu_out_7(i);
							stalled_valid(i) := '1';
						END IF;
					ELSE
						stalled_valid(i) := '0';
					END IF;
					IF responder_state(i) = active AND vcu_wait(i) = '1' THEN
						current_wait_run(i) := current_wait_run(i) + 1;
						IF current_wait_run(i) > max_wait_run THEN max_wait_run := current_wait_run(i); END IF;
					ELSE
						current_wait_run(i) := 0;
					END IF;
					IF responder_state(i) = idle AND vcu_req(i) = '1' AND vcu_grant(i) = '1' THEN
						ASSERT vcu_read(i) /= vcu_write(i) REPORT "vault request must be exactly read or write" SEVERITY FAILURE;
						beats := (to_integer(unsigned(vcu_cnt(i))) + 1) / 8;
						ASSERT beats >= C_MIN_BEATS AND beats <= C_MAX_BEATS REPORT "unexpected burst length at dummy vault" SEVERITY FAILURE;
						address_target := to_integer(unsigned(vcu_add(i)(P_Phy_Add_size-1 DOWNTO P_Phy_Add_size-4)));
						slot := (to_integer(unsigned(vcu_add(i)(P_Phy_Add_size-5 DOWNTO 0))) - 16#100#) / (C_MAX_BEATS * 8);
						transaction_index := transaction_index_for_vault(address_target, slot);
						ASSERT transaction_index < 1024 REPORT "vault address did not decode to a planned transaction" SEVERITY FAILURE;
						ASSERT address_target = i
							REPORT "vault route mismatch: source LMN=" & INTEGER'IMAGE(transaction_index / C_TRANSACTIONS / P_Number_of_Planes) &
								", transaction=" & INTEGER'IMAGE(transaction_index MOD C_TRANSACTIONS) &
								", address target LMN=" & INTEGER'IMAGE(address_target) &
								", actual vault LMN=" & INTEGER'IMAGE(i) & ", address=" & TO_HSTRING(vcu_add(i)) SEVERITY FAILURE;
						IF vcu_read(i) = '1' THEN
							ASSERT vault_written(i)(transaction_index) = '1'
								REPORT "read transaction arrived before its matching write completed" SEVERITY FAILURE;
						END IF;
						responder_state(i) <= active;
						responder_is_write(i) <= vcu_write(i);
						responder_transaction(i) <= transaction_index;
						responder_remaining(i) <= beats;
						responder_total(i) <= beats;
					ELSIF responder_state(i) = active AND vcu_wait(i) = '0' THEN
						IF responder_is_write(i) = '1' AND vcu_out_rdy(i) = '1' THEN
							stored_beats := stored_beats + 1;
							beat_index := responder_total(i) - responder_remaining(i);
							ASSERT vcu_out_0(i) = expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 0)
								REPORT "vault write lane 0 mismatch: vault=" & INTEGER'IMAGE(i) & ", tx=" & INTEGER'IMAGE(responder_transaction(i)) &
								", beat=" & INTEGER'IMAGE(beat_index) & ", addr=" & TO_HSTRING(vcu_add(i)) &
								", got=" & TO_HSTRING(vcu_out_0(i)) & ", expected=" & TO_HSTRING(expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 0)) SEVERITY FAILURE;
							ASSERT vcu_out_1(i) = expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 1) REPORT "vault write lane 1 mismatch" SEVERITY FAILURE;
							ASSERT vcu_out_2(i) = expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 2) REPORT "vault write lane 2 mismatch" SEVERITY FAILURE;
							ASSERT vcu_out_3(i) = expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 3) REPORT "vault write lane 3 mismatch" SEVERITY FAILURE;
							ASSERT vcu_out_4(i) = expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 4) REPORT "vault write lane 4 mismatch" SEVERITY FAILURE;
							ASSERT vcu_out_5(i) = expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 5) REPORT "vault write lane 5 mismatch" SEVERITY FAILURE;
							ASSERT vcu_out_6(i) = expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 6) REPORT "vault write lane 6 mismatch" SEVERITY FAILURE;
							ASSERT vcu_out_7(i) = expected_word(responder_transaction(i) / C_TRANSACTIONS, responder_transaction(i) MOD C_TRANSACTIONS, beat_index, 7) REPORT "vault write lane 7 mismatch" SEVERITY FAILURE;
							IF vcu_done(i) = '1' THEN
								responder_state(i) <= idle;
								vault_complete_count(i) <= vault_complete_count(i) + 1;
								vault_written(i)(responder_transaction(i)) <= '1';
							ELSE
								responder_remaining(i) <= responder_remaining(i) - 1;
							END IF;
						ELSIF responder_is_write(i) = '0' AND vcu_in_rdy(i) = '1' THEN
							IF vcu_done(i) = '1' THEN
								responder_state(i) <= idle;
								vault_complete_count(i) <= vault_complete_count(i) + 1;
							ELSE
								responder_remaining(i) <= responder_remaining(i) - 1;
							END IF;
						END IF;
					END IF;
				END LOOP;
				vault_write_beats <= stored_beats;
				responder_max_wait_run <= max_wait_run;
			END IF;
		END IF;
	END PROCESS;

	Test_control : PROCESS
		variable remote_count : natural := 0;
		variable remote_beats : natural := 0;
		variable completed_count : natural := 0;
		variable gmn_count : natural := 0;
		variable total_beats : natural := 0;
		variable min_beats : natural := C_MAX_BEATS;
		variable max_beats : natural := 0;
		variable beats : positive;
		variable target : natural;
		variable target_slots : t_integer_array := (OTHERS => 0);
	BEGIN
		WAIT FOR 100 ns;
		rst <= '0';
		WAIT UNTIL writes_finished = C_ALL_FINISHED;
		reads_enable <= '1';
		WAIT UNTIL reads_finished = C_ALL_FINISHED;
		WAIT FOR 100 ns;
		FOR source IN 0 TO 63 LOOP
			FOR t IN 0 TO C_TRANSACTIONS - 1 LOOP
				beats := transaction_beats(source, t);
				target := target_vault(source, t);
				target_slots(target) := target_slots(target) + 1;
				total_beats := total_beats + beats;
				IF beats < min_beats THEN min_beats := beats; END IF;
				IF beats > max_beats THEN max_beats := beats; END IF;
				IF target /= source / P_Number_of_Planes THEN
					remote_count := remote_count + 1;
					remote_beats := remote_beats + beats;
				END IF;
			END LOOP;
		END LOOP;
		FOR i IN 0 TO 15 LOOP
			completed_count := completed_count + vault_complete_count(i);
			gmn_count := gmn_count + gmn_accept_count(i);
		END LOOP;
		ASSERT remote_count > 0 REPORT "deterministic 5% routing generated no remote requests" SEVERITY FAILURE;
		ASSERT min_beats = C_MIN_BEATS AND max_beats = C_MAX_BEATS REPORT "burst generator did not cover the requested 128-to-255 beat range" SEVERITY FAILURE;
		FOR i IN 0 TO 15 LOOP
			ASSERT target_slots(i) <= 128 REPORT "dummy vault address allocation exceeded its 128 transaction slots" SEVERITY FAILURE;
		END LOOP;
		ASSERT completed_count = 2 * 64 * C_TRANSACTIONS REPORT "dummy vault completion count shows lost or duplicated transactions" SEVERITY FAILURE;
		ASSERT native_write_beats = total_beats REPORT "native STA beat count does not match planned write traffic" SEVERITY FAILURE;
		ASSERT vault_write_beats = total_beats REPORT "dummy vault write beat count does not match planned traffic" SEVERITY FAILURE;
		ASSERT responder_max_wait_run >= C_RESPONDER_STALL_CYCLES
			REPORT "responder did not exercise the requested long wait interval" SEVERITY FAILURE;
		ASSERT source_gate_beats = remote_beats REPORT "source GMN write beat count mismatch: observed=" & INTEGER'IMAGE(source_gate_beats) & ", expected=" & INTEGER'IMAGE(remote_beats) SEVERITY FAILURE;
		ASSERT destination_gate_beats = remote_beats REPORT "destination GMN write beat count mismatch: observed=" & INTEGER'IMAGE(destination_gate_beats) & ", expected=" & INTEGER'IMAGE(remote_beats) SEVERITY FAILURE;
		-- Every remote source/transaction pair is exercised once by the writer
		-- and once by the reader.
		ASSERT gmn_count = 2 * remote_count REPORT "GMN grant count mismatch: observed=" & INTEGER'IMAGE(gmn_count) & ", expected=" & INTEGER'IMAGE(2 * remote_count) SEVERITY FAILURE;
		REPORT "PASS: 64 STA-equivalent writers and 64 UA-equivalent readers completed 128-to-255-beat traffic through 16 LMNs, gates, GMN, and vault responders." SEVERITY NOTE;
		REPORT "Burst beat range: " & INTEGER'IMAGE(min_beats) & ".." & INTEGER'IMAGE(max_beats) & "; write beats: " & INTEGER'IMAGE(total_beats) & "; remote pairs: " & INTEGER'IMAGE(remote_count) & "; external transactions: " & INTEGER'IMAGE(completed_count) & "; longest responder wait: " & INTEGER'IMAGE(responder_max_wait_run) & " cycles" SEVERITY NOTE;
		FINISH(0);
		WAIT;
	END PROCESS;

	Timeout : PROCESS
		variable finished_w : natural := 0;
		variable finished_r : natural := 0;
		variable active_vaults : natural := 0;
		variable lmn : natural;
		variable plane : natural;
	BEGIN
		WAIT FOR 3 ms;
		FOR i IN writes_finished'RANGE LOOP
			IF writes_finished(i) = '1' THEN finished_w := finished_w + 1; END IF;
			IF reads_finished(i) = '1' THEN finished_r := finished_r + 1; END IF;
		END LOOP;
		REPORT "diagnostic: finished writers=" & INTEGER'IMAGE(finished_w) & ", readers=" & INTEGER'IMAGE(finished_r) SEVERITY NOTE;
		FOR sid IN writes_finished'RANGE LOOP
			IF writes_finished(sid) = '0' THEN
				lmn := sid / P_Number_of_Planes;
				plane := sid MOD P_Number_of_Planes;
				REPORT "diagnostic: pending writer=" & INTEGER'IMAGE(sid) & " ready/ack/wait/push/data_wen=" &
					std_logic'IMAGE(sta_ready(lmn)(plane)) & "/" & std_logic'IMAGE(sta_ack(lmn)(plane)) & "/" &
					std_logic'IMAGE(sta_wait(lmn)(plane)) & "/" & std_logic'IMAGE(sta_push(lmn)(plane)) & "/" &
					std_logic'IMAGE(sta_data_wen(lmn)(plane)) & " address/count=" & to_hstring(sta_add(lmn)(plane)) & "/" &
					to_hstring(sta_cnt(lmn)(plane)) SEVERITY NOTE;
			END IF;
		END LOOP;
		FOR i IN 0 TO 15 LOOP
			IF responder_state(i) = active THEN active_vaults := active_vaults + 1; END IF;
			IF responder_state(i) = active THEN REPORT "diagnostic: vault " & INTEGER'IMAGE(i) & " is_write/rem/ready/wait/gmn_s_ready=" & std_logic'IMAGE(responder_is_write(i)) & "/" & INTEGER'IMAGE(responder_remaining(i)) & "/" & std_logic'IMAGE(vcu_out_rdy(i)) & "/" & std_logic'IMAGE(vcu_wait(i)) & "/" & std_logic'IMAGE(gmn_s_out_rdy(i)) SEVERITY NOTE; END IF;
			IF gmn_s_cs(i) = '1' THEN REPORT "diagnostic: GMN selected destination " & INTEGER'IMAGE(i) & " address=" & to_hstring(gmn_s_add(i)) & " done/wait=" & std_logic'IMAGE(gmn_s_done(i)) & "/" & std_logic'IMAGE(gmn_s_wait(i)) SEVERITY NOTE; END IF;
			IF gmn_m_req(i) = '1' OR gmn_m_grant(i) = '1' OR gmn_m_done(i) = '1' THEN
				REPORT "diagnostic: GMN master " & INTEGER'IMAGE(i) & " req/grant/done/wait/address=" &
					std_logic'IMAGE(gmn_m_req(i)) & "/" & std_logic'IMAGE(gmn_m_grant(i)) & "/" &
					std_logic'IMAGE(gmn_m_done(i)) & "/" & std_logic'IMAGE(gmn_m_wait(i)) & "/" &
					to_hstring(gmn_m_add(i)) SEVERITY NOTE;
			END IF;
		END LOOP;
		REPORT "diagnostic: active external responders=" & INTEGER'IMAGE(active_vaults) SEVERITY NOTE;
		REPORT "diagnostic: beat totals native/sourceGMN/destGMN/vault=" & INTEGER'IMAGE(native_write_beats) & "/" & INTEGER'IMAGE(source_gate_beats) & "/" & INTEGER'IMAGE(destination_gate_beats) & "/" & INTEGER'IMAGE(vault_write_beats) SEVERITY NOTE;
		REPORT "diagnostic: GMN source ready vectors: " & std_logic'IMAGE(gmn_m_in_rdy(0)) & std_logic'IMAGE(gmn_m_in_rdy(1)) & std_logic'IMAGE(gmn_m_in_rdy(2)) & std_logic'IMAGE(gmn_m_in_rdy(3)) & std_logic'IMAGE(gmn_m_in_rdy(4)) & std_logic'IMAGE(gmn_m_in_rdy(5)) & std_logic'IMAGE(gmn_m_in_rdy(6)) & std_logic'IMAGE(gmn_m_in_rdy(7)) & std_logic'IMAGE(gmn_m_in_rdy(8)) & std_logic'IMAGE(gmn_m_in_rdy(9)) & std_logic'IMAGE(gmn_m_in_rdy(10)) & std_logic'IMAGE(gmn_m_in_rdy(11)) & std_logic'IMAGE(gmn_m_in_rdy(12)) & std_logic'IMAGE(gmn_m_in_rdy(13)) & std_logic'IMAGE(gmn_m_in_rdy(14)) & std_logic'IMAGE(gmn_m_in_rdy(15)) SEVERITY NOTE;
		ASSERT FALSE REPORT "memory hierarchy stress test timed out" SEVERITY FAILURE;
		WAIT;
	END PROCESS;
END architecture;

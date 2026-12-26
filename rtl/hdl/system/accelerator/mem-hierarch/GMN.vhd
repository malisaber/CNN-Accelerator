library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.my_pack_v2.ALL;

entity GMN is
	PORT(
		clk_w							:	std_logic;
		rst_w							:	std_logic;
		
		--	LMN IN Gates' Slave
		GMN_S_CS						:	OUT	Unc_1D_array			(15 DOWNTO 0);
		GMN_S_done						:	IN	Unc_1D_array			(15 DOWNTO 0);
		GMN_S_wait						:	IN	Unc_1D_array			(15 DOWNTO 0);
		GMN_S_read						:	OUT	Unc_1D_array			(15 DOWNTO 0);
		GMN_S_write						:	OUT	Unc_1D_array			(15 DOWNTO 0);
		GMN_S_Add						:	OUT	Unc_1D_P_Addr_array		(15 DOWNTO 0);
		GMN_S_Cnt						:	OUT	Unc_1D_P_Cont_array		(15 DOWNTO 0);
		GMN_S_Dout_0					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Dout_1					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Dout_2					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Dout_3					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Dout_4					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Dout_5					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Dout_6					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Dout_7					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Dout_rdy					:	OUT	Unc_1D_array			(15 DOWNTO 0);
		GMN_S_Din_0						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Din_1						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Din_2						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Din_3						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Din_4						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Din_5						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Din_6						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Din_7						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_S_Din_rdy					:	IN	Unc_1D_array			(15 DOWNTO 0);
		
		--	LMN	Out Gates' Master
		GMN_M_req						:	IN	Unc_1D_array			(15 DOWNTO 0);
		GMN_M_grant						:	OUT	Unc_1D_array			(15 DOWNTO 0);
		GMN_M_done						:	OUT	Unc_1D_array			(15 DOWNTO 0);
		GMN_M_wait						:	OUT	Unc_1D_array			(15 DOWNTO 0);
		GMN_M_read						:	IN	Unc_1D_array			(15 DOWNTO 0);
		GMN_M_write						:	IN	Unc_1D_array			(15 DOWNTO 0);
		GMN_M_Add						:	IN	Unc_1D_P_Addr_array		(15 DOWNTO 0);
		GMN_M_Cnt						:	IN	Unc_1D_P_Cont_array		(15 DOWNTO 0);
		GMN_M_Din_0						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Din_1						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Din_2						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Din_3						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Din_4						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Din_5						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Din_6						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Din_7						:	IN	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Din_rdy					:	IN	Unc_1D_array			(15 DOWNTO 0);
		GMN_M_Dout_0					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Dout_1					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Dout_2					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Dout_3					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Dout_4					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Dout_5					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Dout_6					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Dout_7					:	OUT	Unc_1D_P_MEMD_array		(15 DOWNTO 0);
		GMN_M_Dout_rdy					:	OUT	Unc_1D_array			(15 DOWNTO 0));
end GMN;

architecture Behavioral of GMN is
	SIGNAL GMN_S_CS_i : Unc_1D_array(15 DOWNTO 0);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	COMPONENT	LMN_Arbiter_Fixed_way_double_address
	GENERIC(
		MASTER_CNT						:	INTEGER	:=	7;
		SLAVE_CNT						:	INTEGER	:=	7;
		SM_size							:	INTEGER	:=	3;
		ways							:	INTEGER	:=	7;
		Name							:	STRING	:=	"name");
	PORT(
		clk								:	IN	std_logic;
		rst								:	IN	std_logic; 
		--	Master Port
		Master_Address					:	IN	Unc_1D_P_Addr_array	(MASTER_CNT-1	DOWNTO 0);
		Master_req						:	IN	Unc_1D_array		(MASTER_CNT-1	DOWNTO 0);
		Master_grant					:	OUT	Unc_1D_array		(MASTER_CNT-1	DOWNTO 0);
		Master_MSM						:	OUT	Unc_2D_array		(MASTER_CNT-1	DOWNTO 0,	SM_size-1	DOWNTO 0);
		--	Slave Port
		Slave_min_add_1					:	IN	Unc_1D_P_Addr_array	(SLAVE_CNT-1	DOWNTO 0);
		Slave_max_add_1					:	IN	Unc_1D_P_Addr_array	(SLAVE_CNT-1	DOWNTO 0);
		Slave_min_add_2					:	IN	Unc_1D_P_Addr_array	(SLAVE_CNT-1	DOWNTO 0);
		Slave_max_add_2					:	IN	Unc_1D_P_Addr_array	(SLAVE_CNT-1	DOWNTO 0);
		Slave_CS						:	OUT	Unc_1D_array		(SLAVE_CNT-1	DOWNTO 0);
		Slave_SSM						:	OUT	Unc_2D_array		(SLAVE_CNT-1	DOWNTO 0,	SM_size-1	DOWNTO 0));
	END	COMPONENT;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	SIGNAL	Arb_MSM						:	Unc_2D_array(15 DOWNTO 0,	3 DOWNTO 0);
	SIGNAL	Arb_SSM						:	Unc_2D_array(15 DOWNTO 0,	3 DOWNTO 0);
	--------------------------------------------------------------------------------------
	SIGNAL	Mst_MSM						:	Unc_1D_4bit_array	(15	DOWNTO 0);
	SIGNAL	Slv_SSM						:	Unc_1D_4bit_array	(15	DOWNTO 0);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	SIGNAL GMN_M_wait_read : Unc_1D_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_full : Unc_1D_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_0 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_1 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_2 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_3 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_4 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_5 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_6 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_7 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	TYPE GMN_WQ_Count_array IS ARRAY (NATURAL RANGE <>) OF INTEGER RANGE 0 TO 2;
	SIGNAL GMN_WQ_count : GMN_WQ_Count_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_valid : Unc_1D_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_b0 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_b1 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_b2 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_b3 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_b4 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_b5 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_b6 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
	SIGNAL GMN_WQ_b7 : Unc_1D_P_MEMD_array(15 DOWNTO 0);
begin
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	Arbiter								:	LMN_Arbiter_Fixed_way_double_address
	GENERIC	MAP(		
		MASTER_CNT						=>	16,
		SLAVE_CNT						=>	16,
		SM_size							=>	4,
		ways							=>	P_GMN_Number_of_ways,
		Name							=>	"GMN_Arb") 
	PORT	MAP(		
		clk								=>	clk_w,
		rst								=>	rst_w,
		Master_Address					=>	GMN_M_Add,
		Master_req						=>	GMN_M_req,
		Master_grant					=>	GMN_M_grant,
		Master_MSM						=>	Arb_MSM,
		Slave_min_add_1					=>	P_GMN_MMAP_Min_1,
		Slave_max_add_1					=>	P_GMN_MMAP_Max_1,
		Slave_min_add_2					=>	P_GMN_MMAP_Min_2,
		Slave_max_add_2					=>	P_GMN_MMAP_Max_2,
		Slave_CS						=>	GMN_S_CS_i,
		Slave_SSM						=>	Arb_SSM);
	GMN_S_CS <= GMN_S_CS_i;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	Arb_Master_Side_Gen					:	FOR	i	IN	15	DOWNTO	0	GENERATE
		Arb_MS_MSM_gen					:	FOR	j	IN	3	DOWNTO	0	GENERATE
			Mst_MSM		(i)(j)			<=	Arb_MSM			(i, j);
		END GENERATE;
	END GENERATE;
	--------------------------------------------------------------------------------------
	Arb_Slave_Side_Gen					:	FOR	i	IN	15	DOWNTO	0	GENERATE
		Arb_SS_SSM_gen					:	FOR	j	IN	3	DOWNTO	0	GENERATE
			Slv_SSM		(i)(j)			<=	Arb_SSM			(i, j);
		END GENERATE;
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	Master_Side_Connection				:	FOR	i	IN	15	DOWNTO	0	GENERATE
		-- Register the routed response bundle, keeping done/data/valid aligned.
		PROCESS (clk_w, rst_w)
		BEGIN
			IF rst_w = '1' THEN
				GMN_M_done(i)		<= '0';
				GMN_M_wait_read(i) <= '1';
				GMN_M_Dout_0(i)	<= (OTHERS => '0');
				GMN_M_Dout_1(i)	<= (OTHERS => '0');
				GMN_M_Dout_2(i)	<= (OTHERS => '0');
				GMN_M_Dout_3(i)	<= (OTHERS => '0');
				GMN_M_Dout_4(i)	<= (OTHERS => '0');
				GMN_M_Dout_5(i)	<= (OTHERS => '0');
				GMN_M_Dout_6(i)	<= (OTHERS => '0');
				GMN_M_Dout_7(i)	<= (OTHERS => '0');
				GMN_M_Dout_rdy(i) <= '0';
			ELSIF rising_edge(clk_w) THEN
				GMN_M_done(i)		<= GMN_S_done(my_to_uint(Mst_MSM(i)));
				GMN_M_wait_read(i) <= GMN_S_wait(my_to_uint(Mst_MSM(i)));
				GMN_M_Dout_0(i)	<= GMN_S_Din_0(my_to_uint(Mst_MSM(i)));
				GMN_M_Dout_1(i)	<= GMN_S_Din_1(my_to_uint(Mst_MSM(i)));
				GMN_M_Dout_2(i)	<= GMN_S_Din_2(my_to_uint(Mst_MSM(i)));
				GMN_M_Dout_3(i)	<= GMN_S_Din_3(my_to_uint(Mst_MSM(i)));
				GMN_M_Dout_4(i)	<= GMN_S_Din_4(my_to_uint(Mst_MSM(i)));
				GMN_M_Dout_5(i)	<= GMN_S_Din_5(my_to_uint(Mst_MSM(i)));
				GMN_M_Dout_6(i)	<= GMN_S_Din_6(my_to_uint(Mst_MSM(i)));
				GMN_M_Dout_7(i)	<= GMN_S_Din_7(my_to_uint(Mst_MSM(i)));
				GMN_M_Dout_rdy(i) <= GMN_S_Din_rdy(my_to_uint(Mst_MSM(i)));
			END IF;
		END PROCESS;
		PROCESS (clk_w, rst_w)
			VARIABLE sel_slv : INTEGER RANGE 0 TO 15;
			VARIABLE pop_wq : BOOLEAN;
			VARIABLE push_wq : BOOLEAN;
		BEGIN
			IF rst_w = '1' THEN
				GMN_WQ_count(i) <= 0;
				GMN_WQ_0(i) <= (OTHERS => '0'); GMN_WQ_1(i) <= (OTHERS => '0');
				GMN_WQ_2(i) <= (OTHERS => '0'); GMN_WQ_3(i) <= (OTHERS => '0');
				GMN_WQ_4(i) <= (OTHERS => '0'); GMN_WQ_5(i) <= (OTHERS => '0');
				GMN_WQ_6(i) <= (OTHERS => '0'); GMN_WQ_7(i) <= (OTHERS => '0');
				GMN_WQ_b0(i) <= (OTHERS => '0'); GMN_WQ_b1(i) <= (OTHERS => '0');
				GMN_WQ_b2(i) <= (OTHERS => '0'); GMN_WQ_b3(i) <= (OTHERS => '0');
				GMN_WQ_b4(i) <= (OTHERS => '0'); GMN_WQ_b5(i) <= (OTHERS => '0');
				GMN_WQ_b6(i) <= (OTHERS => '0'); GMN_WQ_b7(i) <= (OTHERS => '0');
			ELSIF rising_edge(clk_w) THEN
				sel_slv := my_to_uint(Mst_MSM(i));
				pop_wq := GMN_WQ_count(i) > 0 AND GMN_S_CS_i(sel_slv) = '1' AND GMN_S_wait(sel_slv) = '0';
				push_wq := GMN_WQ_count(i) < 2 AND GMN_M_write(i) = '1' AND GMN_M_Din_rdy(i) = '1';
				IF pop_wq AND push_wq THEN
					IF GMN_WQ_count(i) = 1 THEN
						GMN_WQ_0(i) <= GMN_M_Din_0(i); GMN_WQ_1(i) <= GMN_M_Din_1(i);
						GMN_WQ_2(i) <= GMN_M_Din_2(i); GMN_WQ_3(i) <= GMN_M_Din_3(i);
						GMN_WQ_4(i) <= GMN_M_Din_4(i); GMN_WQ_5(i) <= GMN_M_Din_5(i);
						GMN_WQ_6(i) <= GMN_M_Din_6(i); GMN_WQ_7(i) <= GMN_M_Din_7(i);
					END IF;
				ELSIF pop_wq THEN
					IF GMN_WQ_count(i) = 2 THEN
						GMN_WQ_0(i) <= GMN_WQ_b0(i); GMN_WQ_1(i) <= GMN_WQ_b1(i);
						GMN_WQ_2(i) <= GMN_WQ_b2(i); GMN_WQ_3(i) <= GMN_WQ_b3(i);
						GMN_WQ_4(i) <= GMN_WQ_b4(i); GMN_WQ_5(i) <= GMN_WQ_b5(i);
						GMN_WQ_6(i) <= GMN_WQ_b6(i); GMN_WQ_7(i) <= GMN_WQ_b7(i);
						GMN_WQ_count(i) <= 1;
					ELSE
						GMN_WQ_count(i) <= 0;
					END IF;
				ELSIF push_wq THEN
					IF GMN_WQ_count(i) = 0 THEN
						GMN_WQ_0(i) <= GMN_M_Din_0(i); GMN_WQ_1(i) <= GMN_M_Din_1(i);
						GMN_WQ_2(i) <= GMN_M_Din_2(i); GMN_WQ_3(i) <= GMN_M_Din_3(i);
						GMN_WQ_4(i) <= GMN_M_Din_4(i); GMN_WQ_5(i) <= GMN_M_Din_5(i);
						GMN_WQ_6(i) <= GMN_M_Din_6(i); GMN_WQ_7(i) <= GMN_M_Din_7(i);
						GMN_WQ_count(i) <= 1;
					ELSE
						GMN_WQ_b0(i) <= GMN_M_Din_0(i); GMN_WQ_b1(i) <= GMN_M_Din_1(i);
						GMN_WQ_b2(i) <= GMN_M_Din_2(i); GMN_WQ_b3(i) <= GMN_M_Din_3(i);
						GMN_WQ_b4(i) <= GMN_M_Din_4(i); GMN_WQ_b5(i) <= GMN_M_Din_5(i);
						GMN_WQ_b6(i) <= GMN_M_Din_6(i); GMN_WQ_b7(i) <= GMN_M_Din_7(i);
						GMN_WQ_count(i) <= 2;
					END IF;
				END IF;
			END IF;
		END PROCESS;
		GMN_WQ_full(i) <= '1' WHEN GMN_WQ_count(i) = 2 ELSE '0';
		GMN_WQ_valid(i) <= '1' WHEN GMN_WQ_count(i) > 0 ELSE '0';
		GMN_M_wait(i) <= '1' WHEN GMN_WQ_full(i) = '1' ELSE
						'0' WHEN GMN_M_write(i) = '1' AND GMN_M_req(i) = '1' ELSE
						GMN_M_wait_read(i) WHEN GMN_M_read(i) = '1' ELSE '1';
	END GENERATE;
	--------------------------------------------------------------------------------------
	Slave_Side_Connectoion				:	FOR	i	IN	15	DOWNTO	0	GENERATE
		GMN_S_read		(i)				<=	GMN_M_read		(my_to_uint(Slv_SSM(i)));
		GMN_S_write		(i)				<=	GMN_M_write		(my_to_uint(Slv_SSM(i)));
		GMN_S_Add		(i)				<=	GMN_M_Add		(my_to_uint(Slv_SSM(i)));
		GMN_S_Cnt		(i)				<=	GMN_M_Cnt		(my_to_uint(Slv_SSM(i)));
		GMN_S_Dout_0(i) <= GMN_WQ_0(my_to_uint(Slv_SSM(i))) WHEN GMN_WQ_valid(my_to_uint(Slv_SSM(i))) = '1' ELSE (OTHERS => '0');
		GMN_S_Dout_1(i) <= GMN_WQ_1(my_to_uint(Slv_SSM(i))) WHEN GMN_WQ_valid(my_to_uint(Slv_SSM(i))) = '1' ELSE (OTHERS => '0');
		GMN_S_Dout_2(i) <= GMN_WQ_2(my_to_uint(Slv_SSM(i))) WHEN GMN_WQ_valid(my_to_uint(Slv_SSM(i))) = '1' ELSE (OTHERS => '0');
		GMN_S_Dout_3(i) <= GMN_WQ_3(my_to_uint(Slv_SSM(i))) WHEN GMN_WQ_valid(my_to_uint(Slv_SSM(i))) = '1' ELSE (OTHERS => '0');
		GMN_S_Dout_4(i) <= GMN_WQ_4(my_to_uint(Slv_SSM(i))) WHEN GMN_WQ_valid(my_to_uint(Slv_SSM(i))) = '1' ELSE (OTHERS => '0');
		GMN_S_Dout_5(i) <= GMN_WQ_5(my_to_uint(Slv_SSM(i))) WHEN GMN_WQ_valid(my_to_uint(Slv_SSM(i))) = '1' ELSE (OTHERS => '0');
		GMN_S_Dout_6(i) <= GMN_WQ_6(my_to_uint(Slv_SSM(i))) WHEN GMN_WQ_valid(my_to_uint(Slv_SSM(i))) = '1' ELSE (OTHERS => '0');
		GMN_S_Dout_7(i) <= GMN_WQ_7(my_to_uint(Slv_SSM(i))) WHEN GMN_WQ_valid(my_to_uint(Slv_SSM(i))) = '1' ELSE (OTHERS => '0');
		GMN_S_Dout_rdy(i) <= GMN_WQ_valid(my_to_uint(Slv_SSM(i)));
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
end Behavioral;


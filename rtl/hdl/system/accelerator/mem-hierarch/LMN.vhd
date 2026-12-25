library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.my_pack_v2.ALL;

entity LMN is
	GENERIC(
		LMN_ROW_POS						:	INTEGER		:=	0;
		LMN_COL_POS						:	INTEGER		:=	0);
	PORT(
		clk								:	IN	std_logic;
		rst								:	IN	std_logic;
	
		--	PE's	Update	Agent	Native Side
		NAT_UPA_ready					:	OUT	Plane_std_logic;
		NAT_UPA_wait					:	OUT	Plane_std_logic;
		NAT_UPA_push					:	IN	Plane_std_logic;
		NAT_UPA_ack						:	OUT	Plane_std_logic;
		NAT_UPA_read					:	IN	Plane_std_logic;
		NAT_UPA_write					:	IN	Plane_std_logic;
		NAT_UPA_Add						:	IN	Plane_std_logic_vector_Addr;
		NAT_UPA_Cnt						:	IN	Plane_std_logic_vector_Cont;
		NAT_UPA_data_out_0				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_out_1				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_out_2				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_out_3				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_out_4				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_out_5				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_out_6				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_out_7				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_rdy				:	OUT	Plane_std_logic;
		NAT_UPA_data_in_0				:	IN	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_in_1				:	IN	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_in_2				:	IN	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_in_3				:	IN	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_in_4				:	IN	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_in_5				:	IN	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_in_6				:	IN	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_in_7				:	IN	Plane_std_logic_vector_MEMD;
		NAT_UPA_data_wen				:	IN	Plane_std_logic;
		--	PE's	Store	Agent	Native Side
		NAT_STA_ready					:	OUT	Plane_std_logic;
		NAT_STA_wait					:	OUT	Plane_std_logic;
		NAT_STA_push					:	IN	Plane_std_logic;
		NAT_STA_ack						:	OUT	Plane_std_logic;
		NAT_STA_read					:	IN	Plane_std_logic;
		NAT_STA_write					:	IN	Plane_std_logic;
		NAT_STA_Add						:	IN	Plane_std_logic_vector_Addr;
		NAT_STA_Cnt						:	IN	Plane_std_logic_vector_Cont;
		NAT_STA_data_out_0				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_STA_data_out_1				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_STA_data_out_2				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_STA_data_out_3				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_STA_data_out_4				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_STA_data_out_5				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_STA_data_out_6				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_STA_data_out_7				:	OUT	Plane_std_logic_vector_MEMD;
		NAT_STA_data_rdy				:	OUT	Plane_std_logic;
		NAT_STA_data_in_0			:	IN	Plane_std_logic_vector_MEMD;
		NAT_STA_data_in_1			:	IN	Plane_std_logic_vector_MEMD;
		NAT_STA_data_in_2			:	IN	Plane_std_logic_vector_MEMD;
		NAT_STA_data_in_3			:	IN	Plane_std_logic_vector_MEMD;
		NAT_STA_data_in_4			:	IN	Plane_std_logic_vector_MEMD;
		NAT_STA_data_in_5			:	IN	Plane_std_logic_vector_MEMD;
		NAT_STA_data_in_6			:	IN	Plane_std_logic_vector_MEMD;
		NAT_STA_data_in_7			:	IN	Plane_std_logic_vector_MEMD;
		NAT_STA_data_wen				:	IN	Plane_std_logic;
		--	MPE		Native Side
		NAT_MPEU_ready					:	OUT	std_logic;
		NAT_MPEU_wait					:	OUT	std_logic;
		NAT_MPEU_push					:	IN	std_logic;
		NAT_MPEU_ack					:	OUT	std_logic;
		NAT_MPEU_read					:	IN	std_logic;
		NAT_MPEU_write					:	IN	std_logic;
		NAT_MPEU_Add					:	IN	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		NAT_MPEU_Cnt					:	IN	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		NAT_MPEU_data_out_0				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_out_1				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_out_2				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_out_3				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_out_4				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_out_5				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_out_6				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_out_7				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_rdy				:	OUT	std_logic;
		NAT_MPEU_data_in_0				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_in_1				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_in_2				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_in_3				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_in_4				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_in_5				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_in_6				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_in_7				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_MPEU_data_wen				:	IN	std_logic;
	
		--	OUT GATE	To	VC	(Master IN top Level)
		OGM_2VCU_req					:	OUT	std_logic;
		OGM_2VCU_grant					:	IN	std_logic;
		OGM_2VCU_done					:	IN	std_logic;
		OGM_2VCU_wait					:	IN	std_logic;
		OGM_2VCU_read					:	OUT	std_logic;
		OGM_2VCU_write					:	OUT	std_logic;
		OGM_2VCU_Add					:	OUT	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		OGM_2VCU_Cnt					:	OUT	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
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
		OGM_2VCU_MD_out_rdy				:	OUT	std_logic;
		--	OUT GATE	To	GMN	(Master IN top Level)
		OGM_2GMN_req					:	OUT	std_logic;
		OGM_2GMN_grant					:	IN	std_logic;
		OGM_2GMN_done					:	IN	std_logic;
		OGM_2GMN_wait					:	IN	std_logic;
		OGM_2GMN_read					:	OUT	std_logic;
		OGM_2GMN_write					:	OUT	std_logic;
		OGM_2GMN_Add					:	OUT	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		OGM_2GMN_Cnt					:	OUT	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		OGM_2GMN_MD_in_0				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_in_1				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_in_2				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_in_3				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_in_4				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_in_5				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_in_6				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_in_7				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_in_rdy				:	IN	std_logic;
		OGM_2GMN_MD_out_0				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_out_1				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_out_2				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_out_3				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_out_4				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_out_5				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_out_6				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_out_7				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		OGM_2GMN_MD_out_rdy				:	OUT	std_logic;
		--	IN GATE		TO	GMN	(Slave IN top Level)
		IGM_2GMN_CS						:	IN	std_logic;
		IGM_2GMN_done					:	OUT	std_logic;
		IGM_2GMN_wait					:	OUT	std_logic;
		IGM_2GMN_read					:	IN	std_logic;
		IGM_2GMN_write					:	IN	std_logic;
		IGM_2GMN_Add					:	IN	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		IGM_2GMN_Cnt					:	IN	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		IGM_2GMN_SD_out_0				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_out_1				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_out_2				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_out_3				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_out_4				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_out_5				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_out_6				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_out_7				:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_out_rdy				:	OUT	std_logic;
		IGM_2GMN_SD_in_0				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_in_1				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_in_2				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_in_3				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_in_4				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_in_5				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_in_6				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_in_7				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		IGM_2GMN_SD_in_rdy				:	IN	std_logic;
		--	DMA	Transaction Port
		TR_start						:	IN	std_logic;
		TR_ready						:	OUT	std_logic;
		TR_R_Add						:	IN	std_logic_vector(P_Phy_Add_size-1 DOWNTO 0);
		TR_R_Cnt						:	IN	std_logic_vector(P_Phy_Cnt_size-1 DOWNTO 0);
		TR_W_Add						:	IN	std_logic_vector(P_Phy_Add_size-1 DOWNTO 0);
		TR_W_Cnt						:	IN	std_logic_vector(P_Phy_Cnt_size-1 DOWNTO 0));
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
END LMN;

architecture Behavioral of LMN is
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	COMPONENT	LMN_Master
	PORT(
		clk								:	IN	std_logic;
		rst								:	IN	std_logic;
		--	BUS Side		
		BUS_req							:	OUT	std_logic;
		BUS_grant						:	IN	std_logic;
		BUS_done						:	IN	std_logic;
		BUS_wait						:	IN	std_logic;
		BUS_read						:	OUT	std_logic;
		BUS_write						:	OUT	std_logic;
		BUS_Add							:	OUT	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		BUS_Cnt							:	OUT	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		BUS_MD_in_0						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_1						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_2						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_3						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_4						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_5						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_6						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_7						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_in_rdy					:	IN	std_logic;
		BUS_MD_out_0					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_1					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_2					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_3					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_4					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_5					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_6					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_7					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_MD_out_rdy					:	OUT	std_logic;
		--	Native side		
		NAT_ready						:	OUT	std_logic;
		NAT_wait						:	OUT	std_logic;
		NAT_push						:	IN	std_logic;
		NAT_ack							:	OUT	std_logic;
		NAT_read						:	IN	std_logic;
		NAT_write						:	IN	std_logic;
		NAT_Add							:	IN	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		NAT_Cnt							:	IN	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		NAT_data_out_0					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_1					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_2					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_3					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_4					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_5					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_6					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_out_7					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_rdy					:	OUT	std_logic;
		NAT_data_in_0					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_1					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_2					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_3					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_4					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_5					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_6					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_in_7					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		NAT_data_wen					:	IN	std_logic);
	END COMPONENT;
	--------------------------------------------------------------------------------------
	COMPONENT	LMN_Mem_IF
	GENERIC(
		addr_width						:	INTEGER	:=	10);
	PORT(		
		clk								:	IN	std_logic;
		rst								:	IN	std_logic;
		
		BUS_CS							:	IN	std_logic;
		BUS_done						:	OUT	std_logic;
		BUS_wait						:	OUT	std_logic;
		BUS_read						:	IN	std_logic;
		BUS_write						:	IN	std_logic;
		BUS_Add							:	IN	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		BUS_Cnt							:	IN	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		BUS_SD_out_0					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_out_1					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_out_2					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_out_3					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_out_4					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_out_5					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_out_6					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_out_7					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_out_rdy					:	OUT	std_logic;
		BUS_SD_in_0						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_in_1						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_in_2						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_in_3						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_in_4						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_in_5						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_in_6						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_in_7						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		BUS_SD_in_rdy					:	IN	std_logic;
		
		MEM_Add							:	OUT	std_logic_vector(addr_width-1		DOWNTO 0);
		MEM_wen							:	OUT	std_logic;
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
	END COMPONENT;
	--------------------------------------------------------------------------------------
	COMPONENT	LMN_memory_8_512X16_2_P
	PORT(		
		clk								:	IN	std_logic;
		MEM_1_Add						:	IN	std_logic_vector(11		DOWNTO 0);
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
		MEM_2_Add						:	IN	std_logic_vector(11		DOWNTO 0);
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
	--------------------------------------------------------------------------------------
	COMPONENT	LMN_Gate
	PORT(
		clk								:	IN	std_logic;
		rst								:	IN	std_logic;
		--	Slave BUS Side  (local)
		SBUS_CS							:	IN	std_logic;
		SBUS_done						:	OUT	std_logic;
		SBUS_wait						:	OUT	std_logic;
		SBUS_read						:	IN	std_logic;
		SBUS_write						:	IN	std_logic;
		SBUS_Add						:	IN	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		SBUS_Cnt						:	IN	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		SBUS_SD_out_0					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_1					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_2					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_3					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_4					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_5					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_6					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_7					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_out_rdy					:	OUT	std_logic;
		SBUS_SD_in_0					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_1					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_2					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_3					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_4					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_5					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_6					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_7					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		SBUS_SD_in_rdy					:	IN	std_logic;
		--	Master BUS Side	(global)
		MBUS_req						:	OUT	std_logic;
		MBUS_grant						:	IN	std_logic;
		MBUS_done						:	IN	std_logic;
		MBUS_wait						:	IN	std_logic;
		MBUS_read						:	OUT	std_logic;
		MBUS_write						:	OUT	std_logic;
		MBUS_Add						:	OUT	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		MBUS_Cnt						:	OUT	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		MBUS_MD_in_0					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_1					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_2					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_3					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_4					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_5					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_6					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_7					:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_in_rdy					:	IN	std_logic;
		MBUS_MD_out_0					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_1					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_2					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_3					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_4					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_5					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_6					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_7					:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MBUS_MD_out_rdy					:	OUT	std_logic);
	END COMPONENT;
	--------------------------------------------------------------------------------------
	COMPONENT	LMN_Arbiter_Fixed_way_complete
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
		Slave_min_add					:	IN	Unc_1D_P_Addr_array	(SLAVE_CNT-2	DOWNTO 0);
		Slave_max_add					:	IN	Unc_1D_P_Addr_array	(SLAVE_CNT-2	DOWNTO 0);
		Slave_CS						:	OUT	Unc_1D_array		(SLAVE_CNT-1	DOWNTO 0);
		Slave_SSM						:	OUT	Unc_2D_array		(SLAVE_CNT-1	DOWNTO 0,	SM_size-1	DOWNTO 0));
	END	COMPONENT;
	--------------------------------------------------------------------------------------
	COMPONENT	GMN_pass_DMA
	PORT(
		clk								:	IN	std_logic;
		rst								:	IN	std_logic;
		--	Master Port (read)
		MR_req							:	OUT	std_logic;
		MR_grant						:	IN	std_logic;
		MR_done							:	IN	std_logic;
		MR_wait							:	IN	std_logic;
		MR_read							:	OUT	std_logic;
		MR_write						:	OUT	std_logic;
		MR_Add							:	OUT	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		MR_Cnt							:	OUT	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		MR_Din_0						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Din_1						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Din_2						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Din_3						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Din_4						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Din_5						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Din_6						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Din_7						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Din_rdy						:	IN	std_logic;
		MR_Dout_0						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Dout_1						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Dout_2						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Dout_3						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Dout_4						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Dout_5						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Dout_6						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Dout_7						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MR_Dout_rdy						:	OUT	std_logic;
		--	Master Port (write)
		MW_req							:	OUT	std_logic;
		MW_grant						:	IN	std_logic;
		MW_done							:	IN	std_logic;
		MW_wait							:	IN	std_logic;
		MW_read							:	OUT	std_logic;
		MW_write						:	OUT	std_logic;
		MW_Add							:	OUT	std_logic_vector(P_Phy_Add_size-1	DOWNTO 0);
		MW_Cnt							:	OUT	std_logic_vector(P_Phy_Cnt_size-1	DOWNTO 0);
		MW_Din_0						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Din_1						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Din_2						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Din_3						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Din_4						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Din_5						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Din_6						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Din_7						:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Din_rdy						:	IN	std_logic;
		MW_Dout_0						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Dout_1						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Dout_2						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Dout_3						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Dout_4						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Dout_5						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Dout_6						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Dout_7						:	OUT	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		MW_Dout_rdy						:	OUT	std_logic;
		--	Transaction	req
		TR_start						:	IN	std_logic;
		TR_ready						:	OUT	std_logic;
		TR_R_Add						:	IN	std_logic_vector(P_Phy_Add_size-1 DOWNTO 0);
		TR_R_Cnt						:	IN	std_logic_vector(P_Phy_Cnt_size-1 DOWNTO 0);
		TR_W_Add						:	IN	std_logic_vector(P_Phy_Add_size-1 DOWNTO 0);
		TR_W_Cnt						:	IN	std_logic_vector(P_Phy_Cnt_size-1 DOWNTO 0));
	END COMPONENT;
	--------------------------------------------------------------------------------------
	CONSTANT	NOM						:	INTEGER	:=	(2*P_Number_of_Planes)+4;
	CONSTANT	NOS						:	INTEGER	:=	4;
	CONSTANT	SM_size					:	INTEGER	:= ceil_log2(max(NOM, NOS));
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	SIGNAL	MSB_req						:	Unc_1D_array		(NOM-1	DOWNTO	0);
	SIGNAL	MSB_grant					:	Unc_1D_array		(NOM-1	DOWNTO	0);
	SIGNAL	MSB_done					:	Unc_1D_array		(NOM-1	DOWNTO	0);
	SIGNAL	MSB_wait					:	Unc_1D_array		(NOM-1	DOWNTO	0);
	SIGNAL	MSB_wait_read				:	Unc_1D_array		(NOM-1	DOWNTO	0);
	SIGNAL	MSB_read					:	Unc_1D_array		(NOM-1	DOWNTO	0);
	SIGNAL	MSB_write					:	Unc_1D_array		(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Add						:	Unc_1D_P_Addr_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Cnt						:	Unc_1D_P_Cont_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Din_0					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Din_1					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Din_2					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Din_3					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Din_4					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Din_5					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Din_6					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Din_7					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Din_rdy					:	Unc_1D_array		(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Dout_0					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Dout_1					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Dout_2					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Dout_3					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Dout_4					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Dout_5					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Dout_6					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Dout_7					:	Unc_1D_P_MEMD_array	(NOM-1	DOWNTO	0);
	SIGNAL	MSB_Dout_rdy				:	Unc_1D_array		(NOM-1	DOWNTO	0);
	SIGNAL	MSB_WQ_full				:	Unc_1D_array		(NOM-1	DOWNTO	0);
	SIGNAL	MSB_WQ_0					:	Unc_1D_P_MEMD_array (NOM-1 DOWNTO 0);
	SIGNAL	MSB_WQ_1					:	Unc_1D_P_MEMD_array (NOM-1 DOWNTO 0);
	SIGNAL	MSB_WQ_2					:	Unc_1D_P_MEMD_array (NOM-1 DOWNTO 0);
	SIGNAL	MSB_WQ_3					:	Unc_1D_P_MEMD_array (NOM-1 DOWNTO 0);
	SIGNAL	MSB_WQ_4					:	Unc_1D_P_MEMD_array (NOM-1 DOWNTO 0);
	SIGNAL	MSB_WQ_5					:	Unc_1D_P_MEMD_array (NOM-1 DOWNTO 0);
	SIGNAL	MSB_WQ_6					:	Unc_1D_P_MEMD_array (NOM-1 DOWNTO 0);
	SIGNAL	MSB_WQ_7					:	Unc_1D_P_MEMD_array (NOM-1 DOWNTO 0);
	--------------------------------------------------------------------------------------
	SIGNAL	SSB_CS						:	Unc_1D_array		(NOS-1	DOWNTO	0);
	SIGNAL	SSB_done					:	Unc_1D_array		(NOS-1	DOWNTO	0);
	SIGNAL	SSB_wait					:	Unc_1D_array		(NOS-1	DOWNTO	0);
	SIGNAL	SSB_read					:	Unc_1D_array		(NOS-1	DOWNTO	0);
	SIGNAL	SSB_write					:	Unc_1D_array		(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Add						:	Unc_1D_P_Addr_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Cnt						:	Unc_1D_P_Cont_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Din_0					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Din_1					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Din_2					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Din_3					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Din_4					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Din_5					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Din_6					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Din_7					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Din_rdy					:	Unc_1D_array		(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Dout_0					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Dout_1					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Dout_2					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Dout_3					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Dout_4					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Dout_5					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Dout_6					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Dout_7					:	Unc_1D_P_MEMD_array	(NOS-1	DOWNTO	0);
	SIGNAL	SSB_Dout_rdy				:	Unc_1D_array		(NOS-1	DOWNTO	0);
	--------------------------------------------------------------------------------------
	SIGNAL	MEM_P0_Add					:	std_logic_vector	(P_LMN_Mem_Add_width-1			DOWNTO 0);
	SIGNAL	MEM_P0_wen					:	std_logic;		
	SIGNAL	MEM_P0_Din_0				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Din_1				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Din_2				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Din_3				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Din_4				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Din_5				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Din_6				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Din_7				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Dout_0				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Dout_1				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Dout_2				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Dout_3				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Dout_4				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Dout_5				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Dout_6				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P0_Dout_7				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Add					:	std_logic_vector	(P_LMN_Mem_Add_width-1			DOWNTO 0);
	SIGNAL	MEM_P1_wen					:	std_logic;	
	SIGNAL	MEM_P1_Din_0				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Din_1				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Din_2				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Din_3				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Din_4				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Din_5				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Din_6				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Din_7				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Dout_0				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Dout_1				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Dout_2				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Dout_3				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Dout_4				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Dout_5				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Dout_6				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	SIGNAL	MEM_P1_Dout_7				:	std_logic_vector	(P_MEMH_word_size-1				DOWNTO 0);
	--------------------------------------------------------------------------------------
	SIGNAL	Arb_M_MSM					:	Unc_2D_array		(NOM-1	DOWNTO 0,	SM_size-1	DOWNTO 0);
	SIGNAL	Arb_S_SSM					:	Unc_2D_array		(NOS-1	DOWNTO 0,	SM_size-1	DOWNTO 0);
	SIGNAL	MSB_MSM						:	Unc_1D_4bit_array	(NOM-1	DOWNTO 0);
	SIGNAL	SSB_SSM						:	Unc_1D_4bit_array	(NOS-1	DOWNTO 0);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	TYPE LMN_WQ_Count_array IS ARRAY (NATURAL RANGE <>) OF INTEGER RANGE 0 TO 2;
	SIGNAL MSB_WQ_count : LMN_WQ_Count_array(NOM-1 DOWNTO 0);
	SIGNAL MSB_WQ_valid : Unc_1D_array(NOM-1 DOWNTO 0);
	SIGNAL MSB_WQ_b0 : Unc_1D_P_MEMD_array(NOM-1 DOWNTO 0);
	SIGNAL MSB_WQ_b1 : Unc_1D_P_MEMD_array(NOM-1 DOWNTO 0);
	SIGNAL MSB_WQ_b2 : Unc_1D_P_MEMD_array(NOM-1 DOWNTO 0);
	SIGNAL MSB_WQ_b3 : Unc_1D_P_MEMD_array(NOM-1 DOWNTO 0);
	SIGNAL MSB_WQ_b4 : Unc_1D_P_MEMD_array(NOM-1 DOWNTO 0);
	SIGNAL MSB_WQ_b5 : Unc_1D_P_MEMD_array(NOM-1 DOWNTO 0);
	SIGNAL MSB_WQ_b6 : Unc_1D_P_MEMD_array(NOM-1 DOWNTO 0);
	SIGNAL MSB_WQ_b7 : Unc_1D_P_MEMD_array(NOM-1 DOWNTO 0);
begin
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	NATIVE_UPA_PLANE_GEN				:	FOR	p	IN	P_Number_of_Planes-1	DOWNTO	0	GENERATE
		NAT_UPA_Master					:	LMN_Master
		PORT	MAP(
			clk							=>	clk,
			rst							=>	rst,
			--	BUS Side
			BUS_req						=>	MSB_req					(2*P),
			BUS_grant					=>	MSB_grant				(2*P),
			BUS_done					=>	MSB_done				(2*P),
			BUS_wait					=>	MSB_wait				(2*P),
			BUS_read					=>	MSB_read				(2*P),
			BUS_write					=>	MSB_write				(2*P),
			BUS_Add						=>	MSB_Add					(2*P),
			BUS_Cnt						=>	MSB_Cnt					(2*P),
			BUS_MD_in_0					=>	MSB_Din_0				(2*P),
			BUS_MD_in_1					=>	MSB_Din_1				(2*P),
			BUS_MD_in_2					=>	MSB_Din_2				(2*P),
			BUS_MD_in_3					=>	MSB_Din_3				(2*P),
			BUS_MD_in_4					=>	MSB_Din_4				(2*P),
			BUS_MD_in_5					=>	MSB_Din_5				(2*P),
			BUS_MD_in_6					=>	MSB_Din_6				(2*P),
			BUS_MD_in_7					=>	MSB_Din_7				(2*P),
			BUS_MD_in_rdy				=>	MSB_Din_rdy				(2*P),
			BUS_MD_out_0				=>	MSB_Dout_0				(2*P),
			BUS_MD_out_1				=>	MSB_Dout_1				(2*P),
			BUS_MD_out_2				=>	MSB_Dout_2				(2*P),
			BUS_MD_out_3				=>	MSB_Dout_3				(2*P),
			BUS_MD_out_4				=>	MSB_Dout_4				(2*P),
			BUS_MD_out_5				=>	MSB_Dout_5				(2*P),
			BUS_MD_out_6				=>	MSB_Dout_6				(2*P),
			BUS_MD_out_7				=>	MSB_Dout_7				(2*P),
			BUS_MD_out_rdy				=>	MSB_Dout_rdy			(2*P),
			--	Native side		
			NAT_ready					=>	NAT_UPA_ready			(p),
			NAT_wait					=>	NAT_UPA_wait			(p),
			NAT_push					=>	NAT_UPA_push			(p),
			NAT_ack						=>	NAT_UPA_ack				(p),
			NAT_read					=>	NAT_UPA_read			(p),
			NAT_write					=>	NAT_UPA_write			(p),
			NAT_Add						=>	NAT_UPA_Add				(p),
			NAT_Cnt						=>	NAT_UPA_Cnt				(p),
			NAT_data_out_0				=>	NAT_UPA_data_out_0		(p),
			NAT_data_out_1				=>	NAT_UPA_data_out_1		(p),
			NAT_data_out_2				=>	NAT_UPA_data_out_2		(p),
			NAT_data_out_3				=>	NAT_UPA_data_out_3		(p),
			NAT_data_out_4				=>	NAT_UPA_data_out_4		(p),
			NAT_data_out_5				=>	NAT_UPA_data_out_5		(p),
			NAT_data_out_6				=>	NAT_UPA_data_out_6		(p),
			NAT_data_out_7				=>	NAT_UPA_data_out_7		(p),
			NAT_data_rdy				=>	NAT_UPA_data_rdy		(p),
			NAT_data_in_0				=>	NAT_UPA_data_in_0		(p),
			NAT_data_in_1				=>	NAT_UPA_data_in_1		(p),
			NAT_data_in_2				=>	NAT_UPA_data_in_2		(p),
			NAT_data_in_3				=>	NAT_UPA_data_in_3		(p),
			NAT_data_in_4				=>	NAT_UPA_data_in_4		(p),
			NAT_data_in_5				=>	NAT_UPA_data_in_5		(p),
			NAT_data_in_6				=>	NAT_UPA_data_in_6		(p),
			NAT_data_in_7				=>	NAT_UPA_data_in_7		(p),
			NAT_data_wen				=>	NAT_UPA_data_wen		(p));
		--------------------------------------------------------------------------------------
		NAT_STA_Master					:	LMN_Master
		PORT	MAP(
			clk							=>	clk,
			rst							=>	rst,
			--	BUS Side
			BUS_req						=>	MSB_req					(2*P+1),
			BUS_grant					=>	MSB_grant				(2*P+1),
			BUS_done					=>	MSB_done				(2*P+1),
			BUS_wait					=>	MSB_wait				(2*P+1),
			BUS_read					=>	MSB_read				(2*P+1),
			BUS_write					=>	MSB_write				(2*P+1),
			BUS_Add						=>	MSB_Add					(2*P+1),
			BUS_Cnt						=>	MSB_Cnt					(2*P+1),
			BUS_MD_in_0					=>	MSB_Din_0				(2*P+1),
			BUS_MD_in_1					=>	MSB_Din_1				(2*P+1),
			BUS_MD_in_2					=>	MSB_Din_2				(2*P+1),
			BUS_MD_in_3					=>	MSB_Din_3				(2*P+1),
			BUS_MD_in_4					=>	MSB_Din_4				(2*P+1),
			BUS_MD_in_5					=>	MSB_Din_5				(2*P+1),
			BUS_MD_in_6					=>	MSB_Din_6				(2*P+1),
			BUS_MD_in_7					=>	MSB_Din_7				(2*P+1),
			BUS_MD_in_rdy				=>	MSB_Din_rdy				(2*P+1),
			BUS_MD_out_0				=>	MSB_Dout_0				(2*P+1),
			BUS_MD_out_1				=>	MSB_Dout_1				(2*P+1),
			BUS_MD_out_2				=>	MSB_Dout_2				(2*P+1),
			BUS_MD_out_3				=>	MSB_Dout_3				(2*P+1),
			BUS_MD_out_4				=>	MSB_Dout_4				(2*P+1),
			BUS_MD_out_5				=>	MSB_Dout_5				(2*P+1),
			BUS_MD_out_6				=>	MSB_Dout_6				(2*P+1),
			BUS_MD_out_7				=>	MSB_Dout_7				(2*P+1),
			BUS_MD_out_rdy				=>	MSB_Dout_rdy			(2*P+1),
			--	Native side		
			NAT_ready					=>	NAT_STA_ready			(p),
			NAT_wait					=>	NAT_STA_wait			(p),
			NAT_push					=>	NAT_STA_push			(p),
			NAT_ack						=>	NAT_STA_ack				(p),
			NAT_read					=>	NAT_STA_read			(p),
			NAT_write					=>	NAT_STA_write			(p),
			NAT_Add						=>	NAT_STA_Add				(p),
			NAT_Cnt						=>	NAT_STA_Cnt				(p),
			NAT_data_out_0				=>	NAT_STA_data_out_0		(p),
			NAT_data_out_1				=>	NAT_STA_data_out_1		(p),
			NAT_data_out_2				=>	NAT_STA_data_out_2		(p),
			NAT_data_out_3				=>	NAT_STA_data_out_3		(p),
			NAT_data_out_4				=>	NAT_STA_data_out_4		(p),
			NAT_data_out_5				=>	NAT_STA_data_out_5		(p),
			NAT_data_out_6				=>	NAT_STA_data_out_6		(p),
			NAT_data_out_7				=>	NAT_STA_data_out_7		(p),
			NAT_data_rdy				=>	NAT_STA_data_rdy		(p),
			NAT_data_in_0				=>	NAT_STA_data_in_0		(p),
			NAT_data_in_1				=>	NAT_STA_data_in_1		(p),
			NAT_data_in_2				=>	NAT_STA_data_in_2		(p),
			NAT_data_in_3				=>	NAT_STA_data_in_3		(p),
			NAT_data_in_4				=>	NAT_STA_data_in_4		(p),
			NAT_data_in_5				=>	NAT_STA_data_in_5		(p),
			NAT_data_in_6				=>	NAT_STA_data_in_6		(p),
			NAT_data_in_7				=>	NAT_STA_data_in_7		(p),
			NAT_data_wen				=>	NAT_STA_data_wen		(p));
	END	GENERATE;
	--------------------------------------------------------------------------------------
	NAT_MPE_Master						:	LMN_Master
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	BUS Side
		BUS_req							=>	MSB_req					(2*P_Number_of_Planes),
		BUS_grant						=>	MSB_grant				(2*P_Number_of_Planes),
		BUS_done						=>	MSB_done				(2*P_Number_of_Planes),
		BUS_wait						=>	MSB_wait				(2*P_Number_of_Planes),
		BUS_read						=>	MSB_read				(2*P_Number_of_Planes),
		BUS_write						=>	MSB_write				(2*P_Number_of_Planes),
		BUS_Add							=>	MSB_Add					(2*P_Number_of_Planes),
		BUS_Cnt							=>	MSB_Cnt					(2*P_Number_of_Planes),
		BUS_MD_in_0						=>	MSB_Din_0				(2*P_Number_of_Planes),
		BUS_MD_in_1						=>	MSB_Din_1				(2*P_Number_of_Planes),
		BUS_MD_in_2						=>	MSB_Din_2				(2*P_Number_of_Planes),
		BUS_MD_in_3						=>	MSB_Din_3				(2*P_Number_of_Planes),
		BUS_MD_in_4						=>	MSB_Din_4				(2*P_Number_of_Planes),
		BUS_MD_in_5						=>	MSB_Din_5				(2*P_Number_of_Planes),
		BUS_MD_in_6						=>	MSB_Din_6				(2*P_Number_of_Planes),
		BUS_MD_in_7						=>	MSB_Din_7				(2*P_Number_of_Planes),
		BUS_MD_in_rdy					=>	MSB_Din_rdy				(2*P_Number_of_Planes),
		BUS_MD_out_0					=>	MSB_Dout_0				(2*P_Number_of_Planes),
		BUS_MD_out_1					=>	MSB_Dout_1				(2*P_Number_of_Planes),
		BUS_MD_out_2					=>	MSB_Dout_2				(2*P_Number_of_Planes),
		BUS_MD_out_3					=>	MSB_Dout_3				(2*P_Number_of_Planes),
		BUS_MD_out_4					=>	MSB_Dout_4				(2*P_Number_of_Planes),
		BUS_MD_out_5					=>	MSB_Dout_5				(2*P_Number_of_Planes),
		BUS_MD_out_6					=>	MSB_Dout_6				(2*P_Number_of_Planes),
		BUS_MD_out_7					=>	MSB_Dout_7				(2*P_Number_of_Planes),
		BUS_MD_out_rdy					=>	MSB_Dout_rdy			(2*P_Number_of_Planes),
		--	Native side
		NAT_ready						=>	NAT_MPEU_ready,
		NAT_wait						=>	NAT_MPEU_wait,
		NAT_push						=>	NAT_MPEU_push,
		NAT_ack							=>	NAT_MPEU_ack,
		NAT_read						=>	NAT_MPEU_read,
		NAT_write						=>	NAT_MPEU_write,
		NAT_Add							=>	NAT_MPEU_Add,
		NAT_Cnt							=>	NAT_MPEU_Cnt,
		NAT_data_out_0					=>	NAT_MPEU_data_out_0,
		NAT_data_out_1					=>	NAT_MPEU_data_out_1,
		NAT_data_out_2					=>	NAT_MPEU_data_out_2,
		NAT_data_out_3					=>	NAT_MPEU_data_out_3,
		NAT_data_out_4					=>	NAT_MPEU_data_out_4,
		NAT_data_out_5					=>	NAT_MPEU_data_out_5,
		NAT_data_out_6					=>	NAT_MPEU_data_out_6,
		NAT_data_out_7					=>	NAT_MPEU_data_out_7,
		NAT_data_rdy					=>	NAT_MPEU_data_rdy,
		NAT_data_in_0					=>	NAT_MPEU_data_in_0,
		NAT_data_in_1					=>	NAT_MPEU_data_in_1,
		NAT_data_in_2					=>	NAT_MPEU_data_in_2,
		NAT_data_in_3					=>	NAT_MPEU_data_in_3,
		NAT_data_in_4					=>	NAT_MPEU_data_in_4,
		NAT_data_in_5					=>	NAT_MPEU_data_in_5,
		NAT_data_in_6					=>	NAT_MPEU_data_in_6,
		NAT_data_in_7					=>	NAT_MPEU_data_in_7,
		NAT_data_wen					=>	NAT_MPEU_data_wen);
	--------------------------------------------------------------------------------------
	OGM_2VCU							:	LMN_Gate
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	Slave BUS Side  (local)
		SBUS_CS							=>	SSB_CS			(2),
		SBUS_done						=>	SSB_done		(2),
		SBUS_wait						=>	SSB_wait		(2),
		SBUS_read						=>	SSB_read		(2),
		SBUS_write						=>	SSB_write		(2),
		SBUS_Add						=>	SSB_Add			(2),
		SBUS_Cnt						=>	SSB_Cnt			(2),
		SBUS_SD_out_0					=>	SSB_Dout_0		(2),
		SBUS_SD_out_1					=>	SSB_Dout_1		(2),
		SBUS_SD_out_2					=>	SSB_Dout_2		(2),
		SBUS_SD_out_3					=>	SSB_Dout_3		(2),
		SBUS_SD_out_4					=>	SSB_Dout_4		(2),
		SBUS_SD_out_5					=>	SSB_Dout_5		(2),
		SBUS_SD_out_6					=>	SSB_Dout_6		(2),
		SBUS_SD_out_7					=>	SSB_Dout_7		(2),
		SBUS_SD_out_rdy					=>	SSB_Dout_rdy	(2),
		SBUS_SD_in_0					=>	SSB_Din_0		(2),
		SBUS_SD_in_1					=>	SSB_Din_1		(2),
		SBUS_SD_in_2					=>	SSB_Din_2		(2),
		SBUS_SD_in_3					=>	SSB_Din_3		(2),
		SBUS_SD_in_4					=>	SSB_Din_4		(2),
		SBUS_SD_in_5					=>	SSB_Din_5		(2),
		SBUS_SD_in_6					=>	SSB_Din_6		(2),
		SBUS_SD_in_7					=>	SSB_Din_7		(2),
		SBUS_SD_in_rdy					=>	SSB_Din_rdy		(2),
		--	Master BUS Side	(global)
		MBUS_req						=>	OGM_2VCU_req,
		MBUS_grant						=>	OGM_2VCU_grant,
		MBUS_done						=>	OGM_2VCU_done,
		MBUS_wait						=>	OGM_2VCU_wait,
		MBUS_read						=>	OGM_2VCU_read,
		MBUS_write						=>	OGM_2VCU_write,
		MBUS_Add						=>	OGM_2VCU_Add,
		MBUS_Cnt						=>	OGM_2VCU_Cnt,
		MBUS_MD_in_0					=>	OGM_2VCU_MD_in_0,
		MBUS_MD_in_1					=>	OGM_2VCU_MD_in_1,
		MBUS_MD_in_2					=>	OGM_2VCU_MD_in_2,
		MBUS_MD_in_3					=>	OGM_2VCU_MD_in_3,
		MBUS_MD_in_4					=>	OGM_2VCU_MD_in_4,
		MBUS_MD_in_5					=>	OGM_2VCU_MD_in_5,
		MBUS_MD_in_6					=>	OGM_2VCU_MD_in_6,
		MBUS_MD_in_7					=>	OGM_2VCU_MD_in_7,
		MBUS_MD_in_rdy					=>	OGM_2VCU_MD_in_rdy,
		MBUS_MD_out_0					=>	OGM_2VCU_MD_out_0,
		MBUS_MD_out_1					=>	OGM_2VCU_MD_out_1,
		MBUS_MD_out_2					=>	OGM_2VCU_MD_out_2,
		MBUS_MD_out_3					=>	OGM_2VCU_MD_out_3,
		MBUS_MD_out_4					=>	OGM_2VCU_MD_out_4,
		MBUS_MD_out_5					=>	OGM_2VCU_MD_out_5,
		MBUS_MD_out_6					=>	OGM_2VCU_MD_out_6,
		MBUS_MD_out_7					=>	OGM_2VCU_MD_out_7,
		MBUS_MD_out_rdy					=>	OGM_2VCU_MD_out_rdy);
	--------------------------------------------------------------------------------------
	OGM_2GMN							:	LMN_Gate
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	Slave BUS Side  (local)
		SBUS_CS							=>	SSB_CS			(3),
		SBUS_done						=>	SSB_done		(3),
		SBUS_wait						=>	SSB_wait		(3),
		SBUS_read						=>	SSB_read		(3),
		SBUS_write						=>	SSB_write		(3),
		SBUS_Add						=>	SSB_Add			(3),
		SBUS_Cnt						=>	SSB_Cnt			(3),
		SBUS_SD_out_0					=>	SSB_Dout_0		(3),
		SBUS_SD_out_1					=>	SSB_Dout_1		(3),
		SBUS_SD_out_2					=>	SSB_Dout_2		(3),
		SBUS_SD_out_3					=>	SSB_Dout_3		(3),
		SBUS_SD_out_4					=>	SSB_Dout_4		(3),
		SBUS_SD_out_5					=>	SSB_Dout_5		(3),
		SBUS_SD_out_6					=>	SSB_Dout_6		(3),
		SBUS_SD_out_7					=>	SSB_Dout_7		(3),
		SBUS_SD_out_rdy					=>	SSB_Dout_rdy	(3),
		SBUS_SD_in_0					=>	SSB_Din_0		(3),
		SBUS_SD_in_1					=>	SSB_Din_1		(3),
		SBUS_SD_in_2					=>	SSB_Din_2		(3),
		SBUS_SD_in_3					=>	SSB_Din_3		(3),
		SBUS_SD_in_4					=>	SSB_Din_4		(3),
		SBUS_SD_in_5					=>	SSB_Din_5		(3),
		SBUS_SD_in_6					=>	SSB_Din_6		(3),
		SBUS_SD_in_7					=>	SSB_Din_7		(3),
		SBUS_SD_in_rdy					=>	SSB_Din_rdy		(3),
		--	Master BUS Side	(global)
		MBUS_req						=>	OGM_2GMN_req,
		MBUS_grant						=>	OGM_2GMN_grant,
		MBUS_done						=>	OGM_2GMN_done,
		MBUS_wait						=>	OGM_2GMN_wait,
		MBUS_read						=>	OGM_2GMN_read,
		MBUS_write						=>	OGM_2GMN_write,
		MBUS_Add						=>	OGM_2GMN_Add,
		MBUS_Cnt						=>	OGM_2GMN_Cnt,
		MBUS_MD_in_0					=>	OGM_2GMN_MD_in_0,
		MBUS_MD_in_1					=>	OGM_2GMN_MD_in_1,
		MBUS_MD_in_2					=>	OGM_2GMN_MD_in_2,
		MBUS_MD_in_3					=>	OGM_2GMN_MD_in_3,
		MBUS_MD_in_4					=>	OGM_2GMN_MD_in_4,
		MBUS_MD_in_5					=>	OGM_2GMN_MD_in_5,
		MBUS_MD_in_6					=>	OGM_2GMN_MD_in_6,
		MBUS_MD_in_7					=>	OGM_2GMN_MD_in_7,
		MBUS_MD_in_rdy					=>	OGM_2GMN_MD_in_rdy,
		MBUS_MD_out_0					=>	OGM_2GMN_MD_out_0,
		MBUS_MD_out_1					=>	OGM_2GMN_MD_out_1,
		MBUS_MD_out_2					=>	OGM_2GMN_MD_out_2,
		MBUS_MD_out_3					=>	OGM_2GMN_MD_out_3,
		MBUS_MD_out_4					=>	OGM_2GMN_MD_out_4,
		MBUS_MD_out_5					=>	OGM_2GMN_MD_out_5,
		MBUS_MD_out_6					=>	OGM_2GMN_MD_out_6,
		MBUS_MD_out_7					=>	OGM_2GMN_MD_out_7,
		MBUS_MD_out_rdy					=>	OGM_2GMN_MD_out_rdy);
	--------------------------------------------------------------------------------------
	IGM_2GMN							:	LMN_Gate
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	Slave BUS Side  (local)
		SBUS_CS							=>	IGM_2GMN_CS,
		SBUS_done						=>	IGM_2GMN_done,
		SBUS_wait						=>	IGM_2GMN_wait,
		SBUS_read						=>	IGM_2GMN_read,
		SBUS_write						=>	IGM_2GMN_write,
		SBUS_Add						=>	IGM_2GMN_Add,
		SBUS_Cnt						=>	IGM_2GMN_Cnt,
		SBUS_SD_out_0					=>	IGM_2GMN_SD_out_0,
		SBUS_SD_out_1					=>	IGM_2GMN_SD_out_1,
		SBUS_SD_out_2					=>	IGM_2GMN_SD_out_2,
		SBUS_SD_out_3					=>	IGM_2GMN_SD_out_3,
		SBUS_SD_out_4					=>	IGM_2GMN_SD_out_4,
		SBUS_SD_out_5					=>	IGM_2GMN_SD_out_5,
		SBUS_SD_out_6					=>	IGM_2GMN_SD_out_6,
		SBUS_SD_out_7					=>	IGM_2GMN_SD_out_7,
		SBUS_SD_out_rdy					=>	IGM_2GMN_SD_out_rdy,
		SBUS_SD_in_0					=>	IGM_2GMN_SD_in_0,
		SBUS_SD_in_1					=>	IGM_2GMN_SD_in_1,
		SBUS_SD_in_2					=>	IGM_2GMN_SD_in_2,
		SBUS_SD_in_3					=>	IGM_2GMN_SD_in_3,
		SBUS_SD_in_4					=>	IGM_2GMN_SD_in_4,
		SBUS_SD_in_5					=>	IGM_2GMN_SD_in_5,
		SBUS_SD_in_6					=>	IGM_2GMN_SD_in_6,
		SBUS_SD_in_7					=>	IGM_2GMN_SD_in_7,
		SBUS_SD_in_rdy					=>	IGM_2GMN_SD_in_rdy,
		--	Master BUS Side	(global)
		MBUS_req						=>	MSB_req			(2*P_Number_of_Planes+3),
		MBUS_grant						=>	MSB_grant		(2*P_Number_of_Planes+3),
		MBUS_done						=>	MSB_done		(2*P_Number_of_Planes+3),
		MBUS_wait						=>	MSB_wait		(2*P_Number_of_Planes+3),
		MBUS_read						=>	MSB_read		(2*P_Number_of_Planes+3),
		MBUS_write						=>	MSB_write		(2*P_Number_of_Planes+3),
		MBUS_Add						=>	MSB_Add			(2*P_Number_of_Planes+3),
		MBUS_Cnt						=>	MSB_Cnt			(2*P_Number_of_Planes+3),
		MBUS_MD_in_0					=>	MSB_Din_0		(2*P_Number_of_Planes+3),
		MBUS_MD_in_1					=>	MSB_Din_1		(2*P_Number_of_Planes+3),
		MBUS_MD_in_2					=>	MSB_Din_2		(2*P_Number_of_Planes+3),
		MBUS_MD_in_3					=>	MSB_Din_3		(2*P_Number_of_Planes+3),
		MBUS_MD_in_4					=>	MSB_Din_4		(2*P_Number_of_Planes+3),
		MBUS_MD_in_5					=>	MSB_Din_5		(2*P_Number_of_Planes+3),
		MBUS_MD_in_6					=>	MSB_Din_6		(2*P_Number_of_Planes+3),
		MBUS_MD_in_7					=>	MSB_Din_7		(2*P_Number_of_Planes+3),
		MBUS_MD_in_rdy					=>	MSB_Din_rdy		(2*P_Number_of_Planes+3),
		MBUS_MD_out_0					=>	MSB_Dout_0		(2*P_Number_of_Planes+3),
		MBUS_MD_out_1					=>	MSB_Dout_1		(2*P_Number_of_Planes+3),
		MBUS_MD_out_2					=>	MSB_Dout_2		(2*P_Number_of_Planes+3),
		MBUS_MD_out_3					=>	MSB_Dout_3		(2*P_Number_of_Planes+3),
		MBUS_MD_out_4					=>	MSB_Dout_4		(2*P_Number_of_Planes+3),
		MBUS_MD_out_5					=>	MSB_Dout_5		(2*P_Number_of_Planes+3),
		MBUS_MD_out_6					=>	MSB_Dout_6		(2*P_Number_of_Planes+3),
		MBUS_MD_out_7					=>	MSB_Dout_7		(2*P_Number_of_Planes+3),
		MBUS_MD_out_rdy					=>	MSB_Dout_rdy	(2*P_Number_of_Planes+3));
	--------------------------------------------------------------------------------------
	DMA									:	GMN_pass_DMA
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	Master Port (read)
		MR_req							=>	MSB_req			(2*P_Number_of_Planes+1),
		MR_grant						=>	MSB_grant		(2*P_Number_of_Planes+1),
		MR_done							=>	MSB_done		(2*P_Number_of_Planes+1),
		MR_wait							=>	MSB_wait		(2*P_Number_of_Planes+1),
		MR_read							=>	MSB_read		(2*P_Number_of_Planes+1),
		MR_write						=>	MSB_write		(2*P_Number_of_Planes+1),
		MR_Add							=>	MSB_Add			(2*P_Number_of_Planes+1),
		MR_Cnt							=>	MSB_Cnt			(2*P_Number_of_Planes+1),
		MR_Din_0						=>	MSB_Din_0		(2*P_Number_of_Planes+1),
		MR_Din_1						=>	MSB_Din_1		(2*P_Number_of_Planes+1),
		MR_Din_2						=>	MSB_Din_2		(2*P_Number_of_Planes+1),
		MR_Din_3						=>	MSB_Din_3		(2*P_Number_of_Planes+1),
		MR_Din_4						=>	MSB_Din_4		(2*P_Number_of_Planes+1),
		MR_Din_5						=>	MSB_Din_5		(2*P_Number_of_Planes+1),
		MR_Din_6						=>	MSB_Din_6		(2*P_Number_of_Planes+1),
		MR_Din_7						=>	MSB_Din_7		(2*P_Number_of_Planes+1),
		MR_Din_rdy						=>	MSB_Din_rdy		(2*P_Number_of_Planes+1),
		MR_Dout_0						=>	MSB_Dout_0		(2*P_Number_of_Planes+1),
		MR_Dout_1						=>	MSB_Dout_1		(2*P_Number_of_Planes+1),
		MR_Dout_2						=>	MSB_Dout_2		(2*P_Number_of_Planes+1),
		MR_Dout_3						=>	MSB_Dout_3		(2*P_Number_of_Planes+1),
		MR_Dout_4						=>	MSB_Dout_4		(2*P_Number_of_Planes+1),
		MR_Dout_5						=>	MSB_Dout_5		(2*P_Number_of_Planes+1),
		MR_Dout_6						=>	MSB_Dout_6		(2*P_Number_of_Planes+1),
		MR_Dout_7						=>	MSB_Dout_7		(2*P_Number_of_Planes+1),
		MR_Dout_rdy						=>	MSB_Dout_rdy	(2*P_Number_of_Planes+1),
		--	Master Port (write)
		MW_req							=>	MSB_req			(2*P_Number_of_Planes+2),
		MW_grant						=>	MSB_grant		(2*P_Number_of_Planes+2),
		MW_done							=>	MSB_done		(2*P_Number_of_Planes+2),
		MW_wait							=>	MSB_wait		(2*P_Number_of_Planes+2),
		MW_read							=>	MSB_read		(2*P_Number_of_Planes+2),
		MW_write						=>	MSB_write		(2*P_Number_of_Planes+2),
		MW_Add							=>	MSB_Add			(2*P_Number_of_Planes+2),
		MW_Cnt							=>	MSB_Cnt			(2*P_Number_of_Planes+2),
		MW_Din_0						=>	MSB_Din_0		(2*P_Number_of_Planes+2),
		MW_Din_1						=>	MSB_Din_1		(2*P_Number_of_Planes+2),
		MW_Din_2						=>	MSB_Din_2		(2*P_Number_of_Planes+2),
		MW_Din_3						=>	MSB_Din_3		(2*P_Number_of_Planes+2),
		MW_Din_4						=>	MSB_Din_4		(2*P_Number_of_Planes+2),
		MW_Din_5						=>	MSB_Din_5		(2*P_Number_of_Planes+2),
		MW_Din_6						=>	MSB_Din_6		(2*P_Number_of_Planes+2),
		MW_Din_7						=>	MSB_Din_7		(2*P_Number_of_Planes+2),
		MW_Din_rdy						=>	MSB_Din_rdy		(2*P_Number_of_Planes+2),
		MW_Dout_0						=>	MSB_Dout_0		(2*P_Number_of_Planes+2),
		MW_Dout_1						=>	MSB_Dout_1		(2*P_Number_of_Planes+2),
		MW_Dout_2						=>	MSB_Dout_2		(2*P_Number_of_Planes+2),
		MW_Dout_3						=>	MSB_Dout_3		(2*P_Number_of_Planes+2),
		MW_Dout_4						=>	MSB_Dout_4		(2*P_Number_of_Planes+2),
		MW_Dout_5						=>	MSB_Dout_5		(2*P_Number_of_Planes+2),
		MW_Dout_6						=>	MSB_Dout_6		(2*P_Number_of_Planes+2),
		MW_Dout_7						=>	MSB_Dout_7		(2*P_Number_of_Planes+2),
		MW_Dout_rdy						=>	MSB_Dout_rdy	(2*P_Number_of_Planes+2),
		--	Transaction	req
		TR_start						=>	TR_start,
		TR_ready						=>	TR_ready,
		TR_R_Add						=>	TR_R_Add,
		TR_R_Cnt						=>	TR_R_Cnt,
		TR_W_Add						=>	TR_W_Add,
		TR_W_Cnt						=>	TR_W_Cnt);
	--------------------------------------------------------------------------------------
	Mem_Port_0_IF						:	LMN_Mem_IF
	GENERIC	MAP(
		addr_width						=>	P_LMN_Mem_Add_width)
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	BUS
		BUS_CS							=>	SSB_CS			(0),
		BUS_done						=>	SSB_done		(0),
		BUS_wait						=>	SSB_wait		(0),
		BUS_read						=>	SSB_read		(0),
		BUS_write						=>	SSB_write		(0),
		BUS_Add							=>	SSB_Add			(0),
		BUS_Cnt							=>	SSB_Cnt			(0),
		BUS_SD_in_0						=>	SSB_Din_0		(0),
		BUS_SD_in_1						=>	SSB_Din_1		(0),
		BUS_SD_in_2						=>	SSB_Din_2		(0),
		BUS_SD_in_3						=>	SSB_Din_3		(0),
		BUS_SD_in_4						=>	SSB_Din_4		(0),
		BUS_SD_in_5						=>	SSB_Din_5		(0),
		BUS_SD_in_6						=>	SSB_Din_6		(0),
		BUS_SD_in_7						=>	SSB_Din_7		(0),
		BUS_SD_in_rdy					=>	SSB_Din_rdy		(0),
		BUS_SD_out_0					=>	SSB_Dout_0		(0),
		BUS_SD_out_1					=>	SSB_Dout_1		(0),
		BUS_SD_out_2					=>	SSB_Dout_2		(0),
		BUS_SD_out_3					=>	SSB_Dout_3		(0),
		BUS_SD_out_4					=>	SSB_Dout_4		(0),
		BUS_SD_out_5					=>	SSB_Dout_5		(0),
		BUS_SD_out_6					=>	SSB_Dout_6		(0),
		BUS_SD_out_7					=>	SSB_Dout_7		(0),
		BUS_SD_out_rdy					=>	SSB_Dout_rdy	(0),
		--	MEM
		MEM_Add							=>	MEM_P0_Add,
		MEM_wen							=>	MEM_P0_wen,
		MEM_Din_0						=>	MEM_P0_Din_0,
		MEM_Din_1						=>	MEM_P0_Din_1,
		MEM_Din_2						=>	MEM_P0_Din_2,
		MEM_Din_3						=>	MEM_P0_Din_3,
		MEM_Din_4						=>	MEM_P0_Din_4,
		MEM_Din_5						=>	MEM_P0_Din_5,
		MEM_Din_6						=>	MEM_P0_Din_6,
		MEM_Din_7						=>	MEM_P0_Din_7,
		MEM_Dout_0						=>	MEM_P0_Dout_0,
		MEM_Dout_1						=>	MEM_P0_Dout_1,
		MEM_Dout_2						=>	MEM_P0_Dout_2,
		MEM_Dout_3						=>	MEM_P0_Dout_3,
		MEM_Dout_4						=>	MEM_P0_Dout_4,
		MEM_Dout_5						=>	MEM_P0_Dout_5,
		MEM_Dout_6						=>	MEM_P0_Dout_6,
		MEM_Dout_7						=>	MEM_P0_Dout_7);
	--------------------------------------------------------------------------------------
	Mem_Port_1_IF						:	LMN_Mem_IF
	GENERIC	MAP(
		addr_width						=>	P_LMN_Mem_Add_width)
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	BUS
		BUS_CS							=>	SSB_CS			(1),
		BUS_done						=>	SSB_done		(1),
		BUS_wait						=>	SSB_wait		(1),
		BUS_read						=>	SSB_read		(1),
		BUS_write						=>	SSB_write		(1),
		BUS_Add							=>	SSB_Add			(1),
		BUS_Cnt							=>	SSB_Cnt			(1),
		BUS_SD_in_0						=>	SSB_Din_0		(1),
		BUS_SD_in_1						=>	SSB_Din_1		(1),
		BUS_SD_in_2						=>	SSB_Din_2		(1),
		BUS_SD_in_3						=>	SSB_Din_3		(1),
		BUS_SD_in_4						=>	SSB_Din_4		(1),
		BUS_SD_in_5						=>	SSB_Din_5		(1),
		BUS_SD_in_6						=>	SSB_Din_6		(1),
		BUS_SD_in_7						=>	SSB_Din_7		(1),
		BUS_SD_in_rdy					=>	SSB_Din_rdy		(1),
		BUS_SD_out_0					=>	SSB_Dout_0		(1),
		BUS_SD_out_1					=>	SSB_Dout_1		(1),
		BUS_SD_out_2					=>	SSB_Dout_2		(1),
		BUS_SD_out_3					=>	SSB_Dout_3		(1),
		BUS_SD_out_4					=>	SSB_Dout_4		(1),
		BUS_SD_out_5					=>	SSB_Dout_5		(1),
		BUS_SD_out_6					=>	SSB_Dout_6		(1),
		BUS_SD_out_7					=>	SSB_Dout_7		(1),
		BUS_SD_out_rdy					=>	SSB_Dout_rdy	(1),
		--	MEM
		MEM_Add							=>	MEM_P1_Add,
		MEM_wen							=>	MEM_P1_wen,
		MEM_Din_0						=>	MEM_P1_Din_0,
		MEM_Din_1						=>	MEM_P1_Din_1,
		MEM_Din_2						=>	MEM_P1_Din_2,
		MEM_Din_3						=>	MEM_P1_Din_3,
		MEM_Din_4						=>	MEM_P1_Din_4,
		MEM_Din_5						=>	MEM_P1_Din_5,
		MEM_Din_6						=>	MEM_P1_Din_6,
		MEM_Din_7						=>	MEM_P1_Din_7,
		MEM_Dout_0						=>	MEM_P1_Dout_0,
		MEM_Dout_1						=>	MEM_P1_Dout_1,
		MEM_Dout_2						=>	MEM_P1_Dout_2,
		MEM_Dout_3						=>	MEM_P1_Dout_3,
		MEM_Dout_4						=>	MEM_P1_Dout_4,
		MEM_Dout_5						=>	MEM_P1_Dout_5,
		MEM_Dout_6						=>	MEM_P1_Dout_6,
		MEM_Dout_7						=>	MEM_P1_Dout_7);
	--------------------------------------------------------------------------------------
	MEMORY								:	LMN_memory_8_512X16_2_P
	PORT	MAP(	
		clk								=>	clk,
		MEM_1_Add						=>	MEM_P0_Add,
		MEM_1_wen						=>	MEM_P0_wen,
		MEM_1_Dout_0					=>	MEM_P0_Din_0,
		MEM_1_Dout_1					=>	MEM_P0_Din_1,
		MEM_1_Dout_2					=>	MEM_P0_Din_2,
		MEM_1_Dout_3					=>	MEM_P0_Din_3,
		MEM_1_Dout_4					=>	MEM_P0_Din_4,
		MEM_1_Dout_5					=>	MEM_P0_Din_5,
		MEM_1_Dout_6					=>	MEM_P0_Din_6,
		MEM_1_Dout_7					=>	MEM_P0_Din_7,
		MEM_1_Din_0						=>	MEM_P0_Dout_0,
		MEM_1_Din_1						=>	MEM_P0_Dout_1,
		MEM_1_Din_2						=>	MEM_P0_Dout_2,
		MEM_1_Din_3						=>	MEM_P0_Dout_3,
		MEM_1_Din_4						=>	MEM_P0_Dout_4,
		MEM_1_Din_5						=>	MEM_P0_Dout_5,
		MEM_1_Din_6						=>	MEM_P0_Dout_6,
		MEM_1_Din_7						=>	MEM_P0_Dout_7,
		MEM_2_Add						=>	MEM_P1_Add,
		MEM_2_wen						=>	MEM_P1_wen,
		MEM_2_Dout_0					=>	MEM_P1_Din_0,
		MEM_2_Dout_1					=>	MEM_P1_Din_1,
		MEM_2_Dout_2					=>	MEM_P1_Din_2,
		MEM_2_Dout_3					=>	MEM_P1_Din_3,
		MEM_2_Dout_4					=>	MEM_P1_Din_4,
		MEM_2_Dout_5					=>	MEM_P1_Din_5,
		MEM_2_Dout_6					=>	MEM_P1_Din_6,
		MEM_2_Dout_7					=>	MEM_P1_Din_7,
		MEM_2_Din_0						=>	MEM_P1_Dout_0,
		MEM_2_Din_1						=>	MEM_P1_Dout_1,
		MEM_2_Din_2						=>	MEM_P1_Dout_2,
		MEM_2_Din_3						=>	MEM_P1_Dout_3,
		MEM_2_Din_4						=>	MEM_P1_Dout_4,
		MEM_2_Din_5						=>	MEM_P1_Dout_5,
		MEM_2_Din_6						=>	MEM_P1_Dout_6,
		MEM_2_Din_7						=>	MEM_P1_Dout_7);
	--------------------------------------------------------------------------------------
	Arbiter								:	LMN_Arbiter_Fixed_way_complete
	GENERIC	MAP(
		MASTER_CNT						=>	NOM,
		SLAVE_CNT						=>	NOS,
		SM_size							=>	SM_size,
		ways							=>	P_LMN_Number_of_ways+1,
		Name							=>	"LMN_Arb")
	PORT	MAP(
		clk								=>	clk,
		rst								=>	rst,
		--	Master Port
		Master_Address					=>	MSB_Add,
		Master_req						=>	MSB_req,
		Master_grant					=>	MSB_grant,
		Master_MSM						=>	Arb_M_MSM,
		--	Slave Port
		Slave_min_add					=>	P_LMN_MMAP(LMN_ROW_POS,	LMN_COL_POS, 0),
		Slave_max_add					=>	P_LMN_MMAP(LMN_ROW_POS,	LMN_COL_POS, 1),
		Slave_CS						=>	SSB_CS,
		Slave_SSM						=>	Arb_S_SSM);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	Arb_master_encode					:	FOR i IN NOM-1		DOWNTO 0 GENERATE
		Arb_MSM_encode					:	FOR j IN SM_size-1	DOWNTO 0 GENERATE
			MSB_MSM(i)(j)				<=	Arb_M_MSM(i,j);
		END GENERATE;
	END GENERATE;
	--------------------------------------------------------------------------------------
	Arb_slave_encode					:	FOR i IN NOS-1		DOWNTO 0 GENERATE
		Arb_SSM_encode					:	FOR j IN SM_size-1	DOWNTO 0 GENERATE
			SSB_SSM(i)(j)				<=	Arb_S_SSM(i,j);
		END GENERATE;
	END GENERATE;
	--------------------------------------------------------------------------------------
	-- Registered response mux at the LMN hierarchy boundary.  Control and
	-- payload are sampled together for each master.
	PROCESS (clk, rst)
	BEGIN
		IF rst = '1' THEN
			MSB_done		<= (OTHERS => '0');
			MSB_wait_read <= (OTHERS => '1');
			MSB_Din_0		<= (OTHERS => (OTHERS => '0'));
			MSB_Din_1		<= (OTHERS => (OTHERS => '0'));
			MSB_Din_2		<= (OTHERS => (OTHERS => '0'));
			MSB_Din_3		<= (OTHERS => (OTHERS => '0'));
			MSB_Din_4		<= (OTHERS => (OTHERS => '0'));
			MSB_Din_5		<= (OTHERS => (OTHERS => '0'));
			MSB_Din_6		<= (OTHERS => (OTHERS => '0'));
			MSB_Din_7		<= (OTHERS => (OTHERS => '0'));
			MSB_Din_rdy	<= (OTHERS => '0');
		ELSIF rising_edge(clk) THEN
			FOR i IN NOM-1 DOWNTO 0 LOOP
				MSB_done	(i) <= SSB_done	(my_to_uint(MSB_MSM(i)));
				MSB_wait_read(i) <= SSB_wait(my_to_uint(MSB_MSM(i)));
				MSB_Din_0	(i) <= SSB_Dout_0	(my_to_uint(MSB_MSM(i)));
				MSB_Din_1	(i) <= SSB_Dout_1	(my_to_uint(MSB_MSM(i)));
				MSB_Din_2	(i) <= SSB_Dout_2	(my_to_uint(MSB_MSM(i)));
				MSB_Din_3	(i) <= SSB_Dout_3	(my_to_uint(MSB_MSM(i)));
				MSB_Din_4	(i) <= SSB_Dout_4	(my_to_uint(MSB_MSM(i)));
				MSB_Din_5	(i) <= SSB_Dout_5	(my_to_uint(MSB_MSM(i)));
				MSB_Din_6	(i) <= SSB_Dout_6	(my_to_uint(MSB_MSM(i)));
				MSB_Din_7	(i) <= SSB_Dout_7	(my_to_uint(MSB_MSM(i)));
				MSB_Din_rdy(i) <= SSB_Dout_rdy(my_to_uint(MSB_MSM(i)));
			END LOOP;
		END IF;
	END PROCESS;
	----------------------------------------------------------------------------------
	-- Each master has a two-beat write queue.  Its full bit is local,
	-- registered backpressure; payload stays fixed until its selected slave
	-- accepts the beat.
	LMN_Write_Queue_Gen : FOR i IN NOM-1 DOWNTO 0 GENERATE
		PROCESS (clk, rst)
			VARIABLE sel_slv : INTEGER RANGE 0 TO NOS-1;
			VARIABLE pop_wq : BOOLEAN;
			VARIABLE push_wq : BOOLEAN;
		BEGIN
			IF rst = '1' THEN
				MSB_WQ_count(i) <= 0;
				MSB_WQ_0(i) <= (OTHERS => '0'); MSB_WQ_1(i) <= (OTHERS => '0');
				MSB_WQ_2(i) <= (OTHERS => '0'); MSB_WQ_3(i) <= (OTHERS => '0');
				MSB_WQ_4(i) <= (OTHERS => '0'); MSB_WQ_5(i) <= (OTHERS => '0');
				MSB_WQ_6(i) <= (OTHERS => '0'); MSB_WQ_7(i) <= (OTHERS => '0');
				MSB_WQ_b0(i) <= (OTHERS => '0'); MSB_WQ_b1(i) <= (OTHERS => '0');
				MSB_WQ_b2(i) <= (OTHERS => '0'); MSB_WQ_b3(i) <= (OTHERS => '0');
				MSB_WQ_b4(i) <= (OTHERS => '0'); MSB_WQ_b5(i) <= (OTHERS => '0');
				MSB_WQ_b6(i) <= (OTHERS => '0'); MSB_WQ_b7(i) <= (OTHERS => '0');
			ELSIF rising_edge(clk) THEN
				sel_slv := my_to_uint(MSB_MSM(i));
				pop_wq := MSB_WQ_count(i) > 0 AND SSB_CS(sel_slv) = '1' AND SSB_wait(sel_slv) = '0';
				push_wq := MSB_WQ_count(i) < 2 AND MSB_write(i) = '1' AND MSB_Dout_rdy(i) = '1';
				IF pop_wq AND push_wq THEN
					IF MSB_WQ_count(i) = 1 THEN
						MSB_WQ_0(i) <= MSB_Dout_0(i); MSB_WQ_1(i) <= MSB_Dout_1(i);
						MSB_WQ_2(i) <= MSB_Dout_2(i); MSB_WQ_3(i) <= MSB_Dout_3(i);
						MSB_WQ_4(i) <= MSB_Dout_4(i); MSB_WQ_5(i) <= MSB_Dout_5(i);
						MSB_WQ_6(i) <= MSB_Dout_6(i); MSB_WQ_7(i) <= MSB_Dout_7(i);
					END IF;
				ELSIF pop_wq THEN
					IF MSB_WQ_count(i) = 2 THEN
						MSB_WQ_0(i) <= MSB_WQ_b0(i); MSB_WQ_1(i) <= MSB_WQ_b1(i);
						MSB_WQ_2(i) <= MSB_WQ_b2(i); MSB_WQ_3(i) <= MSB_WQ_b3(i);
						MSB_WQ_4(i) <= MSB_WQ_b4(i); MSB_WQ_5(i) <= MSB_WQ_b5(i);
						MSB_WQ_6(i) <= MSB_WQ_b6(i); MSB_WQ_7(i) <= MSB_WQ_b7(i);
						MSB_WQ_count(i) <= 1;
					ELSE
						MSB_WQ_count(i) <= 0;
					END IF;
				ELSIF push_wq THEN
					IF MSB_WQ_count(i) = 0 THEN
						MSB_WQ_0(i) <= MSB_Dout_0(i); MSB_WQ_1(i) <= MSB_Dout_1(i);
						MSB_WQ_2(i) <= MSB_Dout_2(i); MSB_WQ_3(i) <= MSB_Dout_3(i);
						MSB_WQ_4(i) <= MSB_Dout_4(i); MSB_WQ_5(i) <= MSB_Dout_5(i);
						MSB_WQ_6(i) <= MSB_Dout_6(i); MSB_WQ_7(i) <= MSB_Dout_7(i);
						MSB_WQ_count(i) <= 1;
					ELSE
						MSB_WQ_b0(i) <= MSB_Dout_0(i); MSB_WQ_b1(i) <= MSB_Dout_1(i);
						MSB_WQ_b2(i) <= MSB_Dout_2(i); MSB_WQ_b3(i) <= MSB_Dout_3(i);
						MSB_WQ_b4(i) <= MSB_Dout_4(i); MSB_WQ_b5(i) <= MSB_Dout_5(i);
						MSB_WQ_b6(i) <= MSB_Dout_6(i); MSB_WQ_b7(i) <= MSB_Dout_7(i);
						MSB_WQ_count(i) <= 2;
					END IF;
				END IF;
			END IF;
		END PROCESS;
		MSB_WQ_full(i) <= '1' WHEN MSB_WQ_count(i) = 2 ELSE '0';
		MSB_WQ_valid(i) <= '1' WHEN MSB_WQ_count(i) > 0 ELSE '0';
		MSB_wait(i) <= '1' WHEN MSB_WQ_full(i) = '1' ELSE
						'0' WHEN MSB_write(i) = '1' AND MSB_req(i) = '1' ELSE
						MSB_wait_read(i) WHEN MSB_read(i) = '1' ELSE '1';
	END GENERATE;
	-- Request-side mux remains combinational.
	PROCESS (SSB_SSM, MSB_read, MSB_write, MSB_Add, MSB_Cnt,
			 MSB_WQ_valid, MSB_WQ_0, MSB_WQ_1, MSB_WQ_2, MSB_WQ_3,
			 MSB_WQ_4, MSB_WQ_5, MSB_WQ_6, MSB_WQ_7)
	BEGIN
		FOR	i	IN NOS-1	DOWNTO	0	LOOP
			-- Only the buffered beat is visible to the slave.  This keeps its
			-- payload stable while the slave's registered wait is asserted.
			SSB_read	(i)				<=	MSB_read	(my_to_uint(SSB_SSM(i)));
			SSB_write	(i)				<=	MSB_write	(my_to_uint(SSB_SSM(i)));
			SSB_Add		(i)				<=	MSB_Add		(my_to_uint(SSB_SSM(i)));
			SSB_Cnt		(i)				<=	MSB_Cnt		(my_to_uint(SSB_SSM(i)));
			SSB_Din_0	(i)				<=	MSB_WQ_0	(my_to_uint(SSB_SSM(i)));
			SSB_Din_1	(i)				<=	MSB_WQ_1	(my_to_uint(SSB_SSM(i)));
			SSB_Din_2	(i)				<=	MSB_WQ_2	(my_to_uint(SSB_SSM(i)));
			SSB_Din_3	(i)				<=	MSB_WQ_3	(my_to_uint(SSB_SSM(i)));
			SSB_Din_4	(i)				<=	MSB_WQ_4	(my_to_uint(SSB_SSM(i)));
			SSB_Din_5	(i)				<=	MSB_WQ_5	(my_to_uint(SSB_SSM(i)));
			SSB_Din_6	(i)				<=	MSB_WQ_6	(my_to_uint(SSB_SSM(i)));
			SSB_Din_7	(i)				<=	MSB_WQ_7	(my_to_uint(SSB_SSM(i)));
			SSB_Din_rdy	(i)				<=	MSB_WQ_valid(my_to_uint(SSB_SSM(i)));
		END LOOP;
		----------------------------------------------------------------------------------
	END PROCESS;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
END Behavioral;
	
	
	
	
	
	

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE work.my_pack_v2.ALL;

entity OCH_buffer_8_32X16 is
	PORT(
		clk					:	IN	std_logic;
		wen					:	IN	std_logic;
		idle				:	IN	std_logic;
		write_add			:	IN	std_logic_vector(P_OFM_Add_size-1		DOWNTO	0);
		read_add_1			:	IN	std_logic_vector(P_OFM_Add_size-1		DOWNTO	0);
		wide_R_addr			:	IN	std_logic_vector(P_OFM_Add_size-1		DOWNTO	0);
		data_in				:	IN	std_logic_vector(P_word_size-1			DOWNTO	0);
		data_out_1			:	OUT	std_logic_vector(P_word_size-1			DOWNTO	0);
		wide_R_data_0		:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO	0);
		wide_R_data_1		:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO	0);
		wide_R_data_2		:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO	0);
		wide_R_data_3		:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO	0);
		wide_R_data_4		:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO	0);
		wide_R_data_5		:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO	0);
		wide_R_data_6		:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO	0);
		wide_R_data_7		:	OUT	std_logic_vector(P_MEMH_word_size-1		DOWNTO	0));
end OCH_buffer_8_32X16;

architecture Behavioral of OCH_buffer_8_32X16 is
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	--	COMPONENTS
	------------------------------------------------------------------------
	COMPONENT	sram_32X16_freepdk45_2rw
	PORT(
		-- Port 0: RW
		clk0				:	IN	std_logic;		
		csb0				:	IN	std_logic;		
		web0				:	IN	std_logic;		
		addr0				:	IN	std_logic_vector(4						DOWNTO	0);
		din0				:	IN	std_logic_vector(15						DOWNTO	0);
		dout0				:	OUT	std_logic_vector(15						DOWNTO	0);
		-- Port 1: RW	
		clk1				:	IN	std_logic;		
		csb1				:	IN	std_logic;		
		web1				:	IN	std_logic;		
		addr1				:	IN	std_logic_vector(4						DOWNTO	0);
		din1				:	IN	std_logic_vector(15						DOWNTO	0);
		dout1				:	OUT	std_logic_vector(15						DOWNTO	0));
	END COMPONENT;
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	--	SIGNALs
	------------------------------------------------------------------------
	SIGNAL	wen_n			:	std_logic_vector(7							DOWNTO	0);
	SIGNAL	read_addr		:	std_logic_vector(P_OFM_Add_size-1			DOWNTO	0);
	SIGNAL	read_data_0		:	std_logic_vector(P_MEMH_word_size-1			DOWNTO	0);
	SIGNAL	read_data_1		:	std_logic_vector(P_MEMH_word_size-1			DOWNTO	0);
	SIGNAL	read_data_2		:	std_logic_vector(P_MEMH_word_size-1			DOWNTO	0);
	SIGNAL	read_data_3		:	std_logic_vector(P_MEMH_word_size-1			DOWNTO	0);
	SIGNAL	read_data_4		:	std_logic_vector(P_MEMH_word_size-1			DOWNTO	0);
	SIGNAL	read_data_5		:	std_logic_vector(P_MEMH_word_size-1			DOWNTO	0);
	SIGNAL	read_data_6		:	std_logic_vector(P_MEMH_word_size-1			DOWNTO	0);
	SIGNAL	read_data_7		:	std_logic_vector(P_MEMH_word_size-1			DOWNTO	0);
	------------------------------------------------------------------------
	------------------------------------------------------------------------
begin
	------------------------------------------------------------------------
	--	SIGNALING
	------------------------------------------------------------------------
	PROCESS (wen, write_add)
	BEGIN
		wen_n				<=	(OTHERS	=>	'1');
		CASE	write_add(2	DOWNTO	0)	IS
			WHEN	"000"	=>	wen_n(0)	<=	NOT	wen;
			WHEN	"001"	=>	wen_n(1)	<=	NOT	wen;
			WHEN	"010"	=>	wen_n(2)	<=	NOT	wen;
			WHEN	"011"	=>	wen_n(3)	<=	NOT	wen;
			WHEN	"100"	=>	wen_n(4)	<=	NOT	wen;
			WHEN	"101"	=>	wen_n(5)	<=	NOT	wen;
			WHEN	"110"	=>	wen_n(6)	<=	NOT	wen;
			WHEN	"111"	=>	wen_n(7)	<=	NOT	wen;
			WHEN	OTHERS	=>	NULL;
		END CASE;
	END PROCESS;
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	wide_R_data_0			<=	read_data_0;
	wide_R_data_1			<=	read_data_1;
	wide_R_data_2			<=	read_data_2;
	wide_R_data_3			<=	read_data_3;
	wide_R_data_4			<=	read_data_4;
	wide_R_data_5			<=	read_data_5;
	wide_R_data_6			<=	read_data_6;
	wide_R_data_7			<=	read_data_7;
	read_addr				<=	wide_R_addr	WHEN	idle = '1' ElSE		read_add_1;
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	PROCESS (	read_add_1,
				read_data_0,
				read_data_1,
				read_data_2,
				read_data_3,
				read_data_4,
				read_data_5,
				read_data_6,
				read_data_7)
	BEGIN
		CASE	read_add_1(2	DOWNTO	0)	IS
			WHEN	"000"	=>	data_out_1	<=	read_data_0;
			WHEN	"001"	=>	data_out_1	<=	read_data_1;
			WHEN	"010"	=>	data_out_1	<=	read_data_2;
			WHEN	"011"	=>	data_out_1	<=	read_data_3;
			WHEN	"100"	=>	data_out_1	<=	read_data_4;
			WHEN	"101"	=>	data_out_1	<=	read_data_5;
			WHEN	"110"	=>	data_out_1	<=	read_data_6;
			WHEN	"111"	=>	data_out_1	<=	read_data_7;
			WHEN	OTHERS	=>	data_out_1	<=	read_data_0;
		END CASE;
	END PROCESS;
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	--	INSTANCES
	------------------------------------------------------------------------
	SRAM_BANK_0				:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk,
		csb0				=>	'0',
		web0				=>	wen_n		(0),
		addr0				=>	write_add	(P_OFM_Add_size-1		DOWNTO	3	),
		din0				=>	data_in,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_addr	(P_OFM_Add_size-1		DOWNTO	3	),
		din1				=>	X"0000",
		dout1				=>	read_data_0);
	------------------------------------------------------------------------
	SRAM_BANK_1				:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk,
		csb0				=>	'0',
		web0				=>	wen_n		(1),
		addr0				=>	write_add	(P_OFM_Add_size-1		DOWNTO	3	),
		din0				=>	data_in,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_addr	(P_OFM_Add_size-1		DOWNTO	3	),
		din1				=>	X"0000",
		dout1				=>	read_data_1);
	------------------------------------------------------------------------
	SRAM_BANK_2				:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk,
		csb0				=>	'0',
		web0				=>	wen_n		(2),
		addr0				=>	write_add	(P_OFM_Add_size-1		DOWNTO	3	),
		din0				=>	data_in,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_addr	(P_OFM_Add_size-1		DOWNTO	3	),
		din1				=>	X"0000",
		dout1				=>	read_data_2);
	------------------------------------------------------------------------
	SRAM_BANK_3				:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk,
		csb0				=>	'0',
		web0				=>	wen_n		(3),
		addr0				=>	write_add	(P_OFM_Add_size-1		DOWNTO	3	),
		din0				=>	data_in,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_addr	(P_OFM_Add_size-1		DOWNTO	3	),
		din1				=>	X"0000",
		dout1				=>	read_data_3);
	------------------------------------------------------------------------
	SRAM_BANK_4				:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk,
		csb0				=>	'0',
		web0				=>	wen_n		(4),
		addr0				=>	write_add	(P_OFM_Add_size-1		DOWNTO	3	),
		din0				=>	data_in,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_addr	(P_OFM_Add_size-1		DOWNTO	3	),
		din1				=>	X"0000",
		dout1				=>	read_data_4);
	------------------------------------------------------------------------
	SRAM_BANK_5				:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk,
		csb0				=>	'0',
		web0				=>	wen_n		(5),
		addr0				=>	write_add	(P_OFM_Add_size-1		DOWNTO	3	),
		din0				=>	data_in,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_addr	(P_OFM_Add_size-1		DOWNTO	3	),
		din1				=>	X"0000",
		dout1				=>	read_data_5);
	------------------------------------------------------------------------
	SRAM_BANK_6				:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk,
		csb0				=>	'0',
		web0				=>	wen_n		(6),
		addr0				=>	write_add	(P_OFM_Add_size-1		DOWNTO	3	),
		din0				=>	data_in,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_addr	(P_OFM_Add_size-1		DOWNTO	3	),
		din1				=>	X"0000",
		dout1				=>	read_data_6);
	------------------------------------------------------------------------
	SRAM_BANK_7				:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk,
		csb0				=>	'0',
		web0				=>	wen_n		(7),
		addr0				=>	write_add	(P_OFM_Add_size-1		DOWNTO	3	),
		din0				=>	data_in,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_addr	(P_OFM_Add_size-1		DOWNTO	3	),
		din1				=>	X"0000",
		dout1				=>	read_data_7);
	------------------------------------------------------------------------
	------------------------------------------------------------------------
	--	ASSERTION
	------------------------------------------------------------------------
	FlipFlop_Gen			:	IF	NOT((P_IFM_Add_size = 8) AND (P_word_size = 16) AND (P_MEMH_word_size = 128)) GENERATE
		ASSERT	true		REPORT	"ERROR, Invalid Generic Parameter"	SEVERITY	FAILURE;
	END GENERATE;
	------------------------------------------------------------------------
	------------------------------------------------------------------------
end Behavioral;



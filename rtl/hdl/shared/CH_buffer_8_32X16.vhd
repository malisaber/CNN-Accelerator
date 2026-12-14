library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE work.my_pack_v2.ALL;

entity CH_buffer_8_32X16 is
	PORT(
		clk					:	IN	std_logic;
		clk_w				:	IN	std_logic;
		rst					:	IN	std_logic;
		wen					:	IN	std_logic;
		read_add			:	IN	std_logic_vector(P_IFM_Add_size-1	DOWNTO 0);
		write_add			:	IN	std_logic_vector(P_IFM_Add_size-1	DOWNTO 0);
		data_in_0			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_1			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_2			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_3			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_4			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_5			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_6			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_in_7			:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_out			:	OUT	std_logic_vector(P_word_size-1		DOWNTO 0));
end CH_buffer_8_32X16;

architecture Behavioral of CH_buffer_8_32X16 is
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	COMPONENT	sram_32X16_freepdk45_2rw
	PORT(
		-- Port 0: RW
		clk0				:	IN	std_logic;		
		csb0				:	IN	std_logic;		
		web0				:	IN	std_logic;		
		addr0				:	IN	std_logic_vector(4	DOWNTO 0);
		din0				:	IN	std_logic_vector(15	DOWNTO 0);
		dout0				:	OUT	std_logic_vector(15	DOWNTO 0);
		-- Port 1: RW	
		clk1				:	IN	std_logic;		
		csb1				:	IN	std_logic;		
		web1				:	IN	std_logic;		
		addr1				:	IN	std_logic_vector(4	DOWNTO 0);
		din1				:	IN	std_logic_vector(15	DOWNTO 0);
		dout1				:	OUT	std_logic_vector(15	DOWNTO 0));
	END COMPONENT;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	SIGNAL	wen_n			:	std_logic;
	SIGNAL	read_data_0		:	std_logic_vector(P_MEMH_word_size-1	DOWNTO	0);
	SIGNAL	read_data_1		:	std_logic_vector(P_MEMH_word_size-1	DOWNTO	0);
	SIGNAL	read_data_2		:	std_logic_vector(P_MEMH_word_size-1	DOWNTO	0);
	SIGNAL	read_data_3		:	std_logic_vector(P_MEMH_word_size-1	DOWNTO	0);
	SIGNAL	read_data_4		:	std_logic_vector(P_MEMH_word_size-1	DOWNTO	0);
	SIGNAL	read_data_5		:	std_logic_vector(P_MEMH_word_size-1	DOWNTO	0);
	SIGNAL	read_data_6		:	std_logic_vector(P_MEMH_word_size-1	DOWNTO	0);
	SIGNAL	read_data_7		:	std_logic_vector(P_MEMH_word_size-1	DOWNTO	0);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
begin
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	wen_n					<=	NOT	wen;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	SRAM_BANK_15DT0			:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in_0,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data_0);
	--------------------------------------------------------------------------------------
	SRAM_BANK_31DT16		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in_1,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data_1);
	--------------------------------------------------------------------------------------
	SRAM_BANK_47DT32		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in_2,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data_2);
	--------------------------------------------------------------------------------------
	SRAM_BANK_63DT48		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in_3,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data_3);
	--------------------------------------------------------------------------------------
	SRAM_BANK_79DT64		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in_4,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data_4);
	--------------------------------------------------------------------------------------
	SRAM_BANK_95DT80		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in_5,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data_5);
	--------------------------------------------------------------------------------------
	SRAM_BANK_111DT96		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in_6,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data_6);
	--------------------------------------------------------------------------------------
	SRAM_BANK_127DT112		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in_7,
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data_7);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	PROCESS (	read_data_0,
				read_data_1,
				read_data_2,
				read_data_3,
				read_data_4,
				read_data_5,
				read_data_6,
				read_data_7,
				read_add)
	BEGIN
		CASE	read_add(2 DOWNTO 0)	IS
			WHEN	"000"	=>	data_out	<=	read_data_0;
			WHEN	"001"	=>	data_out	<=	read_data_1;
			WHEN	"010"	=>	data_out	<=	read_data_2;
			WHEN	"011"	=>	data_out	<=	read_data_3;
			WHEN	"100"	=>	data_out	<=	read_data_4;
			WHEN	"101"	=>	data_out	<=	read_data_5;
			WHEN	"110"	=>	data_out	<=	read_data_6;
			WHEN	"111"	=>	data_out	<=	read_data_7;
			WHEN	OTHERS	=>	data_out	<=	read_data_0;
		END CASE;
	END PROCESS;
	--------------------------------------------------------------------------------------
	FlipFlop_Gen			:	IF	NOT((P_IFM_Add_size = 8) AND (P_word_size = 16) AND (P_MEMH_word_size = 128)) GENERATE
		ASSERT	true		REPORT	"ERROR, Invalid Generic Parameter"	SEVERITY	FAILURE;
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
end Behavioral;



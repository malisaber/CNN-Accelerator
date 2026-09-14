library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE work.my_pack_v2.ALL;

entity CH_buffer is
	PORT(
		clk					:	IN	std_logic;
		clk_w				:	IN	std_logic;
		rst					:	IN	std_logic;
		wen					:	IN	std_logic;
		read_add			:	IN	std_logic_vector(P_IFM_Add_size-1	DOWNTO 0);
		write_add			:	IN	std_logic_vector(P_IFM_Add_size-1	DOWNTO 0);
		data_in				:	IN	std_logic_vector(P_MEMH_word_size-1	DOWNTO 0);
		data_out			:	OUT	std_logic_vector(P_word_size-1		DOWNTO 0));
end CH_buffer;

architecture Behavioral of CH_buffer is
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
	SIGNAL	read_data		:	std_logic_vector(P_MEMH_word_size-1	DOWNTO	0);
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
		din0				=>	data_in		(15					DOWNTO	0),
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data	(15					DOWNTO	0));
	--------------------------------------------------------------------------------------
	SRAM_BANK_31DT16		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in		(31					DOWNTO	16),
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data	(31					DOWNTO	16));
	--------------------------------------------------------------------------------------
	SRAM_BANK_47DT32		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in		(47					DOWNTO	32),
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data	(47					DOWNTO	32));
	--------------------------------------------------------------------------------------
	SRAM_BANK_63DT48		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in		(63					DOWNTO	48),
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data	(63					DOWNTO	48));
	--------------------------------------------------------------------------------------
	SRAM_BANK_79DT64		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in		(79					DOWNTO	64),
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data	(79					DOWNTO	64));
	--------------------------------------------------------------------------------------
	SRAM_BANK_95DT80		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in		(95					DOWNTO	80),
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data	(95					DOWNTO	80));
	--------------------------------------------------------------------------------------
	SRAM_BANK_111DT96		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in		(111				DOWNTO	96),
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data	(111				DOWNTO	96));
	--------------------------------------------------------------------------------------
	SRAM_BANK_127DT112		:	sram_32X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: W
		clk0				=>	clk_w,
		csb0				=>	'0',
		web0				=>	wen_n,
		addr0				=>	write_add	(P_IFM_Add_size-1	DOWNTO	3),
		din0				=>	data_in		(127				DOWNTO	112),
		dout0				=>	OPEN,
		-- Port 1: R	
		clk1				=>	clk,
		csb1				=>	'0',
		web1				=>	'1',
		addr1				=>	read_add	(P_IFM_Add_size-1	DOWNTO	3),
		din1				=>	X"0000",
		dout1				=>	read_data	(127				DOWNTO	112));
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	PROCESS (read_data, read_add)
	BEGIN
		CASE	read_add(2 DOWNTO 0)	IS
			WHEN	"000"	=>	data_out	<=	read_data(15	DOWNTO	0	);
			WHEN	"001"	=>	data_out	<=	read_data(31	DOWNTO	16	);
			WHEN	"010"	=>	data_out	<=	read_data(47	DOWNTO	32	);
			WHEN	"011"	=>	data_out	<=	read_data(63	DOWNTO	48	);
			WHEN	"100"	=>	data_out	<=	read_data(79	DOWNTO	64	);
			WHEN	"101"	=>	data_out	<=	read_data(95	DOWNTO	80	);
			WHEN	"110"	=>	data_out	<=	read_data(111	DOWNTO	96	);
			WHEN	"111"	=>	data_out	<=	read_data(127	DOWNTO	112	);
			WHEN	OTHERS	=>	data_out	<=	read_data(15	DOWNTO	0	);
		END CASE;
	END PROCESS;
	--------------------------------------------------------------------------------------
	FlipFlop_Gen			:	IF	NOT((P_IFM_Add_size = 8) AND (P_word_size = 16) AND (P_MEMH_word_size = 128)) GENERATE
		ASSERT	true		REPORT	"ERROR, Invalid Generic Parameter"	SEVERITY	FAILURE;
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
end Behavioral;



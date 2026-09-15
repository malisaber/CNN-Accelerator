library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.my_pack_v2.ALL;

entity LMN_memory_2_P is
	GENERIC(
		width				:	INTEGER	:=	10;
		size				:	INTEGER	:=	16);
	PORT(	
		clk					:	IN	std_logic;
			
		MEM_1_Add			:	IN	std_logic_vector(width-1	DOWNTO 0);
		MEM_1_wen			:	IN	std_logic;
		MEM_1_Dout			:	OUT	std_logic_vector(size-1		DOWNTO 0);
		MEM_1_Din			:	IN	std_logic_vector(size-1		DOWNTO 0);
			
		MEM_2_Add			:	IN	std_logic_vector(width-1	DOWNTO 0);
		MEM_2_wen			:	IN	std_logic;
		MEM_2_Dout			:	OUT	std_logic_vector(size-1		DOWNTO 0);
		MEM_2_Din			:	IN	std_logic_vector(size-1		DOWNTO 0));
end LMN_memory_2_P;

architecture Behavioral of LMN_memory_2_P is
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	TYPE	Mvc_type		IS ARRAY(7				DOWNTO 0) 	OF std_logic_vector(size-1 DOWNTO 0);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	COMPONENT	sram_16X16_freepdk45_2rw
	PORT(
		-- Port 0: RW
		clk0				:	IN	std_logic;		
		csb0				:	IN	std_logic;		
		web0				:	IN	std_logic;		
		addr0				:	IN	std_logic_vector(3	DOWNTO 0);
		din0				:	IN	std_logic_vector(15	DOWNTO 0);
		dout0				:	OUT	std_logic_vector(15	DOWNTO 0);
		-- Port 1: RW	
		clk1				:	IN	std_logic;		
		csb1				:	IN	std_logic;		
		web1				:	IN	std_logic;		
		addr1				:	IN	std_logic_vector(3	DOWNTO 0);
		din1				:	IN	std_logic_vector(15	DOWNTO 0);
		dout1				:	OUT	std_logic_vector(15	DOWNTO 0));
	END COMPONENT;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	COMPONENT	sram_16X8_freepdk45_2rw
	PORT(
		-- Port 0: RW
		clk0				:	IN	std_logic;		
		csb0				:	IN	std_logic;		
		web0				:	IN	std_logic;		
		addr0				:	IN	std_logic_vector(3	DOWNTO 0);
		din0				:	IN	std_logic_vector(7	DOWNTO 0);
		dout0				:	OUT	std_logic_vector(7	DOWNTO 0);
		-- Port 1: RW	
		clk1				:	IN	std_logic;		
		csb1				:	IN	std_logic;		
		web1				:	IN	std_logic;		
		addr1				:	IN	std_logic_vector(3	DOWNTO 0);
		din1				:	IN	std_logic_vector(7	DOWNTO 0);
		dout1				:	OUT	std_logic_vector(7	DOWNTO 0));
	END COMPONENT;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	COMPONENT	sram_256X16_freepdk45_2rw
	PORT(
		-- Port 0: RW
		clk0				:	IN	std_logic;		
		csb0				:	IN	std_logic;		
		web0				:	IN	std_logic;		
		addr0				:	IN	std_logic_vector(7	DOWNTO 0);
		din0				:	IN	std_logic_vector(15	DOWNTO 0);
		dout0				:	OUT	std_logic_vector(15	DOWNTO 0);
		-- Port 1: RW	
		clk1				:	IN	std_logic;		
		csb1				:	IN	std_logic;		
		web1				:	IN	std_logic;		
		addr1				:	IN	std_logic_vector(7	DOWNTO 0);
		din1				:	IN	std_logic_vector(15	DOWNTO 0);
		dout1				:	OUT	std_logic_vector(15	DOWNTO 0));
	END COMPONENT;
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
	COMPONENT	sram_16X12_freepdk45_2rw
	PORT(
		-- Port 0: RW
		clk0				:	IN	std_logic;		
		csb0				:	IN	std_logic;		
		web0				:	IN	std_logic;		
		addr0				:	IN	std_logic_vector(3	DOWNTO 0);
		din0				:	IN	std_logic_vector(11	DOWNTO 0);
		dout0				:	OUT	std_logic_vector(11	DOWNTO 0);
		-- Port 1: RW	
		clk1				:	IN	std_logic;		
		csb1				:	IN	std_logic;		
		web1				:	IN	std_logic;		
		addr1				:	IN	std_logic_vector(3	DOWNTO 0);
		din1				:	IN	std_logic_vector(11	DOWNTO 0);
		dout1				:	OUT	std_logic_vector(11	DOWNTO 0));
	END COMPONENT;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	COMPONENT	sram_1024X16_freepdk45_2rw
	PORT(
		-- Port 0: RW
		clk0				:	IN	std_logic;		
		csb0				:	IN	std_logic;		
		web0				:	IN	std_logic;		
		addr0				:	IN	std_logic_vector(9	DOWNTO 0);
		din0				:	IN	std_logic_vector(15	DOWNTO 0);
		dout0				:	OUT	std_logic_vector(15	DOWNTO 0);
		-- Port 1: RW	
		clk1				:	IN	std_logic;		
		csb1				:	IN	std_logic;		
		web1				:	IN	std_logic;		
		addr1				:	IN	std_logic_vector(9	DOWNTO 0);
		din1				:	IN	std_logic_vector(15	DOWNTO 0);
		dout1				:	OUT	std_logic_vector(15	DOWNTO 0));
	END COMPONENT;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	COMPONENT	sram_512X16_freepdk45_2rw
	PORT(
		-- Port 0: RW
		clk0				:	IN	std_logic;		
		csb0				:	IN	std_logic;		
		web0				:	IN	std_logic;		
		addr0				:	IN	std_logic_vector(8	DOWNTO 0);
		din0				:	IN	std_logic_vector(15	DOWNTO 0);
		dout0				:	OUT	std_logic_vector(15	DOWNTO 0);
		-- Port 1: RW	
		clk1				:	IN	std_logic;		
		csb1				:	IN	std_logic;		
		web1				:	IN	std_logic;		
		addr1				:	IN	std_logic_vector(8	DOWNTO 0);
		din1				:	IN	std_logic_vector(15	DOWNTO 0);
		dout1				:	OUT	std_logic_vector(15	DOWNTO 0));
	END COMPONENT;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	COMPONENT	sram_4096X16_freepdk45_2rw
	PORT(
		-- Port 0: RW
		clk0				:	IN	std_logic;		
		csb0				:	IN	std_logic;		
		web0				:	IN	std_logic;		
		addr0				:	IN	std_logic_vector(11	DOWNTO 0);
		din0				:	IN	std_logic_vector(15	DOWNTO 0);
		dout0				:	OUT	std_logic_vector(15	DOWNTO 0);
		-- Port 1: RW	
		clk1				:	IN	std_logic;		
		csb1				:	IN	std_logic;		
		web1				:	IN	std_logic;		
		addr1				:	IN	std_logic_vector(11	DOWNTO 0);
		din1				:	IN	std_logic_vector(15	DOWNTO 0);
		dout1				:	OUT	std_logic_vector(15	DOWNTO 0));
	END COMPONENT;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	SIGNAL	wen1_b			:	std_logic;
	SIGNAL	wen2_b			:	std_logic;
	--------------------------------------------------------------------------------------
	SIGNAL	add1			:	integer;
	SIGNAL	Vwen1_b			:	std_logic_vector(7 DOWNTO 0);
	SIGNAL	Vdout1			:	Mvc_type;
	SIGNAL	add2			:	integer;
	SIGNAL	Vwen2_b			:	std_logic_vector(7 DOWNTO 0);
	SIGNAL	Vdout2			:	Mvc_type;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
begin
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	wen1_b					<=	NOT	MEM_1_wen;
	wen2_b					<=	NOT	MEM_2_wen;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	bank_gen_16X8			:	IF	((width = 4)		AND	(size = 8))	GENERATE
		sram_16X8			:	sram_16X8_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add,
			din0			=>	MEM_1_Din,
			dout0			=>	MEM_1_Dout,
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add,
			din1			=>	MEM_2_Din,
			dout1			=>	MEM_2_Dout);
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	bank_gen_16X16			:	IF	((width = 4)		AND	(size = 16))	GENERATE
		sram_16X16			:	sram_16X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add,
			din0			=>	MEM_1_Din,
			dout0			=>	MEM_1_Dout,
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add,
			din1			=>	MEM_2_Din,
			dout1			=>	MEM_2_Dout);
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	bank_gen_16X32			:	IF	((width = 4)		AND	(size = 32))	GENERATE
		sram_16X16_HIGH		:	sram_16X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add,
			din0			=>	MEM_1_Din(31	DOWNTO	16),
			dout0			=>	MEM_1_Dout(31	DOWNTO	16),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add,
			din1			=>	MEM_2_Din(31	DOWNTO	16),
			dout1			=>	MEM_2_Dout(31	DOWNTO	16));
		--------------------------------------------------------------------------------------
		sram_16X16_LOW		:	sram_16X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add,
			din0			=>	MEM_1_Din(15	DOWNTO	0),
			dout0			=>	MEM_1_Dout(15	DOWNTO	0),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add,
			din1			=>	MEM_2_Din(15	DOWNTO	0),
			dout1			=>	MEM_2_Dout(15	DOWNTO	0));
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	bank_gen_256X16			:	IF	((width = 8)		AND	(size = 16))	GENERATE
		sram_256X16			:	sram_256X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add,
			din0			=>	MEM_1_Din,
			dout0			=>	MEM_1_Dout,
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add,
			din1			=>	MEM_2_Din,
			dout1			=>	MEM_2_Dout);
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	bank_gen_32X128			:	IF	((width = 8)		AND	(size = 128))	GENERATE
		----------------------------------------------------------------------------------
		sram_32X128_0		:	sram_32X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(15			DOWNTO	0	),
			dout0			=>	MEM_1_Dout	(15			DOWNTO	0	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(15			DOWNTO	0	),
			dout1			=>	MEM_2_Dout	(15			DOWNTO	0	));
		----------------------------------------------------------------------------------
		sram_32X128_1		:	sram_32X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(31			DOWNTO	16	),
			dout0			=>	MEM_1_Dout	(31			DOWNTO	16	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(31			DOWNTO	16	),
			dout1			=>	MEM_2_Dout	(31			DOWNTO	16	));
		----------------------------------------------------------------------------------
		sram_32X128_2		:	sram_32X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(47			DOWNTO	32	),
			dout0			=>	MEM_1_Dout	(47			DOWNTO	32	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(47			DOWNTO	32	),
			dout1			=>	MEM_2_Dout	(47			DOWNTO	32	));
		----------------------------------------------------------------------------------
		sram_32X128_3		:	sram_32X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(63			DOWNTO	48	),
			dout0			=>	MEM_1_Dout	(63			DOWNTO	48	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(63			DOWNTO	48	),
			dout1			=>	MEM_2_Dout	(63			DOWNTO	48	));
		----------------------------------------------------------------------------------
		sram_32X128_4		:	sram_32X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(79			DOWNTO	64	),
			dout0			=>	MEM_1_Dout	(79			DOWNTO	64	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(79			DOWNTO	64	),
			dout1			=>	MEM_2_Dout	(79			DOWNTO	64	));
		----------------------------------------------------------------------------------
		sram_32X128_5		:	sram_32X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(95			DOWNTO	80	),
			dout0			=>	MEM_1_Dout	(95			DOWNTO	80	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(95			DOWNTO	80	),
			dout1			=>	MEM_2_Dout	(95			DOWNTO	80	));
		----------------------------------------------------------------------------------
		sram_32X128_6		:	sram_32X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(111		DOWNTO	96	),
			dout0			=>	MEM_1_Dout	(111		DOWNTO	96	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(111		DOWNTO	96	),
			dout1			=>	MEM_2_Dout	(111		DOWNTO	96	));
		----------------------------------------------------------------------------------
		sram_32X128_7		:	sram_32X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(127		DOWNTO	112	),
			dout0			=>	MEM_1_Dout	(127		DOWNTO	112	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(127		DOWNTO	112	),
			dout1			=>	MEM_2_Dout	(127		DOWNTO	112	));
		----------------------------------------------------------------------------------
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	bank_gen_1024X16		:	IF	((width = 10)		AND	(size = 16))	GENERATE
		sram_1024X16		:	sram_1024X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add,
			din0			=>	MEM_1_Din,
			dout0			=>	MEM_1_Dout,
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add,
			din1			=>	MEM_2_Din,
			dout1			=>	MEM_2_Dout);
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	bank_gen_4096X16		:	IF	((width = 12)		AND	(size = 16))	GENERATE
		sram_4096X16		:	sram_4096X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add,
			din0			=>	MEM_1_Din,
			dout0			=>	MEM_1_Dout,
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add,
			din1			=>	MEM_2_Din,
			dout1			=>	MEM_2_Dout);
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	bank_gen_512X128		:	IF	((width = 12)		AND	(size = 128))	GENERATE
		----------------------------------------------------------------------------------
		sram_512X128_0		:	sram_512X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(15			DOWNTO	0	),
			dout0			=>	MEM_1_Dout	(15			DOWNTO	0	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(15			DOWNTO	0	),
			dout1			=>	MEM_2_Dout	(15			DOWNTO	0	));
		----------------------------------------------------------------------------------
		sram_512X128_1		:	sram_512X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(31			DOWNTO	16	),
			dout0			=>	MEM_1_Dout	(31			DOWNTO	16	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(31			DOWNTO	16	),
			dout1			=>	MEM_2_Dout	(31			DOWNTO	16	));
		----------------------------------------------------------------------------------
		sram_512X128_2		:	sram_512X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(47			DOWNTO	32	),
			dout0			=>	MEM_1_Dout	(47			DOWNTO	32	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(47			DOWNTO	32	),
			dout1			=>	MEM_2_Dout	(47			DOWNTO	32	));
		----------------------------------------------------------------------------------
		sram_512X128_3		:	sram_512X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(63			DOWNTO	48	),
			dout0			=>	MEM_1_Dout	(63			DOWNTO	48	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(63			DOWNTO	48	),
			dout1			=>	MEM_2_Dout	(63			DOWNTO	48	));
		----------------------------------------------------------------------------------
		sram_512X128_4		:	sram_512X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(79			DOWNTO	64	),
			dout0			=>	MEM_1_Dout	(79			DOWNTO	64	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(79			DOWNTO	64	),
			dout1			=>	MEM_2_Dout	(79			DOWNTO	64	));
		----------------------------------------------------------------------------------
		sram_512X128_5		:	sram_512X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(95			DOWNTO	80	),
			dout0			=>	MEM_1_Dout	(95			DOWNTO	80	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(95			DOWNTO	80	),
			dout1			=>	MEM_2_Dout	(95			DOWNTO	80	));
		----------------------------------------------------------------------------------
		sram_512X128_6		:	sram_512X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(111		DOWNTO	96	),
			dout0			=>	MEM_1_Dout	(111		DOWNTO	96	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(111		DOWNTO	96	),
			dout1			=>	MEM_2_Dout	(111		DOWNTO	96	));
		----------------------------------------------------------------------------------
		sram_512X128_7		:	sram_512X16_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add	(width-1	DOWNTO	3	),
			din0			=>	MEM_1_Din	(127		DOWNTO	112	),
			dout0			=>	MEM_1_Dout	(127		DOWNTO	112	),
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add	(width-1	DOWNTO	3	),
			din1			=>	MEM_2_Din	(127		DOWNTO	112	),
			dout1			=>	MEM_2_Dout	(127		DOWNTO	112	));
		----------------------------------------------------------------------------------
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	bank_gen_16X12			:	IF	((width = 4)		AND	(size = 12))	GENERATE
		sram_16X12			:	sram_16X12_freepdk45_2rw
		PORT	MAP(
			-- Port 0: RW
			clk0			=>	clk,
			csb0			=>	'0',
			web0			=>	wen1_b,
			addr0			=>	MEM_1_Add,
			din0			=>	MEM_1_Din,
			dout0			=>	MEM_1_Dout,
			-- Port 1: RW
			clk1			=>	clk,
			csb1			=>	'0',
			web1			=>	wen2_b,
			addr1			=>	MEM_2_Add,
			din1			=>	MEM_2_Din,
			dout1			=>	MEM_2_Dout);
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	bank_gen_32768X16		:	IF	((width = 15)	AND	(size = 16))	GENERATE
		add1				<=	my_to_uint(MEM_1_Add(14 DOWNTO 12));
		add2				<=	my_to_uint(MEM_2_Add(14 DOWNTO 12));
		PROCESS					(MEM_1_wen,	add1)
		BEGIN
			CASE	add1	IS
				WHEN	0		=>	Vwen1_b	<=	NOT	("00000001"	AND	(7 DOWNTO 0 => MEM_1_wen));
				WHEN	1		=>	Vwen1_b	<=	NOT	("00000010"	AND	(7 DOWNTO 0 => MEM_1_wen));
				WHEN	2		=>	Vwen1_b	<=	NOT	("00000100"	AND	(7 DOWNTO 0 => MEM_1_wen));
				WHEN	3		=>	Vwen1_b	<=	NOT	("00001000"	AND	(7 DOWNTO 0 => MEM_1_wen));
				WHEN	4		=>	Vwen1_b	<=	NOT	("00010000"	AND	(7 DOWNTO 0 => MEM_1_wen));
				WHEN	5		=>	Vwen1_b	<=	NOT	("00100000"	AND	(7 DOWNTO 0 => MEM_1_wen));
				WHEN	6		=>	Vwen1_b	<=	NOT	("01000000"	AND	(7 DOWNTO 0 => MEM_1_wen));
				WHEN	7		=>	Vwen1_b	<=	NOT	("10000000"	AND	(7 DOWNTO 0 => MEM_1_wen));
				WHEN	OTHERS	=>	Vwen1_b	<=	NOT	("00000000"	AND	(7 DOWNTO 0 => MEM_1_wen));
			END CASE;
		END PROCESS;
		PROCESS					(MEM_2_wen,	add2)
		BEGIN
			CASE	add2	IS
				WHEN	0		=>	Vwen2_b	<=	NOT	("00000001"	AND	(7 DOWNTO 0 => MEM_2_wen));
				WHEN	1		=>	Vwen2_b	<=	NOT	("00000010"	AND	(7 DOWNTO 0 => MEM_2_wen));
				WHEN	2		=>	Vwen2_b	<=	NOT	("00000100"	AND	(7 DOWNTO 0 => MEM_2_wen));
				WHEN	3		=>	Vwen2_b	<=	NOT	("00001000"	AND	(7 DOWNTO 0 => MEM_2_wen));
				WHEN	4		=>	Vwen2_b	<=	NOT	("00010000"	AND	(7 DOWNTO 0 => MEM_2_wen));
				WHEN	5		=>	Vwen2_b	<=	NOT	("00100000"	AND	(7 DOWNTO 0 => MEM_2_wen));
				WHEN	6		=>	Vwen2_b	<=	NOT	("01000000"	AND	(7 DOWNTO 0 => MEM_2_wen));
				WHEN	7		=>	Vwen2_b	<=	NOT	("10000000"	AND	(7 DOWNTO 0 => MEM_2_wen));
				WHEN	OTHERS	=>	Vwen2_b	<=	NOT	("00000000"	AND	(7 DOWNTO 0 => MEM_2_wen));
			END CASE;
		END PROCESS;
		Bank_Gen			:	FOR	i	IN	0	TO	7	GENERATE
			sram_32768X16	:	sram_4096X16_freepdk45_2rw
			PORT	MAP(
				-- Port 0: RW
				clk0		=>	clk,
				csb0		=>	'0',
				web0		=>	Vwen1_b(i),
				addr0		=>	MEM_1_Add(11	DOWNTO 0),
				din0		=>	MEM_1_Din,
				dout0		=>	Vdout1(i),
				-- Port 1: RW
				clk1		=>	clk,
				csb1		=>	'0',
				web1		=>	Vwen2_b(i),
				addr1		=>	MEM_2_Add(11	DOWNTO 0),
				din1		=>	MEM_2_Din,
				dout1		=>	Vdout2(i));
		END GENERATE;
		MEM_1_Dout			<=	Vdout1(add1);
		MEM_2_Dout			<=	Vdout2(add2);
	END GENERATE;
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
end Behavioral;


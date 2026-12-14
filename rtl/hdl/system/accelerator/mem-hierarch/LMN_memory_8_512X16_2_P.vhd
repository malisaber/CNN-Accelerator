library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.my_pack_v2.ALL;

entity LMN_memory_8_512X16_2_P is
	PORT(	
		clk					:	IN	std_logic;
			
		MEM_1_Add			:	IN	std_logic_vector(11		DOWNTO 0);
		MEM_1_wen			:	IN	std_logic;
		MEM_1_Dout_0		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_1		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_2		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_3		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_4		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_5		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_6		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Dout_7		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_0			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_1			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_2			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_3			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_4			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_5			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_6			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_1_Din_7			:	IN	std_logic_vector(15		DOWNTO 0);
			
		MEM_2_Add			:	IN	std_logic_vector(11		DOWNTO 0);
		MEM_2_wen			:	IN	std_logic;
		MEM_2_Dout_0		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_1		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_2		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_3		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_4		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_5		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_6		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Dout_7		:	OUT	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_0			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_1			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_2			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_3			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_4			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_5			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_6			:	IN	std_logic_vector(15		DOWNTO 0);
		MEM_2_Din_7			:	IN	std_logic_vector(15		DOWNTO 0));
end LMN_memory_8_512X16_2_P;

architecture Behavioral of LMN_memory_8_512X16_2_P is
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	--	COMPONENT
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
	SIGNAL	wen1_b			:	std_logic;
	SIGNAL	wen2_b			:	std_logic;
	--------------------------------------------------------------------------------------
	SIGNAL	add1			:	std_logic_vector(8	DOWNTO	0);
	SIGNAL	add2			:	std_logic_vector(8	DOWNTO	0);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
begin
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	wen1_b					<=	NOT	MEM_1_wen;
	wen2_b					<=	NOT	MEM_2_wen;
	--------------------------------------------------------------------------------------
	add1					<=	MEM_1_Add	(11	DOWNTO	3	);
	add2					<=	MEM_2_Add	(11	DOWNTO	3	);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
	sram_512X16_0		:	sram_512X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: RW
		clk0			=>	clk,
		csb0			=>	'0',
		web0			=>	wen1_b,
		addr0			=>	add1,
		din0			=>	MEM_1_Din_0,
		dout0			=>	MEM_1_Dout_0,
		-- Port 1: RW
		clk1			=>	clk,
		csb1			=>	'0',
		web1			=>	wen2_b,
		addr1			=>	add2,
		din1			=>	MEM_2_Din_0,
		dout1			=>	MEM_2_Dout_0);
	----------------------------------------------------------------------------------
	sram_512X16_1		:	sram_512X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: RW
		clk0			=>	clk,
		csb0			=>	'0',
		web0			=>	wen1_b,
		addr0			=>	add1,
		din0			=>	MEM_1_Din_1,
		dout0			=>	MEM_1_Dout_1,
		-- Port 1: RW
		clk1			=>	clk,
		csb1			=>	'0',
		web1			=>	wen2_b,
		addr1			=>	add2,
		din1			=>	MEM_2_Din_1,
		dout1			=>	MEM_2_Dout_1);
	----------------------------------------------------------------------------------
	sram_512X16_2		:	sram_512X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: RW
		clk0			=>	clk,
		csb0			=>	'0',
		web0			=>	wen1_b,
		addr0			=>	add1,
		din0			=>	MEM_1_Din_2,
		dout0			=>	MEM_1_Dout_2,
		-- Port 1: RW
		clk1			=>	clk,
		csb1			=>	'0',
		web1			=>	wen2_b,
		addr1			=>	add2,
		din1			=>	MEM_2_Din_2,
		dout1			=>	MEM_2_Dout_2);
	----------------------------------------------------------------------------------
	sram_512X16_3		:	sram_512X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: RW
		clk0			=>	clk,
		csb0			=>	'0',
		web0			=>	wen1_b,
		addr0			=>	add1,
		din0			=>	MEM_1_Din_3,
		dout0			=>	MEM_1_Dout_3,
		-- Port 1: RW
		clk1			=>	clk,
		csb1			=>	'0',
		web1			=>	wen2_b,
		addr1			=>	add2,
		din1			=>	MEM_2_Din_3,
		dout1			=>	MEM_2_Dout_3);
	----------------------------------------------------------------------------------
	sram_512X16_4		:	sram_512X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: RW
		clk0			=>	clk,
		csb0			=>	'0',
		web0			=>	wen1_b,
		addr0			=>	add1,
		din0			=>	MEM_1_Din_4,
		dout0			=>	MEM_1_Dout_4,
		-- Port 1: RW
		clk1			=>	clk,
		csb1			=>	'0',
		web1			=>	wen2_b,
		addr1			=>	add2,
		din1			=>	MEM_2_Din_4,
		dout1			=>	MEM_2_Dout_4);
	----------------------------------------------------------------------------------
	sram_512X16_5		:	sram_512X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: RW
		clk0			=>	clk,
		csb0			=>	'0',
		web0			=>	wen1_b,
		addr0			=>	add1,
		din0			=>	MEM_1_Din_5,
		dout0			=>	MEM_1_Dout_5,
		-- Port 1: RW
		clk1			=>	clk,
		csb1			=>	'0',
		web1			=>	wen2_b,
		addr1			=>	add2,
		din1			=>	MEM_2_Din_5,
		dout1			=>	MEM_2_Dout_5);
	----------------------------------------------------------------------------------
	sram_512X16_6		:	sram_512X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: RW
		clk0			=>	clk,
		csb0			=>	'0',
		web0			=>	wen1_b,
		addr0			=>	add1,
		din0			=>	MEM_1_Din_6,
		dout0			=>	MEM_1_Dout_6,
		-- Port 1: RW
		clk1			=>	clk,
		csb1			=>	'0',
		web1			=>	wen2_b,
		addr1			=>	add2,
		din1			=>	MEM_2_Din_6,
		dout1			=>	MEM_2_Dout_6);
	----------------------------------------------------------------------------------
	sram_512X16_7		:	sram_512X16_freepdk45_2rw
	PORT	MAP(
		-- Port 0: RW
		clk0			=>	clk,
		csb0			=>	'0',
		web0			=>	wen1_b,
		addr0			=>	add1,
		din0			=>	MEM_1_Din_7,
		dout0			=>	MEM_1_Dout_7,
		-- Port 1: RW
		clk1			=>	clk,
		csb1			=>	'0',
		web1			=>	wen2_b,
		addr1			=>	add2,
		din1			=>	MEM_2_Din_7,
		dout1			=>	MEM_2_Dout_7);
	--------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------
end Behavioral;


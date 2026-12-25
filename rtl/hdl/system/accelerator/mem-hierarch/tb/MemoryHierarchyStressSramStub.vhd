LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY sram_512X16_freepdk45_2rw IS
	PORT (
		clk0, csb0, web0 : IN std_logic;
		addr0 : IN std_logic_vector(8 DOWNTO 0);
		din0 : IN std_logic_vector(15 DOWNTO 0);
		dout0 : OUT std_logic_vector(15 DOWNTO 0);
		clk1, csb1, web1 : IN std_logic;
		addr1 : IN std_logic_vector(8 DOWNTO 0);
		din1 : IN std_logic_vector(15 DOWNTO 0);
		dout1 : OUT std_logic_vector(15 DOWNTO 0));
END ENTITY;

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
ARCHITECTURE Simulation OF sram_512X16_freepdk45_2rw IS
	TYPE t_memory IS ARRAY (0 TO 511) OF std_logic_vector(15 DOWNTO 0);
	SIGNAL memory : t_memory := (OTHERS => (OTHERS => '0'));
	SIGNAL dout0_reg, dout1_reg : std_logic_vector(15 DOWNTO 0) := (OTHERS => '0');
BEGIN
	dout0 <= dout0_reg;
	dout1 <= dout1_reg;

	PROCESS (clk0, clk1)
	BEGIN
		IF rising_edge(clk0) AND csb0 = '0' AND NOT is_x(addr0) THEN
			IF web0 = '0' THEN
				memory(to_integer(unsigned(addr0))) <= din0;
			ELSIF web0 = '1' THEN
				dout0_reg <= memory(to_integer(unsigned(addr0)));
			END IF;
		END IF;
		IF rising_edge(clk1) AND csb1 = '0' AND NOT is_x(addr1) THEN
			IF web1 = '0' THEN
				memory(to_integer(unsigned(addr1))) <= din1;
			ELSIF web1 = '1' THEN
				dout1_reg <= memory(to_integer(unsigned(addr1)));
			END IF;
		END IF;
	END PROCESS;
END ARCHITECTURE;

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
ENTITY sram_4096X16_freepdk45_2rw IS
	PORT (
		clk0, csb0, web0 : IN std_logic;
		addr0 : IN std_logic_vector(11 DOWNTO 0);
		din0 : IN std_logic_vector(15 DOWNTO 0);
		dout0 : OUT std_logic_vector(15 DOWNTO 0);
		clk1, csb1, web1 : IN std_logic;
		addr1 : IN std_logic_vector(11 DOWNTO 0);
		din1 : IN std_logic_vector(15 DOWNTO 0);
		dout1 : OUT std_logic_vector(15 DOWNTO 0));
END ENTITY;

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
ARCHITECTURE Simulation OF sram_4096X16_freepdk45_2rw IS
	TYPE t_memory IS ARRAY (0 TO 4095) OF std_logic_vector(15 DOWNTO 0);
	SIGNAL memory : t_memory := (OTHERS => (OTHERS => '0'));
	SIGNAL dout0_reg, dout1_reg : std_logic_vector(15 DOWNTO 0) := (OTHERS => '0');
BEGIN
	dout0 <= dout0_reg;
	dout1 <= dout1_reg;

	PROCESS (clk0, clk1)
	BEGIN
		IF rising_edge(clk0) AND csb0 = '0' AND NOT is_x(addr0) THEN
			IF web0 = '0' THEN
				memory(to_integer(unsigned(addr0))) <= din0;
			ELSIF web0 = '1' THEN
				dout0_reg <= memory(to_integer(unsigned(addr0)));
			END IF;
		END IF;
		IF rising_edge(clk1) AND csb1 = '0' AND NOT is_x(addr1) THEN
			IF web1 = '0' THEN
				memory(to_integer(unsigned(addr1))) <= din1;
			ELSIF web1 = '1' THEN
				dout1_reg <= memory(to_integer(unsigned(addr1)));
			END IF;
		END IF;
	END PROCESS;
END ARCHITECTURE;

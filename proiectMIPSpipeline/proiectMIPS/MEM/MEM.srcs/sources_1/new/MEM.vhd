library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity MEM is
    port(
        MemWrite : in STD_LOGIC;
        ALUResIn : in STD_LOGIC_VECTOR(31 downto 0);
        RD2 : in STD_LOGIC_VECTOR(31 downto 0);
        clk : in STD_LOGIC;
        en : in STD_LOGIC;
        MemData : out STD_LOGIC_VECTOR(31 downto 0);
        ALUResOut : out STD_LOGIC_VECTOR(31 downto 0)
    );
end MEM;

architecture Behavioral of MEM is

    type mem_type is array(0 to 63) of STD_LOGIC_VECTOR(31 downto 0);

    signal RAM : mem_type := (
    0 => X"00000010", --MEM[0]  = A = 16
    1 => X"00000002", --MEM[4]  = N = 2
    2 => X"00000000", --MEM[8]  = destinatie element 1
    3 => X"00000000", --MEM[12] = destinatie element 2
    4 => X"0000000A", --MEM[16] = element 1 = 10
    5 => X"00000014", --MEM[20] = element 2 = 20
    6 => X"00000000", --MEM[24] = locatie de test pentru SW/LW
    others => X"00000000"
);

    signal addr : STD_LOGIC_VECTOR(5 downto 0);

begin

    --ALUResIn adreseaza pe octeti, memoria pe cuvinte de 32 biti
    addr <= ALUResIn(7 downto 2);

    --scriere sincrona, validata si de en
    process(clk)
    begin
        if rising_edge(clk) then
            if en = '1' and MemWrite = '1' then
                RAM(to_integer(unsigned(addr))) <= RD2;
            end if;
        end if;
    end process;

    --citire asincrona
    MemData <= RAM(to_integer(unsigned(addr)));

    --inaintarea rezultatului ALU
    ALUResOut <= ALUResIn;

end Behavioral;
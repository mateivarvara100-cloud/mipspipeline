library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ID is
    port(
        Instr : in STD_LOGIC_VECTOR(31 downto 0);
        WD : in STD_LOGIC_VECTOR(31 downto 0);
        WA : in STD_LOGIC_VECTOR(4 downto 0);
        RegWrite : in STD_LOGIC;
        ExtOp : in STD_LOGIC;
        en : in STD_LOGIC;
        clk : in STD_LOGIC;
        RD1 : out STD_LOGIC_VECTOR(31 downto 0);
        RD2 : out STD_LOGIC_VECTOR(31 downto 0);
        Ext_Imm : out STD_LOGIC_VECTOR(31 downto 0);
        func : out STD_LOGIC_VECTOR(5 downto 0);
        sa : out STD_LOGIC_VECTOR(4 downto 0);
        rt : out STD_LOGIC_VECTOR(4 downto 0);
        rd : out STD_LOGIC_VECTOR(4 downto 0)
    );
end ID;

architecture Behavioral of ID is

    type reg_file_type is array(0 to 31) of STD_LOGIC_VECTOR(31 downto 0);
    signal RF : reg_file_type := (others => X"00000000");

    signal read_addr1 : STD_LOGIC_VECTOR(4 downto 0);
    signal read_addr2 : STD_LOGIC_VECTOR(4 downto 0);

begin

    --campurile de adresa
    read_addr1 <= Instr(25 downto 21);  --rs
    read_addr2 <= Instr(20 downto 16);  --rt

    --iesiri suplimentare pentru pipeline
    rt <= Instr(20 downto 16);
    rd <= Instr(15 downto 11);

    --citire asincrona din RF
    RD1 <= RF(to_integer(unsigned(read_addr1)));
    RD2 <= RF(to_integer(unsigned(read_addr2)));

    --scriere sincrona in RF, validata si de en
    process(clk)
    begin
        if falling_edge(clk) then
            if en = '1' and RegWrite = '1' then
                RF(to_integer(unsigned(WA))) <= WD;
            end if;
        end if;
    end process;

    --extindere cu zero / cu semn
    process(Instr, ExtOp)
    begin
        if ExtOp = '1' then
            --extindere cu semn
            Ext_Imm <= Instr(15) & Instr(15) & Instr(15) & Instr(15) &
                       Instr(15) & Instr(15) & Instr(15) & Instr(15) &
                       Instr(15) & Instr(15) & Instr(15) & Instr(15) &
                       Instr(15) & Instr(15) & Instr(15) & Instr(15) &
                       Instr(15 downto 0);
        else
            --extindere cu zero
            Ext_Imm <= X"0000" & Instr(15 downto 0);
        end if;
    end process;

    --campuri utile pentru EX / ALU Control
    func <= Instr(5 downto 0);
    sa <= Instr(10 downto 6);

end Behavioral;
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity IFetch is
    Port(
        Jump : in STD_LOGIC;
        JumpAddress : in STD_LOGIC_VECTOR(31 downto 0);
        pcSrc : in STD_LOGIC;
        BranchAddress : in STD_LOGIC_VECTOR(31 downto 0);
        en : in STD_LOGIC;
        rst : in STD_LOGIC;
        clk : in STD_LOGIC;
        Instruction : out STD_LOGIC_VECTOR(31 downto 0);
        PCinc4 : out STD_LOGIC_VECTOR(31 downto 0)
    );
end IFetch;

architecture Behavioral of IFetch is

type ROM_type is array(0 to 63) of STD_LOGIC_VECTOR(31 downto 0);

signal ROM : ROM_type := (

    B"100011_00000_00001_0000000000000000",   -- X"8C010000", 00: LW   $1, 0($0)    ;citeste A din MEM[0]
    B"100011_00000_00010_0000000000000100",   -- X"8C020004", 01: LW   $2, 4($0)    ;citeste N din MEM[4]
    B"001000_00000_00101_0000000000000100",   -- X"20050004", 02: ADDI $5, $0, 4    ;incarca pasul de avans 4
    B"001000_00001_00011_1111111111111000",   -- X"2023FFF8", 03: ADDI $3, $1, -8   ;calculeaza destinatia A-8

    B"000000_00000_00010_00110_00000_101010", -- X"0002302A", 04: SLT  $6, $0, $2   ;$6=1 daca N>0, altfel 0
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 05: NOOP              ;NoOp pentru hazardul de date SLT -> BNE
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 06: NOOP              ;NoOp pentru hazardul de date SLT -> BNE
    B"000101_00110_00000_0000000000000101",   -- X"14C00005", 07: BNE  $6, $0, 5    ;daca N>0 sari la instructiunea 13
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 08: NOOP              ;NoOp pentru hazardul de control al lui BNE
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 09: NOOP              ;NoOp pentru hazardul de control al lui BNE
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 10: NOOP              ;NoOp pentru hazardul de control al lui BNE
    B"000010_00000000000000000000010011",     -- X"08000013", 11: J    19           ;daca N<=0 mergi la initializarea buclei 2
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 12: NOOP              ;delay slot dupa J

    B"100011_00001_00100_0000000000000000",   -- X"8C240000", 13: LW   $4, 0($1)    ;citeste elementul curent din sursa
    B"000000_00001_00101_00001_00000_100000", -- X"00250820", 14: ADD  $1, $1, $5   ;avanseaza sursa cu 4
    B"001000_00010_00010_1111111111111111",   -- X"2042FFFF", 15: ADDI $2, $2, -1   ;decrementeaza N
    B"101011_00011_00100_0000000000000000",   -- X"AC640000", 16: SW   $4, 0($3)    ;scrie elementul curent la adresa A-8
    B"000010_00000000000000000000000100",     -- X"08000004", 17: J    4            ;revine la testul de bucla 1
    B"000000_00011_00101_00011_00000_100000", -- X"00651820", 18: ADD  $3, $3, $5   ;delay slot util: avanseaza destinatia cu 4

    B"100011_00000_00001_0000000000000000",   -- X"8C010000", 19: LW   $1, 0($0)    ;reciteste A din MEM[0]
    B"100011_00000_00010_0000000000000100",   -- X"8C020004", 20: LW   $2, 4($0)    ;reciteste N din MEM[4]
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 21: NOOP              ;NoOp pentru hazardul de date LW -> ADDI
    B"001000_00001_00001_1111111111111000",   -- X"2021FFF8", 22: ADDI $1, $1, -8   ;pozitioneaza sursa pe inceputul sirului mutat, adica A-8

    B"000000_00000_00010_00110_00000_101010", -- X"0002302A", 23: SLT  $6, $0, $2   ;verifica din nou daca N>0
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 24: NOOP              ;NoOp pentru hazardul de date SLT -> BNE
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 25: NOOP              ;NoOp pentru hazardul de date SLT -> BNE
    B"000101_00110_00000_0000000000000101",   -- X"14C00005", 26: BNE  $6, $0, 5    ;daca N>0 sari la instructiunea 32
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 27: NOOP              ;NoOp pentru hazardul de control al lui BNE
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 28: NOOP              ;NoOp pentru hazardul de control al lui BNE
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 29: NOOP              ;NoOp pentru hazardul de control al lui BNE
    B"000010_00000000000000000000101101",     -- X"0800002D", 30: J    45           ;daca N<=0 intra in stop final
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 31: NOOP              ;delay slot dupa J

    B"100011_00001_00100_0000000000000000",   -- X"8C240000", 32: LW   $4, 0($1)    ;citeste elementul curent din sirul mutat
    B"001000_00010_00010_1111111111111111",   -- X"2042FFFF", 33: ADDI $2, $2, -1   ;decrementeaza N pentru bucla de test
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 34: NOOP              ;NoOp pentru hazardul de date LW -> SRA
    B"000000_00000_00100_01000_00001_000011", -- X"00044043", 35: SRA  $8, $4, 1    ;face shift aritmetic la dreapta cu 1 pe elementul curent
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 36: NOOP              ;NoOp pentru hazardul de date SRA -> SW
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 37: NOOP              ;NoOp pentru hazardul de date SRA -> SW
    B"101011_00000_01000_0000000000011000",   -- X"AC080018", 38: SW   $8, 24($0)   ;scrie rezultatul lui SRA la adresa de test 24
    B"100011_00000_01001_0000000000011000",   -- X"8C090018", 39: LW   $9, 24($0)   ;citeste inapoi exact de la aceeasi adresa pentru testul memoriei
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 40: NOOP              ;NoOp pentru hazardul de date LW -> ANDI
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 41: NOOP              ;NoOp pentru hazardul de date LW -> ANDI
    B"001100_01001_00111_0000000000000001",   -- X"31270001", 42: ANDI $7, $9, 1    ;extrage bitul 0 din valoarea citita inapoi
    B"000010_00000000000000000000010111",     -- X"08000017", 43: J    23           ;revine la testul de bucla 2
    B"000000_00001_00101_00001_00000_100000", -- X"00250820", 44: ADD  $1, $1, $5   ;delay slot util: avanseaza la urmatorul element din sirul mutat

    B"000010_00000000000000000000101101",     -- X"0800002D", 45: J    45           ;bucla infinita de stop
    B"000000_00000_00000_00000_00000_000000", -- X"00000000", 46: NOOP              ;delay slot dupa J

    others => X"00000000"
);
    
    signal PC : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal PC_next : STD_LOGIC_VECTOR(31 downto 0);
    signal PC_plus_4 : STD_LOGIC_VECTOR(31 downto 0);
    signal mux_branch : STD_LOGIC_VECTOR(31 downto 0);

begin

    --registrul PC cu reset asincron si enable
    process(clk, rst)
    begin
        if rst = '1' then
            PC <= (others => '0');
        elsif rising_edge(clk) then
            if en = '1' then
                PC <= PC_next;
            end if;
        end if;
    end process;

    --sumatorul pentru PC+4
    PC_plus_4 <= STD_LOGIC_VECTOR(unsigned(PC) + 4);

    --primul MUX selecteaza intre PC+4 si BranchAddress
    mux_branch <= BranchAddress when pcSrc = '1' else PC_plus_4;

    --al doilea MUX selecteaza intre iesirea precedenta si JumpAddress
    PC_next <= JumpAddress when Jump = '1' else mux_branch;

    PCinc4 <= PC_plus_4;

    Instruction <= ROM(to_integer(unsigned(PC(7 downto 2))));

end Behavioral;
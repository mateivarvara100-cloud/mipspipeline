library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity test_env is
    port(
        clk : in STD_LOGIC;
        btn : in STD_LOGIC_VECTOR(4 downto 0);
        sw  : in STD_LOGIC_VECTOR(15 downto 0);
        led : out STD_LOGIC_VECTOR(15 downto 0);
        an  : out STD_LOGIC_VECTOR(7 downto 0);
        cat : out STD_LOGIC_VECTOR(6 downto 0)
    );
end test_env;

architecture Behavioral of test_env is

    component IFetch is
        Port(
            Jump          : in  STD_LOGIC;
            JumpAddress    : in  STD_LOGIC_VECTOR(31 downto 0);
            pcSrc         : in  STD_LOGIC;
            BranchAddress : in  STD_LOGIC_VECTOR(31 downto 0);
            en            : in  STD_LOGIC;
            rst           : in  STD_LOGIC;
            clk           : in  STD_LOGIC;
            Instruction   : out STD_LOGIC_VECTOR(31 downto 0);
            PCinc4        : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component MPG is
      Port ( enable : out STD_LOGIC;
               btn : in STD_LOGIC;
               clk : in STD_LOGIC);
    end component;

    component SSD is
          Port ( clk : in STD_LOGIC;
               digits : in STD_LOGIC_VECTOR(31 downto 0);
               an : out STD_LOGIC_VECTOR(7 downto 0);
               cat : out STD_LOGIC_VECTOR(6 downto 0)
           );
    end component;

    signal en_sig         : STD_LOGIC;
    signal instr_sig      : STD_LOGIC_VECTOR(31 downto 0);
    signal pc4_sig        : STD_LOGIC_VECTOR(31 downto 0);
    signal ssd_digits     : STD_LOGIC_VECTOR(31 downto 0);

    signal jump_addr_sig   : STD_LOGIC_VECTOR(31 downto 0) := X"00000000";
    signal branch_addr_sig : STD_LOGIC_VECTOR(31 downto 0) := X"00000010";

begin

    monopulse: MPG
        port map(
            enable => en_sig,
            btn    => btn(0),
            clk    => clk
        );

    fetch_unit: IFetch
        port map(
            Jump          => sw(0),
            JumpAddress    => jump_addr_sig,
            pcSrc         => sw(1),
            BranchAddress => branch_addr_sig,
            en            => en_sig,
            rst           => btn(1),
            clk           => clk,
            Instruction   => instr_sig,
            PCinc4        => pc4_sig
        );

    -- SW7 selecteaza ce se afiseaza pe SSD:
    -- 0 -> Instruction
    -- 1 -> PC+4
    ssd_digits <= instr_sig when sw(7) = '0' else pc4_sig;

    display_unit: SSD
        port map(
            clk    => clk,
            digits => ssd_digits,
            an     => an,
            cat    => cat
        );

    -- led-uri pentru debug
    led(0) <= sw(0);      -- Jump
    led(1) <= sw(1);      -- pcSrc
    led(2) <= en_sig;     -- enable de la MPG
    led(15 downto 3) <= (others => '0');

end Behavioral;
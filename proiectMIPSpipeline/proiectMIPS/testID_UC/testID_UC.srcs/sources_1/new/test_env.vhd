library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity test_env is
    port(
        clk : in STD_LOGIC;
        btn : in STD_LOGIC_VECTOR(4 downto 0);
        sw : in STD_LOGIC_VECTOR(15 downto 0);
        led : out STD_LOGIC_VECTOR(15 downto 0);
        an : out STD_LOGIC_VECTOR(7 downto 0);
        cat : out STD_LOGIC_VECTOR(6 downto 0)
    );
end test_env;

architecture Behavioral of test_env is

    component MPG is
        Port (
            enable : out STD_LOGIC;
            btn    : in  STD_LOGIC;
            clk    : in  STD_LOGIC
        );
    end component;

    component SSD is
        Port (
            clk    : in  STD_LOGIC;
            digits : in  STD_LOGIC_VECTOR(31 downto 0);
            an     : out STD_LOGIC_VECTOR(7 downto 0);
            cat    : out STD_LOGIC_VECTOR(6 downto 0)
        );
    end component;

    component IFetch is
        port(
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
    end component;

    component ID is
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
    end component;

    component UC is
        port(
            Instr : in STD_LOGIC_VECTOR(5 downto 0);
            RegDst : out STD_LOGIC;
            ExtOp : out STD_LOGIC;
            ALUSrc : out STD_LOGIC;
            Branch : out STD_LOGIC;
            Br_ne : out STD_LOGIC;
            Jump : out STD_LOGIC;
            MemWrite : out STD_LOGIC;
            MemtoReg : out STD_LOGIC;
            RegWrite : out STD_LOGIC;
            ALUOp : out STD_LOGIC_VECTOR(1 downto 0)
        );
    end component;

    component EX is
        port(
            RD1 : in STD_LOGIC_VECTOR(31 downto 0);
            RD2 : in STD_LOGIC_VECTOR(31 downto 0);
            Ext_Imm : in STD_LOGIC_VECTOR(31 downto 0);
            sa : in STD_LOGIC_VECTOR(4 downto 0);
            func : in STD_LOGIC_VECTOR(5 downto 0);
            rt : in STD_LOGIC_VECTOR(4 downto 0);
            rd : in STD_LOGIC_VECTOR(4 downto 0);
            RegDst : in STD_LOGIC;
            ALUOp : in STD_LOGIC_VECTOR(1 downto 0);
            ALUSrc : in STD_LOGIC;
            PC4 : in STD_LOGIC_VECTOR(31 downto 0);
            Zero : out STD_LOGIC;
            ALURes : out STD_LOGIC_VECTOR(31 downto 0);
            BranchAddress : out STD_LOGIC_VECTOR(31 downto 0);
            rWA : out STD_LOGIC_VECTOR(4 downto 0)
        );
    end component;

    component MEM is
        port(
            MemWrite : in STD_LOGIC;
            ALUResIn : in STD_LOGIC_VECTOR(31 downto 0);
            RD2 : in STD_LOGIC_VECTOR(31 downto 0);
            clk : in STD_LOGIC;
            en : in STD_LOGIC;
            MemData : out STD_LOGIC_VECTOR(31 downto 0);
            ALUResOut : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    signal en_sig : STD_LOGIC;

    --iesiri IFetch
    signal instr_sig : STD_LOGIC_VECTOR(31 downto 0);
    signal pc4_sig : STD_LOGIC_VECTOR(31 downto 0);

    --IF/ID
    signal instr_if_id : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal pc4_if_id : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');

    --iesiri ID
    signal rd1_sig : STD_LOGIC_VECTOR(31 downto 0);
    signal rd2_sig : STD_LOGIC_VECTOR(31 downto 0);
    signal ext_imm_sig : STD_LOGIC_VECTOR(31 downto 0);
    signal func_sig : STD_LOGIC_VECTOR(5 downto 0);
    signal sa_sig : STD_LOGIC_VECTOR(4 downto 0);
    signal rt_sig : STD_LOGIC_VECTOR(4 downto 0);
    signal rd_sig : STD_LOGIC_VECTOR(4 downto 0);
    signal wd_sig : STD_LOGIC_VECTOR(31 downto 0);

    --iesiri UC
    signal regdst_sig : STD_LOGIC;
    signal extop_sig : STD_LOGIC;
    signal alusrc_sig : STD_LOGIC;
    signal branch_sig : STD_LOGIC;
    signal br_ne_sig : STD_LOGIC;
    signal jump_sig : STD_LOGIC;
    signal memwrite_sig : STD_LOGIC;
    signal memtoreg_sig : STD_LOGIC;
    signal regwrite_sig : STD_LOGIC;
    signal aluop_sig : STD_LOGIC_VECTOR(1 downto 0);

    --ID/EX
    signal rd1_id_ex : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal rd2_id_ex : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal ext_imm_id_ex : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal func_id_ex : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
    signal sa_id_ex : STD_LOGIC_VECTOR(4 downto 0) := (others => '0');
    signal rt_id_ex : STD_LOGIC_VECTOR(4 downto 0) := (others => '0');
    signal rd_id_ex : STD_LOGIC_VECTOR(4 downto 0) := (others => '0');
    signal pc4_id_ex : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal instr_id_ex : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');

    signal regdst_id_ex : STD_LOGIC := '0';
    signal alusrc_id_ex : STD_LOGIC := '0';
    signal branch_id_ex : STD_LOGIC := '0';
    signal br_ne_id_ex : STD_LOGIC := '0';
    signal memwrite_id_ex : STD_LOGIC := '0';
    signal memtoreg_id_ex : STD_LOGIC := '0';
    signal regwrite_id_ex : STD_LOGIC := '0';
    signal aluop_id_ex : STD_LOGIC_VECTOR(1 downto 0) := (others => '0');

    --iesiri EX
    signal zero_sig : STD_LOGIC;
    signal alu_res_sig : STD_LOGIC_VECTOR(31 downto 0);
    signal branch_addr_sig : STD_LOGIC_VECTOR(31 downto 0);
    signal rwa_sig : STD_LOGIC_VECTOR(4 downto 0);

    --EX/MEM
    signal zero_ex_mem : STD_LOGIC := '0';
    signal alu_res_ex_mem : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal branch_addr_ex_mem : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal rd2_ex_mem : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal rwa_ex_mem : STD_LOGIC_VECTOR(4 downto 0) := (others => '0');

    signal branch_ex_mem : STD_LOGIC := '0';
    signal br_ne_ex_mem : STD_LOGIC := '0';
    signal memwrite_ex_mem : STD_LOGIC := '0';
    signal memtoreg_ex_mem : STD_LOGIC := '0';
    signal regwrite_ex_mem : STD_LOGIC := '0';

    --iesiri MEM
    signal alu_res_out_sig : STD_LOGIC_VECTOR(31 downto 0);
    signal mem_data_sig : STD_LOGIC_VECTOR(31 downto 0);

    --MEM/WB
    signal alu_res_mem_wb : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal mem_data_mem_wb : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal rwa_mem_wb : STD_LOGIC_VECTOR(4 downto 0) := (others => '0');

    signal memtoreg_mem_wb : STD_LOGIC := '0';
    signal regwrite_mem_wb : STD_LOGIC := '0';

    signal pcsrc_sig : STD_LOGIC;
    signal jump_addr_sig : STD_LOGIC_VECTOR(31 downto 0);

    signal ssd_digits : STD_LOGIC_VECTOR(31 downto 0);

begin

    --BTN0 -> MPG -> EN: IFetch, ID, MEM, IF/ID, ID/EX, EX/MEM, MEM/WB
    mpg1: MPG
        port map(en_sig, btn(0), clk);

    --IFetch
    if1: IFetch
        port map(
            Jump => jump_sig,
            JumpAddress => jump_addr_sig,
            pcSrc => pcsrc_sig,
            BranchAddress => branch_addr_ex_mem,
            en => en_sig,
            rst => btn(1),
            clk => clk,
            Instruction => instr_sig,
            PCinc4 => pc4_sig
        );

    --ID
    id1: ID
        port map(
            Instr => instr_if_id,
            WD => wd_sig,
            WA => rwa_mem_wb,
            RegWrite => regwrite_mem_wb,
            ExtOp => extop_sig,
            en => en_sig,
            clk => clk,
            RD1 => rd1_sig,
            RD2 => rd2_sig,
            Ext_Imm => ext_imm_sig,
            func => func_sig,
            sa => sa_sig,
            rt => rt_sig,
            rd => rd_sig
        );

    --UC
    uc1: UC
        port map(
            Instr => instr_if_id(31 downto 26),
            RegDst => regdst_sig,
            ExtOp => extop_sig,
            ALUSrc => alusrc_sig,
            Branch => branch_sig,
            Br_ne => br_ne_sig,
            Jump => jump_sig,
            MemWrite => memwrite_sig,
            MemtoReg => memtoreg_sig,
            RegWrite => regwrite_sig,
            ALUOp => aluop_sig
        );

    --EX
    ex1: EX
        port map(
            RD1 => rd1_id_ex,
            RD2 => rd2_id_ex,
            Ext_Imm => ext_imm_id_ex,
            sa => sa_id_ex,
            func => func_id_ex,
            rt => rt_id_ex,
            rd => rd_id_ex,
            RegDst => regdst_id_ex,
            ALUOp => aluop_id_ex,
            ALUSrc => alusrc_id_ex,
            PC4 => pc4_id_ex,
            Zero => zero_sig,
            ALURes => alu_res_sig,
            BranchAddress => branch_addr_sig,
            rWA => rwa_sig
        );

    --MEM
    mem1: MEM
        port map(
            MemWrite => memwrite_ex_mem,
            ALUResIn => alu_res_ex_mem,
            RD2 => rd2_ex_mem,
            clk => clk,
            en => en_sig,
            MemData => mem_data_sig,
            ALUResOut => alu_res_out_sig
        );

    --calcul JumpAddress
    jump_addr_sig <= pc4_if_id(31 downto 28) & instr_if_id(25 downto 0) & "00";

    --control branch
    pcsrc_sig <= (branch_ex_mem and zero_ex_mem) or (br_ne_ex_mem and (not zero_ex_mem));

    -- WB
    wd_sig <= mem_data_mem_wb when memtoreg_mem_wb = '1' else alu_res_mem_wb;

    --registru IF/ID
    process(clk, btn(1))
    begin
        if btn(1) = '1' then
            instr_if_id <= (others => '0');
            pc4_if_id <= (others => '0');
        elsif rising_edge(clk) then
            if en_sig = '1' then
                instr_if_id <= instr_sig;
                pc4_if_id <= pc4_sig;
            end if;
        end if;
    end process;

   --registru ID/EX
    process(clk, btn(1))
    begin
        if btn(1) = '1' then
            rd1_id_ex <= (others => '0');
            rd2_id_ex <= (others => '0');
            ext_imm_id_ex <= (others => '0');
            func_id_ex <= (others => '0');
            sa_id_ex <= (others => '0');
            rt_id_ex <= (others => '0');
            rd_id_ex <= (others => '0');
            pc4_id_ex <= (others => '0');
    
            instr_id_ex <= (others => '0');
    
            regdst_id_ex <= '0';
            alusrc_id_ex <= '0';
            branch_id_ex <= '0';
            br_ne_id_ex <= '0';
            memwrite_id_ex <= '0';
            memtoreg_id_ex <= '0';
            regwrite_id_ex <= '0';
            aluop_id_ex <= (others => '0');
        elsif rising_edge(clk) then
            if en_sig = '1' then
                rd1_id_ex <= rd1_sig;
                rd2_id_ex <= rd2_sig;
                ext_imm_id_ex <= ext_imm_sig;
                func_id_ex <= func_sig;
                sa_id_ex <= sa_sig;
                rt_id_ex <= rt_sig;
                rd_id_ex <= rd_sig;
                pc4_id_ex <= pc4_if_id;
    
                instr_id_ex <= instr_if_id;
    
                regdst_id_ex <= regdst_sig;
                alusrc_id_ex <= alusrc_sig;
                branch_id_ex <= branch_sig;
                br_ne_id_ex <= br_ne_sig;
                memwrite_id_ex <= memwrite_sig;
                memtoreg_id_ex <= memtoreg_sig;
                regwrite_id_ex <= regwrite_sig;
                aluop_id_ex <= aluop_sig;
            end if;
        end if;
    end process;

    --registru EX/MEM
    process(clk, btn(1))
    begin
        if btn(1) = '1' then
            zero_ex_mem <= '0';
            alu_res_ex_mem <= (others => '0');
            branch_addr_ex_mem <= (others => '0');
            rd2_ex_mem <= (others => '0');
            rwa_ex_mem <= (others => '0');

            branch_ex_mem <= '0';
            br_ne_ex_mem <= '0';
            memwrite_ex_mem <= '0';
            memtoreg_ex_mem <= '0';
            regwrite_ex_mem <= '0';
        elsif rising_edge(clk) then
            if en_sig = '1' then
                zero_ex_mem <= zero_sig;
                alu_res_ex_mem <= alu_res_sig;
                branch_addr_ex_mem <= branch_addr_sig;
                rd2_ex_mem <= rd2_id_ex;
                rwa_ex_mem <= rwa_sig;

                branch_ex_mem <= branch_id_ex;
                br_ne_ex_mem <= br_ne_id_ex;
                memwrite_ex_mem <= memwrite_id_ex;
                memtoreg_ex_mem <= memtoreg_id_ex;
                regwrite_ex_mem <= regwrite_id_ex;
            end if;
        end if;
    end process;

    --registru MEM/WB
    process(clk, btn(1))
    begin
        if btn(1) = '1' then
            mem_data_mem_wb <= (others => '0');
            alu_res_mem_wb <= (others => '0');
            rwa_mem_wb <= (others => '0');

            memtoreg_mem_wb <= '0';
            regwrite_mem_wb <= '0';
        elsif rising_edge(clk) then
            if en_sig = '1' then
                mem_data_mem_wb <= mem_data_sig;
                alu_res_mem_wb <= alu_res_out_sig;
                rwa_mem_wb <= rwa_ex_mem;

                memtoreg_mem_wb <= memtoreg_ex_mem;
                regwrite_mem_wb <= regwrite_ex_mem;
            end if;
        end if;
    end process;

    --MUX 8:1 pentru SSD, dupa SW7:5
    process(sw, instr_sig, pc4_sig, rd1_id_ex, rd2_id_ex, ext_imm_id_ex, alu_res_sig, mem_data_sig, wd_sig)
    begin
        case sw(7 downto 5) is
            when "000" => ssd_digits <= instr_sig;        --Instruction (IFetch)
            when "001" => ssd_digits <= pc4_sig;          --PC+4 (IFetch)
            --daca vrem sa vedem pe fiecare ciclu de ceas in parte
            --when "000" => ssd_digits <= instr_id_ex;      --Instruction (EX)
            --when "001" => ssd_digits <= pc4_id_ex;        --PC+4 (EX)
            when "010" => ssd_digits <= rd1_id_ex;        --RD1 (EX)
            when "011" => ssd_digits <= rd2_id_ex;        --RD2 (EX)
            when "100" => ssd_digits <= ext_imm_id_ex;    --Ext_Imm (EX)
            when "101" => ssd_digits <= alu_res_sig;      --ALURes
            when "110" => ssd_digits <= mem_data_sig;     --MemData
            when others => ssd_digits <= wd_sig;          --WD
        end case;
    end process;

    ssd1: SSD port map(clk, ssd_digits, an, cat);

    led(10 downto 0) <= aluop_sig & regdst_sig & extop_sig & alusrc_sig &
                        branch_sig & br_ne_sig & jump_sig &
                        memwrite_sig & memtoreg_sig & regwrite_sig;

    led(15 downto 11) <= (others => '0');

end Behavioral;
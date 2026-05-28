library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity EX is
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
end EX;

architecture Behavioral of EX is

    signal A : STD_LOGIC_VECTOR(31 downto 0);
    signal B : STD_LOGIC_VECTOR(31 downto 0);
    signal ALUCtrl : STD_LOGIC_VECTOR(2 downto 0);
    signal C : STD_LOGIC_VECTOR(31 downto 0);

begin

    A <= RD1;

    --MUX 
    B <= RD2 when ALUSrc = '0' else Ext_Imm;

    --MUX pentru registrul destinatie: RegDst = 0 -> rt, RegDst = 1 -> rd
    rWA <= rt when RegDst = '0' else rd;

    --ALU Control:
    --ALUOp = 10 -> instructiuni de tip R
    --ALUOp = 00 -> ADDI, LW, SW
    --ALUOp = 01 -> BEQ, BNE
    --ALUOp = 11 -> ANDI
    
    --ALUCtrl:
    --000 = ADD
    --100 = SUB
    --001 = AND
    --010 = OR
    --011 = SLL
    --101 = SRL
    --110 = SRA
    --111 = SLT
    ALUControl: process(ALUOp, func)
    begin
        case ALUOp is
            when "10" =>
                case func is
                    when "100000" => ALUCtrl <= "000"; --ADD
                    when "100010" => ALUCtrl <= "100"; --SUB
                    when "000000" => ALUCtrl <= "011"; --SLL
                    when "000010" => ALUCtrl <= "101"; --SRL
                    when "100100" => ALUCtrl <= "001"; --AND
                    when "100101" => ALUCtrl <= "010"; --OR
                    when "000011" => ALUCtrl <= "110"; --SRA
                    when "101010" => ALUCtrl <= "111"; --SLT
                    when others   => ALUCtrl <= "000";
                end case;

            when "00" =>
                ALUCtrl <= "000"; --ADDI, LW, SW

            when "01" =>
                ALUCtrl <= "100"; --BEQ, BNE

            when "11" =>
                ALUCtrl <= "001"; --ANDI

            when others =>
                ALUCtrl <= "000";
        end case;
    end process;

    --ALU
    ALU_process: process(A, B, ALUCtrl, sa)
    begin
        case ALUCtrl is
            when "000" =>
                C <= A + B; --ADD

            when "100" =>
                C <= A - B; --SUB

            when "001" =>
                C <= A and B; --AND

            when "010" =>
                C <= A or B; --OR

            when "011" =>
                C <= to_stdlogicvector(to_bitvector(B) sll conv_integer(sa)); --SLL

            when "101" =>
                C <= to_stdlogicvector(to_bitvector(B) srl conv_integer(sa)); --SRL

            when "110" =>
                C <= to_stdlogicvector(to_bitvector(B) sra conv_integer(sa)); --SRA

            when "111" =>
                if signed(A) < signed(B) then
                    C <= X"00000001"; --SLT
                else
                    C <= X"00000000";
                end if;

            when others =>
                C <= (others => '0');
                
        end case;
        
    end process;

    --rezultatul ALU
    ALURes <= C;

    --detector de zero
    Zero <= '1' when C = X"00000000" else '0';

    --BranchAddress = PC4 + (Ext_Imm << 2);
    BranchAddress <= PC4 + (Ext_Imm(29 downto 0) & "00");

end Behavioral;
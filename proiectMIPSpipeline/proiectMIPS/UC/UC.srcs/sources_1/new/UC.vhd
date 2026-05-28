library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity UC is
    port(
        Instr : in  STD_LOGIC_VECTOR(5 downto 0);  --opcode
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
end UC;

architecture Behavioral of UC is
begin

    process(Instr)
    begin
        --valori implicite
        RegDst <= '0';
        ExtOp <= '0';
        ALUSrc <= '0';
        Branch <= '0';
        Br_ne <= '0';
        Jump <= '0';
        MemWrite <= '0';
        MemtoReg <= '0';
        RegWrite <= '0';
        ALUOp <= "00";

        case Instr is
            --ADD, SUB, SLL, SRL, AND, OR, SRA, SLT
            when "000000" =>
                RegDst <= '1';
                RegWrite <= '1';
                ALUOp <= "10";

            --ADDI
            when "001000" =>
                ExtOp <= '1';
                ALUSrc <= '1';
                RegWrite <= '1';
                ALUOp <= "00";

            --LW
            when "100011" =>
                ExtOp <= '1';
                ALUSrc <= '1';
                MemtoReg <= '1';
                RegWrite <= '1';
                ALUOp <= "00";

            --SW
            when "101011" =>
                ExtOp <= '1';
                ALUSrc <= '1';
                MemWrite <= '1';
                ALUOp <= "00";

            --BEQ
            when "000100" =>
                ExtOp <= '1';
                Branch <= '1';
                ALUOp <= "01";

            --BNE
            when "000101" =>
                ExtOp <= '1';
                Br_ne <= '1';
                ALUOp <= "01";

            --ANDI
            when "001100" =>
                ExtOp <= '0';  --extindere cu zero
                ALUSrc <= '1';
                RegWrite <= '1';
                ALUOp <= "11";

            --J
            when "000010" =>
                Jump <= '1';

            when others =>
                null;

        end case;
    end process;

end Behavioral;
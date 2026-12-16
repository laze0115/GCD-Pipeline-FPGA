-- gcd_pipeline.vhd
-- Author: Lara Ezzeddine

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gcd_pipeline is
    port (
        clk          : in  std_logic;
        rst          : in  std_logic;
        pair_valid   : in  std_logic;
        pair_ready   : out std_logic;
        a_in         : in  std_logic_vector(5 downto 0);
        b_in         : in  std_logic_vector(5 downto 0);
        result_valid : out std_logic;
        result_out   : out std_logic_vector(5 downto 0)
    );
end entity;

architecture rtl of gcd_pipeline is

    type ex_state_t is (
        EX_IDLE,
        EX_CHECK,
        EX_SUB_A,
        EX_SUB_B,
        EX_WRITE
    );

    signal ex_state : ex_state_t := EX_IDLE;

    signal if_valid : std_logic := '0';

    signal if_a, if_b : unsigned(5 downto 0) :=
        (others => '0');

    signal ex_a, ex_b : unsigned(5 downto 0) :=
        (others => '0');

    signal ex_answer : unsigned(5 downto 0) :=
        (others => '0');

    signal wb_answer : unsigned(5 downto 0) :=
        (others => '0');

    signal wb_valid : std_logic := '0';

begin

    pair_ready   <= not if_valid;
    result_out   <= std_logic_vector(wb_answer);
    result_valid <= wb_valid;

    process(clk)
    begin
        if rising_edge(clk) then

            if rst = '1' then

                if_valid  <= '0';
                if_a      <= (others => '0');
                if_b      <= (others => '0');
                ex_a      <= (others => '0');
                ex_b      <= (others => '0');
                ex_answer <= (others => '0');

                ex_state  <= EX_IDLE;

                wb_answer <= (others => '0');
                wb_valid  <= '0';

            else

                wb_valid <= '0';

                -- STAGE 1: Instruction Fetch (IF)
                if pair_valid = '1' and if_valid = '0' then

                    if_a <= unsigned(a_in);
                    if_b <= unsigned(b_in);
                    if_valid <= '1';

                end if;

                -- STAGE 2: Execute (EX)
                case ex_state is

                    when EX_IDLE =>

                        if if_valid = '1' then
                            ex_a <= if_a;
                            ex_b <= if_b;
                            if_valid <= '0';
                            ex_state <= EX_CHECK;
                        end if;

                    when EX_CHECK =>

                        if ex_a = 0 then
                            ex_answer <= ex_b;
                            ex_state <= EX_WRITE;

                        elsif ex_b = 0 then
                            ex_answer <= ex_a;
                            ex_state <= EX_WRITE;

                        elsif ex_a = ex_b then
                            ex_answer <= ex_a;
                            ex_state <= EX_WRITE;

                        elsif ex_a > ex_b then
                            ex_state <= EX_SUB_A;

                        else
                            ex_state <= EX_SUB_B;
                        end if;

                    when EX_SUB_A =>

                        ex_a <= ex_a - ex_b;
                        ex_state <= EX_CHECK;

                    when EX_SUB_B =>

                        ex_b <= ex_b - ex_a;
                        ex_state <= EX_CHECK;

                    -- STAGE 3: Write Back (WB)
                    when EX_WRITE =>

                        wb_answer <= ex_answer;
                        wb_valid <= '1';
                        ex_state <= EX_IDLE;

                end case;

            end if;
        end if;
    end process;

end architecture;



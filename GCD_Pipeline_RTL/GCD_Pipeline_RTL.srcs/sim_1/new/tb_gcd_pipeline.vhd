-- tb_gcd_pipeline.vhd
-- Author: Lara Ezzeddine

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_gcd_top is
end entity;

architecture sim of tb_gcd_top is

    signal clk : std_logic := '0';

    signal btnC, btnR, btnD :
        std_logic := '0';

    signal sw :
        std_logic_vector(11 downto 0)
        := (others => '0');

    signal an  : std_logic_vector(7 downto 0);
    signal seg : std_logic_vector(6 downto 0);
    signal dp  : std_logic;
    signal led : std_logic_vector(15 downto 0);

begin

    -- 100 MHz clock
    clk <= not clk after 5 ns;

    uut : entity work.gcd_top
        generic map (
            DEBOUNCE_CYCLES => 2,
            SCAN_CYCLES => 4
        )
        port map (
            clk  => clk,
            btnC => btnC,
            btnR => btnR,
            btnD => btnD,
            sw   => sw,
            an   => an,
            seg  => seg,
            dp   => dp,
            led  => led
        );

    stimulus : process
    begin

        -- Reset the system
        btnD <= '1';
        wait for 60 ns;
        btnD <= '0';
        wait for 40 ns;

      -- TEST 1: GCD(63, 1) = 1 = 0x01
        sw <= std_logic_vector(to_unsigned(1, 6)) &
              std_logic_vector(to_unsigned(63, 6));

        wait for 40 ns;

        btnC <= '1';
        wait for 80 ns;
        btnC <= '0';
        wait for 80 ns;

        -- TEST 2: GCD(56,42) = 14 = 0x0E
        sw <= std_logic_vector(to_unsigned(42, 6)) &
              std_logic_vector(to_unsigned(56, 6));

        wait for 40 ns;

        btnC <= '1';
        wait for 80 ns;
        btnC <= '0';
        wait for 80 ns;

        -- TEST 3: GCD(63,27) = 9 = 0x09
        sw <= std_logic_vector(to_unsigned(27, 6)) &
              std_logic_vector(to_unsigned(63, 6));

        wait for 40 ns;

        btnC <= '1';
        wait for 80 ns;
        btnC <= '0';
        wait for 80 ns;

        -- Wait for all calculations
        wait for 2000 ns;

        assert led(15) = '1'
            report "Three results were not completed"
            severity error;

        assert unsigned(led(5 downto 0)) = 1
            report "First GCD should be 1"
            severity error;

        -- Display second result
        btnR <= '1';
        wait for 80 ns;
        btnR <= '0';
        wait for 80 ns;

        assert unsigned(led(5 downto 0)) = 14
            report "Second GCD should be 14"
            severity error;

        -- Display third result
        btnR <= '1';
        wait for 80 ns;
        btnR <= '0';
        wait for 80 ns;

        assert unsigned(led(5 downto 0)) = 9
            report "Third GCD should be 9"
            severity error;

        -- Wrap around to first result
        btnR <= '1';
        wait for 80 ns;
        btnR <= '0';
        wait for 80 ns;

        assert unsigned(led(5 downto 0)) = 1
            report "Display should return to first GCD"
            severity error;

        report "PASS: All three GCD values and manual result selection"
            severity note;

        wait;

    end process;

end architecture;

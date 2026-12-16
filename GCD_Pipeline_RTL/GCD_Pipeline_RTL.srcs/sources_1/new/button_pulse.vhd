-- button_pulse.vhd
-- Author: Lara Ezzeddine

library ieee;
use ieee.std_logic_1164.all;

entity button_pulse is
    generic (
        STABLE_CYCLES : positive := 1000000
    );

    port (
        clk        : in  std_logic;
        rst        : in  std_logic;
        button_in  : in  std_logic;
        pulse_out  : out std_logic
    );
end entity;

architecture rtl of button_pulse is

    signal meta_ff : std_logic := '0';
    signal sync_ff : std_logic := '0';
    signal stable  : std_logic := '0';

    signal count : natural range
        0 to STABLE_CYCLES - 1 := 0;

    signal pulse : std_logic := '0';

begin

    pulse_out <= pulse;

    process(clk)
    begin
        if rising_edge(clk) then

            if rst = '1' then
                meta_ff <= '0';
                sync_ff <= '0';
                stable  <= '0';
                count   <= 0;
                pulse   <= '0';

            else
                meta_ff <= button_in;
                sync_ff <= meta_ff;
                pulse   <= '0';

                if sync_ff = stable then
                    count <= 0;

                elsif count = STABLE_CYCLES - 1 then
                    stable <= sync_ff;
                    count <= 0;

                    if sync_ff = '1' then
                        pulse <= '1';
                    end if;

                else
                    count <= count + 1;
                end if;

            end if;
        end if;
    end process;
    
end architecture;

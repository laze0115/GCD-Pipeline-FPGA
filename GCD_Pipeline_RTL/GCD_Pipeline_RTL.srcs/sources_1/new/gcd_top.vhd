-- gcd_top.vhd
-- Author: Lara Ezzeddine

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gcd_top is
    generic (
        DEBOUNCE_CYCLES : positive := 1000000;
        SCAN_CYCLES     : positive := 50000
    );

    port (
        clk  : in  std_logic;
        btnC : in  std_logic;
        btnR : in  std_logic;
        btnD : in  std_logic;
        sw   : in  std_logic_vector(11 downto 0);
        an   : out std_logic_vector(7 downto 0);
        seg  : out std_logic_vector(6 downto 0);
        dp   : out std_logic;
        led  : out std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of gcd_top is

    type value_mem_t is array (0 to 2)
        of std_logic_vector(5 downto 0);

    signal a_mem, b_mem, answer_mem :
        value_mem_t := (others => (others => '0'));

    signal saved_count   : integer range 0 to 3 := 0;
    signal sent_count    : integer range 0 to 3 := 0;
    signal answer_count  : integer range 0 to 3 := 0;
    signal display_index : integer range 0 to 2 := 0;

    signal save_pulse, next_pulse : std_logic;
    signal pair_valid, pair_ready : std_logic;
    signal result_valid : std_logic;

    signal feed_a, feed_b, result_value :
        std_logic_vector(5 downto 0);

    signal display_value :
        std_logic_vector(5 downto 0);

    signal scan_count : natural range
        0 to SCAN_CYCLES - 1 := 0;

    signal scan_digit : std_logic := '0';

    signal selected_hex :
        std_logic_vector(3 downto 0);

begin

    -- Button to save input pairs
    u_save_button : entity work.button_pulse
        generic map (
            STABLE_CYCLES => DEBOUNCE_CYCLES
        )
        port map (
            clk       => clk,
            rst       => btnD,
            button_in => btnC,
            pulse_out => save_pulse
        );

    -- Button to select the next result
    u_next_button : entity work.button_pulse
        generic map (
            STABLE_CYCLES => DEBOUNCE_CYCLES
        )
        port map (
            clk       => clk,
            rst       => btnD,
            button_in => btnR,
            pulse_out => next_pulse
        );

    -- Send stored inputs to the GCD pipeline
    pair_valid <= '1'
        when sent_count < saved_count else '0';

    process(sent_count, a_mem, b_mem)
    begin
        if sent_count < 3 then
            feed_a <= a_mem(sent_count);
            feed_b <= b_mem(sent_count);
        else
            feed_a <= (others => '0');
            feed_b <= (others => '0');
        end if;
    end process;

    -- Main GCD pipeline
    u_gcd : entity work.gcd_pipeline
        port map (
            clk          => clk,
            rst          => btnD,
            pair_valid   => pair_valid,
            pair_ready   => pair_ready,
            a_in         => feed_a,
            b_in         => feed_b,
            result_valid => result_valid,
            result_out   => result_value
        );

    -- Store inputs and calculated results
    process(clk)
    begin
        if rising_edge(clk) then

            if btnD = '1' then

                saved_count <= 0;
                sent_count <= 0;
                answer_count <= 0;
                display_index <= 0;

                a_mem <= (others => (others => '0'));
                b_mem <= (others => (others => '0'));
                answer_mem <= (others => (others => '0'));

            else

                -- Store a pair when BTNC is pressed
                if save_pulse = '1'
                   and saved_count < 3 then

                    a_mem(saved_count) <= sw(5 downto 0);
                    b_mem(saved_count) <= sw(11 downto 6);

                    saved_count <= saved_count + 1;
                end if;

                -- Move to next input pair
                if pair_valid = '1'
                   and pair_ready = '1' then

                    sent_count <= sent_count + 1;
                end if;

                -- Store completed GCD result
                if result_valid = '1'
                   and answer_count < 3 then

                    answer_mem(answer_count) <= result_value;
                    answer_count <= answer_count + 1;
                end if;

                -- Cycle through results using BTNR
                if next_pulse = '1'
                   and answer_count > 0 then

                    if display_index >= answer_count - 1 then
                        display_index <= 0;
                    else
                        display_index <= display_index + 1;
                    end if;

                end if;

            end if;
        end if;
    end process;

    -- Select result for display
    display_value <= answer_mem(display_index)
        when answer_count > display_index
        else (others => '0');

    -- Seven-segment multiplexing counter
    process(clk)
    begin
        if rising_edge(clk) then

            if btnD = '1' then
                scan_count <= 0;
                scan_digit <= '0';

            elsif scan_count = SCAN_CYCLES - 1 then
                scan_count <= 0;
                scan_digit <= not scan_digit;

            else
                scan_count <= scan_count + 1;
            end if;

        end if;
    end process;

    -- Select two hexadecimal digits
    process(scan_digit, display_value)
    begin

        if scan_digit = '0' then
            an <= "11111110";
            selected_hex <= display_value(3 downto 0);

        else
            an <= "11111101";
            selected_hex <=
                "00" & display_value(5 downto 4);
        end if;

    end process;

    -- HEXADECIMAL SEVEN SEGMENT DECODER
    -- Integrated directly into the top module

    process(selected_hex)
    begin
        case selected_hex is
            when "0000" => seg <= "1000000"; -- 0
            when "0001" => seg <= "1111001"; -- 1
            when "0010" => seg <= "0100100"; -- 2
            when "0011" => seg <= "0110000"; -- 3
            when "0100" => seg <= "0011001"; -- 4
            when "0101" => seg <= "0010010"; -- 5
            when "0110" => seg <= "0000010"; -- 6
            when "0111" => seg <= "1111000"; -- 7
            when "1000" => seg <= "0000000"; -- 8
            when "1001" => seg <= "0010000"; -- 9
            when "1010" => seg <= "0001000"; -- A
            when "1011" => seg <= "0000011"; -- b
            when "1100" => seg <= "1000110"; -- C
            when "1101" => seg <= "0100001"; -- d
            when "1110" => seg <= "0000110"; -- E
            when others => seg <= "0001110"; -- F
        end case;
    end process;

    -- Disable decimal point
    dp <= '1';

    -- LED outputs for debugging
    process(display_value, saved_count,
            answer_count, display_index)

        variable tmp :
            std_logic_vector(15 downto 0);

    begin
        tmp := (others => '0');

        -- Current GCD result
        tmp(5 downto 0) := display_value;

        -- Number of stored input pairs
        tmp(7 downto 6) :=
            std_logic_vector(to_unsigned(saved_count, 2));

        -- Number of completed calculations
        tmp(9 downto 8) :=
            std_logic_vector(to_unsigned(answer_count, 2));

        -- Selected output number
        tmp(11 downto 10) :=
            std_logic_vector(to_unsigned(display_index, 2));

        -- All three inputs stored
        if saved_count = 3 then
            tmp(14) := '1';
        end if;

        -- All three calculations completed
        if answer_count = 3 then
            tmp(15) := '1';
        end if;

        led <= tmp;

    end process;

end architecture;



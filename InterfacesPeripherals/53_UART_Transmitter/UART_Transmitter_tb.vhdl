library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UART_Transmitter_tb is

end UART_Transmitter_tb;

architecture sim of UART_Transmitter_tb is

    -- Since Each Bit Takes 10 CLK Cycles To Transmit. Having 10 Bits In The Frame Makes A
    -- Total Time Of 1000 ns Between Consecutive Frames Plus An Extra Time For Ending. Knowing Fclk = 100 MHz = 10 ns Cycles.
    constant TIME_BETWEEN_FRAMES : time := 1300 ns;

    signal CLK_i : std_logic := '0';
    signal RST_i : std_logic;
    signal DATA_i : std_logic_vector(7 downto 0) := x"00";
    signal DATA_OK_i : std_logic := '0';
    signal TX_i : std_logic;
    signal BUSY_i : std_logic;

begin

    -- DUT: Device Under Test.
    DUT : entity work.UART_Transmitter
    
        generic map(
            CLK_FREQ                    => 100000000,                   -- CLK Frequency (100 MHz).
            BAUD_RATE                   => 9600)                        -- Baud Rate Value: 9600 bps = 0.104 ms.
    
        port map(
            CLK                         => CLK_i,
            RST                         => RST_i,
            DATA                        => DATA_i,
            DATA_OK                     => DATA_OK_i,
            TX                          => TX_i,
            BUSY                        => BUSY_i);
            
            
    CLK_i <= not CLK_i after 5 ns;
    
    main : process
    
        procedure send_data(data : std_logic_vector(7 downto 0)) is
        begin
            wait until falling_edge(CLK_i);
            DATA_i <= data;
            DATA_OK_i <= '1';
            wait until rising_edge(CLK_i);
            DATA_OK_i <= '0';
          
            -- Change Depending On The Time Taken To Send All Frame.
            wait for TIME_BETWEEN_FRAMES;
        end procedure;
        
    begin
        RST_i <= '1';
        wait for 100 ns;
        RST_i <= '0';
        
        send_data(x"1A");                               -- TX = 0 0101 1000 1.
        send_data(x"FF");                               -- TX = 0 1111 1111 1.
        send_data(x"2B");                               -- TX = 0 1101 0100 1.
        send_data(x"14");                               -- TX = 0 0010 1000 1.
        
        wait;                           -- Stop simulation.
    end process;

end sim;
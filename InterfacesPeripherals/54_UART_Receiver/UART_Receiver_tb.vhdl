library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UART_Receiver_tb is

end UART_Receiver_tb;

architecture sim of UART_Receiver_tb is

    constant BIT_TIME : time := 100 ns;                         -- For Simulation, Each Bit Stays 10 CLK Cycles On RX. Each Cylce Equals 10 ns --> 10 * 10 ns = 100 ns.

    signal CLK_i : std_logic := '0';
    signal RST_i : std_logic;
    signal RX_i : std_logic := '1';
    signal DATA_i : std_logic_vector(7 downto 0);
    signal DATA_OK_i : std_logic;
    signal BUSY_i : std_logic;
    
    signal bit_number : integer := 0;

begin

    -- DUT: Device Under Test.
    DUT : entity work.UART_Receiver
        
        generic map(
            BAUD_RATE                               => 9600,
            NUM_SAMPLES                             => 5)
        
        port map(
            CLK                                     => CLK_i,
            RST                                     => RST_i,
            RX                                      => RX_i,
            DATA                                    => DATA_i,
            DATA_OK                                 => DATA_OK_i,
            BUSY                                    => BUSY_i);


    CLK_i <= not CLK_i after 5 ns;
    
    main : process
    
        procedure send_data(data : std_logic_vector(7 downto 0)) is
            variable frame : std_logic_vector(9 downto 0);
        begin
            frame := '1' & data & '0';                                          -- Add Start And Stop Bit To Data --> 1 DATA 0.
            for i in frame'reverse_range loop
                RX_i <= frame(i);
                bit_number <= i + 1;
                wait for BIT_TIME;
            end loop;
            bit_number <= 0;
        end procedure;
        
    begin
        RST_i <= '1';
        wait for 15 ns;
        RST_i <= '0';
        

        
        send_data(x"A1");
        
        send_data(x"01");
        
        send_data(x"5B");
        
        wait;                               -- Stop simulation.
    end process;

end sim;
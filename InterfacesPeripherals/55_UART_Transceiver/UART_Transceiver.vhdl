library ieee;
use ieee.std_logic_1164.all;

entity UART_Transceiver is

    port (
        CLK                                     : in std_logic;
        RST                                     : in std_logic;
        
        -- Transmitter.
        TX_DATA                                 : in std_logic_vector(7 downto 0);                          -- Data To Transmit.
        TX_DATA_OK                              : in std_logic;
        TX                                      : out std_logic;                                            -- TX Port With Data Being Transmitted.
        TX_BUSY                                 : out std_logic;
        
        -- Receiver.
        RX                                      : in std_logic;                                             -- RX Port With Data Being Received.
        RX_DATA                                 : out std_logic_vector(7 downto 0);                         -- Complete Data Received.
        RX_DATA_OK                              : out std_logic;
        RX_BUSY                                 : out std_logic
    );


end UART_Transceiver;

architecture rtl of UART_Transceiver is

begin

    -- UART Transmitter.
    Transmitter : entity work.UART_Transmitter
        port map(
        
        );
        
        
    -- UART Receiver.
    Receiver : entity work.UART_Receiver
        port map(
        
        );

end rtl;
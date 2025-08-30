library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity uart is
  generic (
    g_CLKS_PER_BIT : integer := 869 -- Sesuaikan dengan: (Freq. Clock)/(Baud Rate)
  );
  port (
    i_Clk           : in  std_logic;
    i_Start_Button  : in  std_logic; -- Input tombol start (Active Low)
    i_RX_Serial     : in  std_logic;
    o_TX_Serial     : out std_logic;
    o_TX_Active     : out std_logic; -- Opsional: untuk melihat status transmisi
    o_TX_Done       : out std_logic  -- Opsional: untuk melihat status transmisi
  );
end uart;


architecture rtl of uart is

  -- Deklarasi Komponen UART_RX
  component UART_RX is
    generic (
      g_CLKS_PER_BIT : integer := 869
    );
    port (
      i_Clk       : in  std_logic;
      i_RX_Serial : in  std_logic;
      o_RX_DV     : out std_logic;
      o_RX_Byte   : out std_logic_vector(7 downto 0)
    );
  end component UART_RX;

  -- Deklarasi Komponen UART_TX
  component UART_TX is
    generic (
      g_CLKS_PER_BIT : integer := 869
    );
    port (
      i_Clk       : in  std_logic;
      i_TX_DV     : in  std_logic;
      i_TX_Byte   : in  std_logic_vector(7 downto 0);
      o_TX_Active : out std_logic;
      o_TX_Serial : out std_logic;
      o_TX_Done   : out std_logic
    );
  end component UART_TX;


  signal s_rx_dv   : std_logic;
  signal s_rx_byte : std_logic_vector(7 downto 0);
  signal s_tx_byte : std_logic_vector(7 downto 0);
  signal s_tx_active: std_logic; 

  
  signal r_stored_rx_byte : std_logic_vector(7 downto 0) := (others => '0');
  signal r_data_is_ready  : std_logic := '0'; 
  signal s_tx_dv_trigger  : std_logic := '0'; 

  signal r_start_q1       : std_logic;
  signal r_start_q2       : std_logic;
  signal s_start_pressed  : std_logic; 

begin

  U_RX : UART_RX
    generic map (
      g_CLKS_PER_BIT => g_CLKS_PER_BIT
    )
    port map (
      i_Clk       => i_Clk,
      i_RX_Serial => i_RX_Serial,
      o_RX_DV     => s_rx_dv,
      o_RX_Byte   => s_rx_byte
    );

  s_tx_byte <= r_stored_rx_byte(7 downto 0);

  
  p_CONTROL_LOGIC : process (i_Clk)
  begin
    if rising_edge(i_Clk) then
      r_start_q1 <= i_Start_Button;
      r_start_q2 <= r_start_q1;
      
      if r_start_q1 = '0' and r_start_q2 = '1' then
        s_start_pressed <= '1';
      else
        s_start_pressed <= '0';
      end if;

      s_tx_dv_trigger <= '0';

  
      if s_rx_dv = '1' then
        r_stored_rx_byte <= s_rx_byte; 
        r_data_is_ready  <= '1';    
      end if;

  
      if s_start_pressed = '1' and r_data_is_ready = '1' and s_tx_active = '0' then
        s_tx_dv_trigger <= '1'; 
        r_data_is_ready <= '0'; 
      end if;
      
    end if;
  end process p_CONTROL_LOGIC;


  U_TX : UART_TX
    generic map (
      g_CLKS_PER_BIT => g_CLKS_PER_BIT
    )
    port map (
      i_Clk       => i_Clk,
      i_TX_DV     => s_tx_dv_trigger, 
      i_TX_Byte   => s_tx_byte,      
      o_TX_Active => s_tx_active,    
      o_TX_Serial => o_TX_Serial,
      o_TX_Done   => o_TX_Done
    );
    
  o_TX_Active <= s_tx_active;

end rtl;

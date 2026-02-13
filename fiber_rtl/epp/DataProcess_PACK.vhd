library ieee;
use ieee.std_logic_1164.all;

package DataProcess_PACK is

CONSTANT MODULENUM						:INTEGER:= 14;
CONSTANT MAINNUM							:INTEGER:= 2;
CONSTANT DATA_WIDTH						:INTEGER:= 16;
CONSTANT ADDR_WIDTH						:INTEGER:= 6;
CONSTANT PERIOD_MODULE					:INTEGER:= 625; --10ms / 16 = 625us
CONSTANT COMNUM							:INTEGER:= 2;
--CONSTANT RECEIVE_FAILT_IMES_MAIN		:INTEGER:= 105;
--CONSTANT RECEIVE_FAILT_IMES_MODULE	:INTEGER:= 305;

component DataProcess is       
  generic (
    COMNUM 		: integer := 16;
	 ADDR_WIDTH : integer := 6);  
  port (
    Clk        	  	: in  std_logic;      
    nReset        	: in  std_logic; 
	 RxRdy				: in 	std_logic;
	 TxDone				: in 	std_logic;
	 TxCmd				: out std_logic;
	 Addr_DRAM_W		: out std_logic_vector(ADDR_WIDTH - 1 downto 0);
	 ReadFIFO			: out std_logic;
	 WriteDRAM			: out std_logic;
	 ReadDRAM			: out std_logic;
	 TransmitDataRdy	: in  std_logic;
	 Addr_DRAM_R		: out std_logic_vector(ADDR_WIDTH - 1 downto 0);
	 WriteFIFO			: out std_logic;
	 ReceivedDone		: out std_logic;
	 TxBusy				: in  std_logic;
	 Trig					: in  std_logic;
	 TxEnableo			: out std_logic
	 );                                        
end component;



component ContorlCore is       
  port (
    Clk        	  	: in  std_logic;      
    nReset        	: in  std_logic;

	 Addr_module_R		: in std_logic_vector((ADDR_WIDTH - 1)  downto 0);
	 Addr_module_W		: in std_logic_vector((ADDR_WIDTH - 1)  downto 0);
	 Data_module_in	: in std_logic_vector((DATA_WIDTH-1) downto 0);
	 Write_Module		: in std_logic := '1';
	 Read_Module		: in std_logic := '1';
	 Data_module_out	: out std_logic_vector((DATA_WIDTH -1) downto 0);

	 
	 Rdy_Module			: out	std_logic;
	 RxdDone_Module	: in  std_logic
	 );                                        
end component;

end DataProcess_PACK;
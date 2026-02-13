library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;
use ieee.numeric_std.all;
use work.DataProcess_PACK.all;

entity DataProcess is  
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
	 Addr_DRAM_R		: out std_logic_vector(ADDR_WIDTH - 1  downto 0);
	 WriteFIFO			: out std_logic;
	 ReceivedDone		: out std_logic;
	 TxBusy				: in  std_logic;
	 Trig					: in  std_logic;
	 TxEnableo			: out std_logic
	 );                                        
end entity;

architecture rtl of DataProcess is

type   R_states_typ is (IDLE_typ, READ_typ_A, READ_typ_B, Stop_typ);  							--璇绘暟鎹姸鎬
signal Readstate 			: R_states_typ;
type   W_states_typ is (IDLE_typ, WRITE_typ_A, WRITE_typ_B, Stop_typ,WaitTxProcess,WaitTxDone);  						--鍐欐暟鎹姸鎬
signal Writestate 			: W_states_typ;
type   states_typ is (IDLE, Start);  							--璇绘暟鎹姸鎬
signal State 			: states_typ;
signal DRAMReset_W			:	std_logic;
signal iAddr_DRAM_W			:	std_logic_vector(ADDR_WIDTH -1 downto 0);
signal iAddr_DRAM_W1			:	std_logic_vector(ADDR_WIDTH -1 downto 0);
signal iAddr_DRAM_W2			:	std_logic_vector(ADDR_WIDTH -1 downto 0);
signal iWriteDRAM				:	std_logic;
signal iWriteDRAM1			:	std_logic;
signal iWriteDRAM2			:	std_logic;
signal iWriteDRAM3			:	std_logic;
signal DRAMReset_R			:	std_logic;
signal iAddr_DRAM_R			:	std_logic_vector(ADDR_WIDTH -1 downto 0);
signal iReadDRAM				:	std_logic;
signal iWriteFIFO				:	std_logic;
signal iWriteFIFO1			:	std_logic;
signal iWriteFIFO2			:	std_logic;
signal iTxCmd					:	std_logic;
signal iTxCmd1					:	std_logic;
signal iTxCmd2					:	std_logic;
signal iReadFIFO				:  std_logic;
signal TxEnable				:  std_logic;
begin
TxEnableo	<= TxEnable;
ReadFIFO		<= iReadFIFO;
--/******************************Module Data Read************************/--
process(Clk,nReset)
variable	R_Cnt 	: integer range 0 to 15;
begin
if nReset = '0' then
	iReadFIFO		<= '0';
	ReceivedDone	<= '0';
	DRAMReset_W		<= '0';
	iWriteDRAM		<= '0';
	Readstate		<= IDLE_typ;
elsif Clk'event and Clk = '1' then
	WriteDRAM		<= iWriteDRAM1;
	iWriteDRAM1		<= iWriteDRAM;
	case Readstate is
		when IDLE_typ =>
			iReadFIFO		<= '0';
			ReceivedDone	<= '0';
			iWriteDRAM		<= '0';
			if RxRdy	= '1' then
				Readstate	<= READ_typ_A;
				DRAMReset_W	<= '0';
			else
				Readstate	<= IDLE_typ;
				DRAMReset_W	<= '1';
			end if;
		when READ_typ_A =>
			ReceivedDone	<= '0';
			DRAMReset_W		<= '0';		 
			if (iAddr_DRAM_W) = "11" then 							--63			--tiaozheng
				Readstate		<= Stop_typ;
				iWriteDRAM		<= '0';
				iReadFIFO		<= '0';			
			else
				iReadFIFO		<= '1';
				Readstate		<= READ_typ_A;
				iWriteDRAM		<= '1';
			end if;
		when Stop_typ =>
			ReceivedDone	<= '1';
			DRAMReset_W		<= '0';
			iReadFIFO		<= '0';
			iWriteDRAM		<= '0';
			Readstate		<= IDLE_typ;
		when others =>		null;
		end case;
	end if;
end process;

--/********************Write DRAM ,Data From EPP FIFO************--
		
process(Clk, nReset)
begin
if nReset = '0' then
	iAddr_DRAM_W		<= (others => '0');
	Addr_DRAM_W			<= (others => '0');
elsif Clk'event  and Clk = '1' then
	Addr_DRAM_W	<=	iAddr_DRAM_W1;	
	iAddr_DRAM_W1<= iAddr_DRAM_W;
	iAddr_DRAM_W2	<=	iAddr_DRAM_W;	
	if DRAMReset_W = '1' then
		iAddr_DRAM_W	<= (others => '0');
	elsif iWriteDRAM = '1' then 
		iAddr_DRAM_W 	<= iAddr_DRAM_W + '1';
	end if;
end if;
end process;


	ReadDRAM		<= iReadDRAM;	
--/******************************Module Data Write************************/--
process(Clk,nReset)
begin
if nReset = '0' then
	WriteFIFO			<= '0';
	iWriteFIFO			<= '0';
	iWriteFIFO1			<= '0';
	iWriteFIFO2			<= '0';
	DRAMReset_R			<= '0';
	iReadDRAM			<= '0';
	TxCmd					<= '0';
	iTxCmd				<= '0';	
	iTxCmd1				<= '0';
	iTxCmd2				<= '0';
	Writestate			<= IDLE_typ;
elsif Clk'event and Clk = '1' then
	WriteFIFO	<=	iWriteFIFO;
--	iWriteFIFO1	<=	iWriteFIFO2;
--	iWriteFIFO2	<=	iWriteFIFO;
	TxCmd			<= iTxCmd;
	iTxCmd1		<= iTxCmd2;
	iTxCmd2		<= iTxCmd;	
	case Writestate is
		when IDLE_typ =>
			iWriteFIFO			<= '0';
			iReadDRAM			<= '0';
			iTxCmd				<= '0';
			if TransmitDataRdy	= '1'  and TxDone = '1' and TxEnable = '1' then
				Writestate	<= WRITE_typ_A;
				DRAMReset_R	<= '1';
			else
				Writestate	<= IDLE_typ;
				DRAMReset_R	<= '1';
			end if;
		when WRITE_typ_A =>
			iTxCmd				<= '0';
			DRAMReset_R		<= '0';		 
			if (iAddr_DRAM_R) = "11" then 
				Writestate		<= Stop_typ;
				iReadDRAM		<= '0';
				iWriteFIFO <=  '0';			
			else
				iWriteFIFO	<=  '1';
				Writestate		<= WRITE_typ_A;
				iReadDRAM		<= '1';
			end if;
		when Stop_typ =>
			if TxDone = '1' and TxBusy = '0' then
				iTxCmd		<= '1';
				Writestate	<= WaitTxProcess;
			else
				Writestate	<= Stop_typ;
				iTxCmd		<= '0';
			end if;
			iWriteFIFO		<= '0';
			iReadDRAM		<= '0';
			DRAMReset_R		<= '0';
		when WaitTxProcess =>
			if TxDone = '0' then
				Writestate	<= WaitTxDone;
			else
				Writestate	<= WaitTxProcess;
			end if;
			iWriteFIFO		<= '0';
			iReadDRAM		<= '0';
			DRAMReset_R		<= '0';
			iTxCmd			<= '0';
		when WaitTxDone =>
			if TxDone = '1' then
				Writestate	<= IDLE_typ;
			else
				Writestate	<= WaitTxDone;
			end if;
			iWriteFIFO		<= '0';
			iReadDRAM		<= '0';
			DRAMReset_R		<= '1';
			iTxCmd			<= '0';
		when others =>		null;
		end case;
	end if;
end process;

--/********************Read DRAM ,Data Write to EPP FIFO************--
Addr_DRAM_R	<=	iAddr_DRAM_R;			
process(Clk, nReset)
begin
if nReset = '0' then
	iAddr_DRAM_R		<= (others => '0');
elsif Clk'event  and Clk = '1' then
	if DRAMReset_R = '1' then
		iAddr_DRAM_R	<= (others => '0');
	elsif iReadDRAM = '1' then 
		iAddr_DRAM_R 	<= iAddr_DRAM_R + '1';
	end if;
end if;
end process;

process(Clk, nReset)
begin
if nReset = '0' then
	TxEnable 	<= '0';
elsif Clk'event  and Clk = '1' then
	case state is
		when IDLE => 
			if Trig = '0' or RxRdy = '1' then
				state  	<= Start;
			else 
				state  	<= IDLE;
			end if;
			TxEnable 	<= '0';
		when  Start =>
			state  		<= Start;
			TxEnable 	<= '1';
		when others => null;
	end case;
end if;
end process;


end rtl;	
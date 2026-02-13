library ieee;
use ieee.std_logic_1164.all;

package EPP_PACK is

constant EPP_Ver		:std_logic_vector(7 downto 0) := x"00" ;

CONSTANT CON_TXARQLVL:INTEGER:=1;

CONSTANT TXFIFODEPTH	:INTEGER:=4;
CONSTANT RXFIFODEPTH	:INTEGER:=4;

constant DATABYTENUM :integer :=2**TXFIFODEPTH-2;

constant CRCBYTENUM  :integer :=2;

CONSTANT ARQTIMEOUT 	:INTEGER:=(DATABYTENUM + CRCBYTENUM + 6)*10;

constant SampleTimes	:integer :=8;
constant BYTE_WIDTH	:integer :=16;


constant StartBit		:std_logic:='0';
constant StopBit 		:std_logic:='1';
constant IDLEBit 		:std_logic:='1';

--constant FrameHead		:std_logic_vector(BYTE_WIDTH+1 downto 0):=(others=>StartBit);
--constant FrameTail		:std_logic_vector(BYTE_WIDTH+1 downto 0):=(others=>StopBit );

constant FrameHead	:std_logic_vector(8+2 downto 0):="10000000000";
constant FrameTail	:std_logic_vector(8+2 downto 0):=(others=>StopBit );

--component COM IS
--PORT
--	(	clk         	: in   	std_logic;
--		nReset 	    	: in   	std_logic;  
--		addr   			: in  	std_logic_vector(3  downto 0);
--		Din   			: in    std_logic_vector(15  downto 0);
--		Dout   			: out   std_logic_vector(15  downto 0);
--      nWR    			: in 	std_logic;
--      nRD    			: in 	std_logic;
--      nCS    			: in 	std_logic;
--      RxD		    	: in    std_logic;
--		Txd    			: out   std_logic;
--		nINT				: out   std_logic
--	);
--END component;

component EPP is
    port (
      CLK         	: in 		std_logic;                           			 --系统输入时钟输出       
      nReset      	: in 		std_logic;                                    --系统复位输入
		Data_Clk      	: in		std_logic;                                    --采样时钟时钟                                     
      TxD         	: out 	std_logic;                                    --发送串行数据缓冲位
      RxD				: in 		std_logic;                                    --接收串行数据缓冲位                                  
		TxFIFOWrite 	: in  	std_logic;                                    --发送FIFO写信号，微分			                                                                  
		TxCMD	    		: in  	std_logic;                                    --发送数据命令
      EPPTXBUF     	: in  	std_logic_vector(2*BYTE_WIDTH - 1 downto 0);    --发送器空闲标志
		TxDone      	: out		std_logic;                                    --发送FIFO数据入口                                    
		RxFIFORead  	: in    	std_logic;  	                               --接收FIFO读信号，微分	
      EPPRXBUF       : out   	std_logic_vector(2*BYTE_WIDTH - 1 downto 0);    --接收FIFO数据入口
		RXrdy				: out   	std_logic;                                    --接收数据成功
		RxErrorAll		: out   	std_logic                                    --接收错误标志
		);
end component;

component RxBuff is
  generic (
    WIDTH : integer := 4);         
  port (
    Clk        	  	: in  std_logic;      
    nReset        	: in  std_logic; 
    Data_CLK   	: in  std_logic; 
    RxERROR		  		: in  std_logic; 
    read          	: in  std_logic;    
    write         	: in  std_logic;  
    Dout 		  		: out std_logic_vector(2*BYTE_WIDTH - 1 downto 0);  
    Din  		  		: in  std_logic_vector(BYTE_WIDTH - 1 downto 0); 
--    Full          	: out std_logic;
    Empty         	: out std_logic;
	FIFOST		  		: out std_logic_vector(RXFIFODEPTH - 2 downto 0);
    FrameLength   	: out std_logic_vector(RXFIFODEPTH - 1 downto 0);
--    OverFlow	  		: out std_logic; 
--    RXWP		  			: in  std_logic;
    RXrdy         	: out std_logic; 
--    LOST		  			: out std_logic; 
    EOF			  		: in  std_logic
--    RxValidLength 	: in  std_logic_vector(WIDTH-1 downto 0)
--    ACKRequest    	: out std_logic
);  
end component;

component RXFCS IS                                                                                                         -- 0= disable FCS
  PORT (
    clk        		: IN  STD_LOGIC;
    nReset     		: IN  STD_LOGIC;  
    SCLK	   			: in  STD_logic;
    FlagDetect 		: in  STD_logic;
    Abort	   		: in  STD_logic;
    DRdy	   			: in  STD_logic;
    FErr	   			: in  STD_logic;
    RHR	   	   	: in  STD_logic_VECTOR(BYTE_WIDTH-1 DOWNTO 0);
    write      		: out STD_logic;
    EOF        		: out STD_logic;
    RxBUSY	   		: out STD_logic;
    RXSTART	   		: out STD_logic;
    FCSERR	   		: out std_logic;
	 RxLengthERR		: out std_logic;
	 FrameERR   		: out std_logic
--    RxValidLength 	: out  std_logic_vector(RXFIFODEPTH-1 downto 0)
    );  
end component;

component FlagDet is
port (
    clk        		: in  std_logic;   
    nReset     		: in  std_logic;     
    RxD        		: in  std_logic;
    SCLK   	   		: in  std_logic;  
--    ACK   	   		: out std_logic;
    FlagDetect 		: out std_logic;        -- Flag detected
    Abort      		: out std_logic);    
end component;

component RXCON is
port   (  
		clk        		: in   std_logic;
		nReset			: in   std_logic;  
		RXSTART			: in   std_logic;
		SCLK   	   	: in  std_logic;  
		RxD            : in   std_logic;
		DRdy 	         : out  Std_Logic; 
		FErr  			: out  Std_Logic; 
		RHR				: out  std_logic_vector(BYTE_WIDTH-1 downto 0)
       );
end component;

component ARQ is
port(
	clk					:in	std_logic;
	Data_CLK				:in 	std_logic;
	nReset				:in	std_logic;
	TxClk					:in	std_logic;
	TxCmd					:in	std_logic;											--发送命令
	TxFIFOEmpty			:in	std_logic;											--发送FIFO空状态，from TxBuff
	TxFrame				:in	std_logic;                                --应答帧请求信号，from RxBuff
	TxDone				:out	std_logic;                                --发送完成信号，to top
	TxEnable				:out	std_logic;                                --发送开始信号，to TxBuff
	TxDataQuest			:out	std_logic                                --发送数据请求，
);
end component;

component TxFcs IS                                
  PORT (
    Clk      			: IN  STD_LOGIC;                
    nReset     		: IN  STD_LOGIC; 
    TXCLK  				: IN  STD_LOGIC;      
    TxDataAvail 		: IN  STD_LOGIC;                                 
    TXSTART     		: OUT STD_LOGIC;  
	 TXFrame		 		: OUT STD_LOGIC;       
    TSREMPTY    		: IN  STD_LOGIC;  
    TXFIFOread  		: OUT STD_LOGIC;                     
    TSR         		: OUT STD_LOGIC_VECTOR(BYTE_WIDTH - 1 DOWNTO 0); 
    TXFIFOQ  			: IN  STD_LOGIC_VECTOR(BYTE_WIDTH - 1 DOWNTO 0));  
END component;

component TxBuff is
  generic (
    WIDTH : integer := 4);         
  port (
    Clk        	  	: in  std_logic;      
    nReset        	: in  std_logic; 
	 Data_CLK			: in 	std_logic;
--	 TXFIFOReset	  	: in  std_logic;   
    read          	: in  std_logic;    
    write         	: in  std_logic;   
    Dout 		  		: out std_logic_vector(BYTE_WIDTH - 1 downto 0);  
    Din  		  		: in  std_logic_vector(2*BYTE_WIDTH - 1 downto 0); 
    TxEnable      	: in  std_logic;          
	 TxDataAvail   	: out std_logic; 
--	 FIFOST		  		: out std_logic_vector(WIDTH-1 downto 0);
    Empty         	: out std_logic);  
end component;

component FlagIns is
  port (
    clk        		: in  std_logic;  
    TXCLK 				: in  std_logic;     
    nReset     		: in  std_logic;      
    oTxD       		: out std_logic;   
    iTxD       		: in  std_logic;   
    FrameValid 		: in  std_logic);
end component;

component TXCON is
  port (  
	 nReset				: in   std_logic; 
	 clk        		: in   std_logic;
	 TXCLK 				: in   std_logic;
	 TXSTART  			: in   std_logic;
	 TSR 					: in   std_logic_vector(BYTE_WIDTH - 1 downto 0);		
	 TxD           	: out  std_logic;
	 TSREMPTY      	: out  std_logic);
end component;


component FIFO IS
	PORT
	(
		aclr		: IN STD_LOGIC ;
		clock		: IN STD_LOGIC ;
		data		: IN STD_LOGIC_VECTOR (BYTE_WIDTH - 1 DOWNTO 0);
		rdreq		: IN STD_LOGIC ;
		wrreq		: IN STD_LOGIC ;
		empty		: OUT STD_LOGIC ;
		full		: OUT STD_LOGIC ;
		q		: OUT STD_LOGIC_VECTOR (BYTE_WIDTH - 1 DOWNTO 0);
		usedw		: OUT STD_LOGIC_VECTOR (TXFIFODEPTH - 1 DOWNTO 0)
	);
END component;

component Tx_FIFO_Manthester IS
	PORT
	(
		aclr		: IN STD_LOGIC  := '0';
		data		: IN STD_LOGIC_VECTOR (2*BYTE_WIDTH - 1 DOWNTO 0);
		rdclk		: IN STD_LOGIC ;
		rdreq		: IN STD_LOGIC ;
		wrclk		: IN STD_LOGIC ;
		wrreq		: IN STD_LOGIC ;
		q			: OUT STD_LOGIC_VECTOR (BYTE_WIDTH - 1 DOWNTO 0);
		rdempty	: OUT STD_LOGIC ;
		rdusedw	: OUT STD_LOGIC_VECTOR (TXFIFODEPTH - 1 DOWNTO 0);
		wrempty	: OUT STD_LOGIC ;
		wrusedw	: OUT STD_LOGIC_VECTOR (TXFIFODEPTH - 2 DOWNTO 0)
	);
END component;

component Rx_FIFO_Manthester IS
	PORT
	(
		aclr			: IN STD_LOGIC  := '0';
		data			: IN STD_LOGIC_VECTOR (BYTE_WIDTH - 1 DOWNTO 0);
		rdclk			: IN STD_LOGIC ;
		rdreq			: IN STD_LOGIC ;
		wrclk			: IN STD_LOGIC ;
		wrreq			: IN STD_LOGIC ;
		q				: OUT STD_LOGIC_VECTOR (2*BYTE_WIDTH - 1 DOWNTO 0);
		rdempty		: OUT STD_LOGIC ;
		rdusedw		: OUT STD_LOGIC_VECTOR (RXFIFODEPTH - 2 DOWNTO 0);
		wrempty		: OUT STD_LOGIC ;
		wrusedw		: OUT STD_LOGIC_VECTOR (RXFIFODEPTH - 1 DOWNTO 0)
	);
END component;

component crc16_32 is
	port
	(
		crc_reg			: out std_logic_vector(31 downto 0);
		crc				: out std_logic_vector(15 downto 0);
		d					: in  std_logic_vector(15 downto 0);
		calc				: in	std_Logic;
		init				: in  std_Logic;
		d_valid			: in  std_logic;
		clk				: in  std_logic;
		reset				: in  std_logic
   );
end component;
  -- polynomial: (0 5 12 16)
  -- data width: 8
  -- convention: the first serial data bit is D(7)
  function nextCRC16_D8
    ( Data				: std_logic_vector(7 downto 0);
      CRC				: std_logic_vector(15 downto 0) )
    return std_logic_vector;
 
end EPP_PACK;

package body EPP_PACK is

  -- polynomial: (0 5 12 16)
  -- data width: 8
  -- convention: the first serial data bit is D(7)
  function nextCRC16_D8  
    ( Data:  std_logic_vector(7 downto 0);
      CRC:   std_logic_vector(15 downto 0) )
    return std_logic_vector is

    variable D: std_logic_vector(7 downto 0);
    variable C: std_logic_vector(15 downto 0);
    variable NewCRC: std_logic_vector(15 downto 0);

  begin

    D := Data;
    C := CRC;

    NewCRC(0) := D(4) xor D(0) xor C(8) xor C(12);
    NewCRC(1) := D(5) xor D(1) xor C(9) xor C(13);
    NewCRC(2) := D(6) xor D(2) xor C(10) xor C(14);
    NewCRC(3) := D(7) xor D(3) xor C(11) xor C(15);
    NewCRC(4) := D(4) xor C(12);
    NewCRC(5) := D(5) xor D(4) xor D(0) xor C(8) xor C(12) xor C(13);
    NewCRC(6) := D(6) xor D(5) xor D(1) xor C(9) xor C(13) xor C(14);
    NewCRC(7) := D(7) xor D(6) xor D(2) xor C(10) xor C(14) xor C(15);
    NewCRC(8) := D(7) xor D(3) xor C(0) xor C(11) xor C(15);
    
    NewCRC(9) := D(4) xor C(1) xor C(12);
    NewCRC(10):= D(5) xor C(2) xor C(13);
    NewCRC(11):= D(6) xor C(3) xor C(14);
    NewCRC(12):= D(7) xor D(4) xor D(0) xor C(4) xor C(8) xor C(12) xor C(15);
    
    NewCRC(13):= D(5) xor D(1) xor C(5) xor C(9) xor C(13);
    NewCRC(14):= D(6) xor D(2) xor C(6) xor C(10) xor C(14);
    NewCRC(15):= D(7) xor D(3) xor C(7) xor C(11) xor C(15);

    return NewCRC;

  end nextCRC16_D8;

end EPP_PACK;
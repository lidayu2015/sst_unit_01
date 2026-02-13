--/*======================================================*/
--/*           Copyright(c)  Co., Ltd.          */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: RxBuff.vhd                           		 */
--/* Description: Receiver data buffer file    		 	 	 */
--/* Author:   				                            */
--/* Date:                                       */
--/*======================================================*/
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

use work.EPP_PACK.all;

entity RxBuff is
  generic (
    WIDTH : integer := 3);         
  port (
    Clk        	  	: in  std_logic;      
    nReset        	: in  std_logic; 
	 Data_CLK			: in  std_logic; 
    RXERROR		  		: in  std_logic; 													--接收错误，from RXFCS			
    read          	: in  std_logic;                                   	--接收FIFO读信号，from top		 
    write         	: in  std_logic;                                   	--接收FIFO写信号，from RXFCS
    Dout 		  		: out std_logic_vector(2*BYTE_WIDTH - 1 downto 0);   	--接收FIFO数据，to top
    Din  		 	 	: in  std_logic_vector(BYTE_WIDTH - 1 downto 0);   	--接收FIFO数据，from RXFCS
--    Full          	: out std_logic;                                   	--接收FIFO满标志
    Empty         	: out std_logic;                                   	--接收FIFO空标志，to top
	 FIFOST		  		: out std_logic_vector(RXFIFODEPTH - 2 downto 0);     --接收FIFO数据状态
    FrameLength   	: out std_logic_vector(RXFIFODEPTH - 1 downto 0);     --接收帧长度，to top 
--    RXWP		  			: in  std_logic;                                   	--接收数据写保护命令，from top
    RxRdy         	: out std_logic;                                   	--接收数据成功标志，to top
    EOF			  		: in  std_logic                                    	--接收数据完成标志，form RXFCS
--    RxValidLength 	: in  std_logic_vector(RXFIFODEPTH - 1 downto 0)      --接收数据长度，	from  RXFCS
);                                                                       
end entity;                                                              

architecture rtl of RxBuff is
--constant FIFO_DEPTH 		: std_logic_vector(WIDTH-1 downto 0) := (others => '1');		--FIFO数据深度
type states_typ 	is (IDLE_typ, WRITE_typ, READ_typ,DELAY_typ,ReadOnly_typ,Stop_typ);  --接收FIFO状态
signal p_state,n_state 	: states_typ;																
signal iwrite,rd_i	   	: std_logic;																--接收FIFO读写信号
signal Addr 				: std_logic_vector(WIDTH-1 downto 0);								--接收FIFO地址
signal iAddr 				: std_logic_vector(WIDTH-1 downto 0);								--接收FIFO地址缓冲
signal RxFrameSize   	: std_logic_vector(RXFIFODEPTH - 1 downto 0); 					--接收帧长度
signal iFIFOUsed			: std_logic_vector(RXFIFODEPTH - 1 downto 0); 					--接收帧长度
signal LoadFrameSize 	: std_logic;      														--接收帧长度锁存信号
signal CountRst 			: std_logic;                              						--接收数据计数器复位信号
signal CountAddEn 		: std_logic; 																--接收数据计数器使能信号
signal iDout 				: std_logic_vector(2*BYTE_WIDTH - 1 downto 0);						--数据缓冲
signal iOverFlow			: std_logic; 																--数据被覆盖标志
signal iRxValidLength  	: std_logic_vector(WIDTH-1 downto 0); 								--接收数据有效长度
--type 	 RAM is array (integer range <>) of std_logic_vector(BYTE_WIDTH - 1 downto 0);--接收存储数据单元
--signal data : RAM(0 to (2** WIDTH-1) ) := (others => "0000000000000000"); 
--signal iACKRequest_SHF	: std_logic_vector(1 downto 0);										--接收FIFO应答请求缓存
--signal iACKRequest 		: std_logic;																--接收FIFO应答请求
signal iwrite1				: std_logic;
signal iRxrdy				: std_logic;                                                --接收FIFO应答请求
signal iRxrdy1,iRxrdy2	: std_logic;																--接收成功信号         
signal iRxrdyShift		: std_logic_vector(2 downto 0);
signal iEmpty,iread		: std_logic;
signal read_syn			: std_logic_vector(1 downto 0);
signal FIFOUsed			: std_logic_vector(RXFIFODEPTH - 2 downto 0);
signal WriteFIFOLen		: std_logic_vector(RXFIFODEPTH - 1 downto 0);
signal iDin					: std_logic_vector(BYTE_WIDTH  - 1 downto 0);
begin 
--/**********************************************************************
--功能描述:  接收数据缓存模块
--输　  入:  模块时钟，复位，输入数据，读信号，写信号
--输　  出:  输出数据，缓存空标志，缓存使用深度
--作　  者:  
--最后修改:            
--***********************************************************************/
--U9: FIFO PORT map	(
--		aclr					=> CountRst,
--		clock					=> CLK,
--		data					=> Din,
--		rdreq					=> read,
--		wrreq					=> iwrite,
--		empty					=> iEmpty,
--		full					=> Full,
--		q		   			=> iDout,
--		usedw					=> FIFOUsed
--	);	

U10:	Rx_FIFO_Manthester PORT map	(
		aclr					=>	CountRst,
	   data	            =>	iDin,
	   rdclk	            =>	Data_CLK,
	   rdreq	            =>	read,
	   wrclk	            =>	CLK,
	   wrreq	            =>	iwrite,
	   q		            =>	iDout,
	   rdempty           =>	Empty,
	   rdusedw           =>	FIFOUsed,
--	   wrempty				=>
	   wrusedw				=> WriteFIFOLen
	);
	
FIFOST		<=	FIFOUsed;
--iFIFOUsed	<= '0' & FIFOUsed;
iEmpty			<= '1' when WriteFIFOLen = "0010" else '0';

process (CLK, nReset)
begin
	if (nReset = '0') then
		read_syn 			<= "00";
	elsif (CLK'event and CLK = '1') then
		read_syn 			<= read_syn(0) & read;
	end if;
end process;

--/**********************************************************************
--功能描述:  接收缓存写信号与接收成功信号寄存
--输　  入:  写信号，接收成功信号
--输　  出:  写信号，接收成功信号
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (Data_CLK, nReset)
begin 
if nReset = '0' then
	RxRdy  			<= '0';
	iRxrdyShift	<= (others => '0');
elsif Data_CLK'event and Data_CLK = '1' then
	RxRdy				<= iRxrdyShift(2);
	iRxrdy2			<= iRxrdy1;
	iRxrdy1     	<= iRxrdy;		
	if iRxrdy2 = '0' then
		iRxrdyShift	<= (others => '0');
	else
		iRxrdyShift	<=	iRxrdyShift(1 downto 0) & iRxrdy2;
	end if;
end if;
end process;

--/**********************************************************************
--功能描述:  接收缓存写信号与接收成功信号寄存
--输　  入:  写信号，接收成功信号
--输　  出:  写信号，接收成功信号
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (clk, nReset)
begin 
if nReset = '0' then
	iwrite 	<=	'0';
	iwrite1	<= '0';
	iDin		<= (others => '0');
elsif clk'event and clk = '1' then
	iwrite   <= iwrite1;
	iwrite1   <= write;
	iDin		<=  Din;
end if;
end process;

--/**********************************************************************
--功能描述:  接收缓存数据读取处理
--输　  入:  读信号，接收缓存输出数据
--输　  出:  读信号，接收缓存输出数据
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (Data_CLK, nReset)
begin 
if nReset = '0' then
	Dout 	<= (others => '0');
	iread	<= '0';
--	RxRdy  	<= '0';
elsif Data_CLK'event and Data_CLK = '1' then
--	RxRdy    <= iRxrdy;		--原来是有3次时钟的延时
	iread	<= read;
	if iread = '1' then
		Dout	<= iDout;
	else
		Dout 	<= (others => '0');
	end if;
end if;
end process;

--FrameLength	<= RxFrameSize;

--/**********************************************************************
--功能描述:  接收数据有效长度锁存
--输　  入:  锁存信号，接收数据有长度
--输　  出:  接收数据有效长度
--作　  者:  
--最后修改:            
--***********************************************************************/	
--process (Clk, nReset)
--begin  
--if nReset = '0' then 
--	RxFrameSize		 	<= (others => '0');
--	iRxValidLength  	<= (others => '0');
--elsif Clk'event and Clk = '1' then
--	if LoadFrameSize = '1' then
--		RxFrameSize 	<= WriteFIFOLen - CRCBYTENUM;
--		iRxValidLength <=  RxValidLength;
--	end if;
--end if;
--end process;

--/**********************************************************************
--功能描述:  接收缓存接收状态机
--输　  入:  接收缓存写信号，接收串行数据完成标志，接收数据有效长度，接收缓存空标志
--输　  出:  接收数据成功标志，数据长度锁存信号，缓存复位信号
--作　  者:  
--最后修改:            
--***********************************************************************/	
PROCESS (Clk, nReset,p_state, write, read, EOF, RxFrameSize, Addr,RXERROR,iRxValidLength)
BEGIN 
if nReset = '0' then            
	p_state 			<= IDLE_typ;
	iRxrdy     		<= '0';									--接收陈功状态清零
--	LoadFrameSize 	<= '0';									--锁存接收帧长度无效
	CountRst 		<= '0';									--地址计数器复位无效	
elsif Clk'event and Clk = '1' then
    CASE p_state IS
		WHEN IDLE_typ =>												--空闲状态
			iRxrdy     		<= '0';									--接收陈功状态清零
--			LoadFrameSize 	<= '0';									--锁存接收帧长度无效	
			IF iwrite1 = '1' THEN										--如果写信号到来，状态跳转到WRITE_typ
				p_state   	<= WRITE_typ;
				CountRst 	<= '0';									--地址计数器复位无效
			ELSE
				p_state   	<= IDLE_typ;							
				CountRst 	<= '1';									--地址计数器复位有效
			END IF;
		WHEN WRITE_typ =>												--写FIFO状态
			IF (EOF = '1') then										--如果接收完成
				if RXERROR = '0' then								--并且无错误，接受成功标志位有效
					iRxrdy   <= '1';									
					p_state  <= ReadOnly_typ;						--状态跳转到READ_typ
--					LoadFrameSize <= '1';							--锁存接收数据长度
				else
					iRxrdy   <= '0';									--如果接受完成，但发现有错误
					p_state  <= IDLE_typ;							--接收成功标志清零，状态跳转回IDLE_typ
--					LoadFrameSize <= '0';							--锁存接收数据长度无效
				end if;
				CountRst   	<= '0';									--如果接收完成，计数器复位
			ELSE
				if RXERROR = '0' then								--并且无错误，接受成功标志位有效
					iRxrdy     	<= '0';								--如果接受未完成，继续接收
					p_state     <= WRITE_typ;
--					LoadFrameSize <= '0';
					CountRst    <= '0';
				else
					iRxrdy   <= '0';									--如果接受完成，但发现有错误
					p_state  <= IDLE_typ;							--接收成功标志清零，状态跳转回IDLE_typ
--					LoadFrameSize <= '0';							--锁存接收数据长度无效
					CountRst	<= '1';
				end if;
			END IF;
--		WHEN DELAY_typ =>
--			iRxrdy   		<= '0';									
--			p_state  		<= READ_typ;							--状态跳转到READ_typ
--			LoadFrameSize 	<= '0';									--锁存接收数据长度
--			CountRst    	<= '0';
--		WHEN READ_typ =>												--读FIFO状态
--			LoadFrameSize 	<= '0';									--鏁版嵁闀垮害閿佸瓨淇″彿鏃犳晥
--			if iRxValidLength = RxFrameSize then
--				p_state  	<= ReadOnly_typ;
--				CountRst		<=	'0';
--				iRxrdy		<=	'1';									--鏁版嵁鎺ユ敹鎴愬姛鏍囧織鏈夋晥
--			else
--				p_state  	<= IDLE_typ;
--				CountRst		<=	'1';
--				iRxrdy		<=	'0';
--			end if;			
		when ReadOnly_typ=>											--只读状态
--			LoadFrameSize 	<= '0';																	--******************************--
			IF WriteFIFOLen = CRCBYTENUM THEN							--如果读完数据，跳转回IDLE_typ，复位计数器
				CountRst <= '1';
			ELSE														--如果未读完，继续停在只读状态
				CountRst <= '0';									--******************************--
			END IF;
			if write = '1' then
				p_state  <= WRITE_typ;
				iRxrdy  	<= '0';
				CountRst <= '1';
			elsif iEmpty = '1' then
				p_state  <= IDLE_typ;
				iRxrdy  	<= '0';
				CountRst <= '1';
			elsif read_syn(1)  = '1' then
				p_state  <= ReadOnly_typ;
				iRxrdy  	<= '0';									--*****濡傛灉鏄疍SP璇诲彇锛屾浣嶉渶缁欌€鈥*--
				CountRst <= '0';				
--			else	
--				p_state  <= ReadOnly_typ;
--				iRxrdy  	<= '1';									--*****如果是DSP读取，此位需给‘1’**--
--				CountRst <= '0';
			end if;
--		when Stop_typ =>
--			LoadFrameSize 	<= '0';	
--			IF WriteFIFOLen = CRCBYTENUM THEN							--如果读完数据，跳转回IDLE_typ，复位计数器
--				CountRst <= '1';
--			ELSE														--如果未读完，继续停在只读状态
--				CountRst <= '0';									--******************************--
--			END IF;	
--			if write = '1' then
--				p_state  <= WRITE_typ;
--				iRxrdy  	<= '0';
--				CountRst <= '1';
--			elsif iEmpty = '1' then
--				p_state  <= IDLE_typ;
--				iRxrdy  	<= '0';
--				CountRst <= '1';
--			else
--				p_state  <= Stop_typ;
--				iRxrdy  	<= '0';									--*****濡傛灉鏄疍SP璇诲彇锛屾浣嶉渶缁欌€鈥*--
--				CountRst <= '0';				
--			end if;
		when others=>NULL;
    END CASE;
end if;
END PROCESS;

end rtl;

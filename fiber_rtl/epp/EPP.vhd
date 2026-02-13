--/*======================================================*/
--/*           Copyright(c)           */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: EPP.vhd                           			 */
--/* Description: Communication Module Top layer file     */
--/* Author:   				                            */
--/* Date:                                       */
--/*======================================================*/
LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.numeric_std.all;

use work.EPP_PACK.all;

entity EPP is
    port (
      	CLK         	: in 		std_logic;                           			 --系统输入时钟输出        
      	nReset      	: in 		std_logic;                                    --系统复位输入
		Data_Clk       : in		std_logic;                                    --采样时钟时钟
		                                                                     
      	TxD         	: out 	std_logic;                                    --发送串行数据缓冲位
      	RxD				: in 		std_logic;                                    --接收串行数据缓冲位
                                                                           
		TxFIFOWrite 	: in  	std_logic;                                    --发送FIFO写信号，微分			                                                                  
		TxCMD	    		: in  	std_logic;                                    --发送数据命令
      	EPPTXBUF     	: in  	std_logic_vector(2*BYTE_WIDTH - 1 downto 0);  --发送FIFO数据入口
		TxDone      	: out		std_logic;                                    --发送器空闲标志
		                                                                     
		RxFIFORead  	: in    	std_logic;  	                               --接收FIFO读信号，微分                                   --接收FIFO复位命令		
      	EPPRXBUF       : out   	std_logic_vector(2*BYTE_WIDTH - 1 downto 0);    --接收FIFO数据入口
		RXrdy				: out   	std_logic;                                    --接收数据成功
		RxFIFOEmpty		: out 	std_logic;												 --接收FIFO空标志
		
		RxErrorAll		: out   	std_logic                                     --接收错误标志                                    --发送失败
		);
end entity;

architecture rtl of EPP is
--/****************************************************************************/
--ARQ	signal
signal TxEnable      :std_logic;															--发送信号
--signal RxValidLength	:std_logic_vector(RXFIFODEPTH-1 downto 0);				--接收数据长度
--/****************************************************************************/
--Tx	signal
signal TXSTART      	:std_logic;															--发送开始信号
signal TXFIFOread		:std_logic;															--发送FIFO读信号
signal TSR   			:std_logic_vector(BYTE_WIDTH - 1 downto 0); 				--发送数据，单字
signal iTxFIFOWrite 	:std_logic;															--发送FIFO写信号
signal TXFIFOQ   		:std_logic_vector(BYTE_WIDTH - 1 downto 0);				--重发次数
signal iTxFIFOEmpty 	:std_logic;															--发送FIFO空标志
signal iTxD:std_logic;															--发送串行数据输出
--signal dTxD:std_logic;															--发送串行数据输出
--signal iRxD:std_logic;															--发送串行数据输出
signal FrameValid		:std_logic;															--数据帧有效标志
signal TxDataAvail   :std_logic;															--发送缓冲数据有效标志
signal TSREMPTY      :std_logic;															--发送控制器空闲标志
--/****************************************************************************/
--Rx	 signal
signal RXSTART			:std_logic;															--接收开始信号	
signal RxFIFOWrite	:std_logic;															--接收FIFO写信号
signal iRxFIFOWrite 	:std_logic;															--接收FIFO写信号缓冲
signal RHR				:std_logic_vector(BYTE_WIDTH - 1 downto 0);				--接收数据，单字
signal EOF 				:std_logic;															--接收帧结束信号
signal FlagDetect		:std_logic;															--帧头检测到标志	
signal Abort			:std_logic;															--接收端无数据信号
signal DRdy				:std_logic;															--单字接收完成标志
signal FErr				:std_logic;															--接收帧错误标志
signal RxERROR			:std_logic;															--接收数据错误标志
--/****************************************************************************/
signal TXFrame			:std_logic;															--发送帧信号	
signal iFCSERR			:std_logic;															--CRC校验失败标志
signal TXDataQuest 	:std_logic;															--发送数据请求
signal TXCLK			:std_logic;															--波特率时钟
signal iRxLengthERR 	:std_logic;															--接收数据长度错误
--signal iFlagDetect	:std_logic;															--帧检测到标志缓冲位
signal FrameERR		:std_logic;
signal TxCMDbuf      :std_logic;
begin

--/**********************************************************************
--功能描述:  发送数据模块启动控制模块
--输　  入:  模块时钟，复位，波特率时钟，启动发送命令，发送缓存空，发送帧有效命令
--输　  出:  启动并串转换命令，发送控制器空闲标志，发送请求标志
--作　  者:  
--最后修改:           
--***********************************************************************/
U0:ARQ port    map(
      CLK					=>CLK, 
		Data_CLK				=>Data_Clk,
      nReset				=>nReset, 
      TXCLK	    			=>TXCLK, 								--波特率时钟
      TxCMD					=>TxCMD,									--发送命令，from top
		TxFIFOEmpty			=>iTxFIFOEmpty,    					--发送FIFO空状态，from TxBuff
		TXFrame				=>TXFrame,								--发送帧头信号，from TXFrame
		TxEnable      		=>TxEnable,       					--发送开始信号，to TxBuff
		TxDone 				=>TxDone,								--发送完成信号，to top
      TXDataQuest			=>TXDataQuest							--发送数据请求标志，
		);	
        
--/**************************************************************************************/
iTxFIFOWrite	<= TxFIFOWrite and (not TXDataQuest);		--放置正在发送时向发送缓存中写入数据

--/**********************************************************************
--功能描述:  发送数据缓存模块
--输　  入:  模块时钟，复位，读缓存命令，写缓存命令，缓存输入数据，开始发送信号
--输　  出:  缓存输出数据，发送数据有效标志，发送缓存空标志
--作　  者:  
--最后修改:            
--***********************************************************************/
U1:TxBuff generic map(WIDTH=>TXFIFODEPTH)       
		   port    map(
      	CLK					=>CLK,
		Data_CLK				=>Data_Clk,		
      	nReset				=>nReset, 
		read					=>TXFIFOread,  						--发送FIFO读信号，from TxFcs
		write					=>iTxFIFOWrite,  						--发送FIFo写信号，from  top 
		Dout 					=>TXFIFOQ,								--发送数据， to TxFcs
		Din         		=>EPPTXBUF,								--发送数据， from top
		TxEnable    		=>TxEnable,   							--开始发送信号，from ARQ
		TxDataAvail 		=>TxDataAvail,							--发送FIFO数据有效标志，to TxFcs
		EMPTY					=>iTxFIFOEmpty);						--发送FIFo空标志， to top 

--/**********************************************************************
--功能描述:  发送数据控制模块
--输　  入:  模块时钟，复位，波特率时钟，发送数据有效标志，发送帧有效标志，开始发送信号，待发送的并行数据，
--输　  出:  发送字节完成标志，发送缓存读信号，处理后待发送的并行数据
--作　  者:  
--最后修改:            
--***********************************************************************/
U2: TxFcs PORT map(
      CLK					=>CLK,                          
      nReset				=>nReset,  
		TXCLK					=>TXCLK,        						--波特率时钟
		TxDataAvail			=>TxDataAvail,               		--发送数据有效标志， from TxBuff
		TXFrame				=>TXFrame,               			--发送帧标志请求， to ARQ
		TXSTART   			=>TXSTART,          					--开始发送信号，to TXCON
		TSREMPTY 			=>TSREMPTY,								--并串转换完成标志，from TXCON
		TXFIFOread  		=>TXFIFOread,                    --发送FIFO读信号，to TxBuff
		TSR       			=>TSR,									--发送数据， to TXCON
		TXFIFOQ  			=>TXFIFOQ);				 				--发送数据， from TxBuff               

--/**********************************************************************
--功能描述:  发送数据并串转换模块
--输　  入:  模块时钟，复位，波特率时钟，启动转换命令，待发送的并行数据，
--输　  出:  并串转换完成标志，串行数据输出
--作　  者:  
--最后修改:            
--***********************************************************************/		
		U3: TXCON PORT map(
      CLK					=>CLK,                          
      nReset				=>nReset,  
		TXCLK	    			=>TXCLK,                 			--波特率时钟
		TSREMPTY 			=>TSREMPTY,								--发送控制器发送完毕标志， to TxFcs
		TXSTART     		=>TXSTART,                       --发送开始信号， from TxFcs
		TxD       			=>iTxD,									--发送串行数据输出， to FlagINs
		TSR  					=>TSR); 									--并行数据输入， from TxFcs

--/**********************************************************************
--功能描述:  帧头插入模块
--输　  入:  模块时钟，复位，波特率时钟，发送帧头有效标志，串行数据输入，
--输　  出:  串行数据输出
--作　  者:  
--最后修改:            
--***********************************************************************/				
U4: FlagIns port map(
      CLK					=>CLK,                          
      nReset				=>nReset,  
		TXCLK	    			=>TXCLK,     							--波特率时钟
		oTxD        		=>TxD, 									--对外发送信号，to  top
		iTxD        		=>iTxD,									--对内接收发送信号，from TXCON
      FrameValid			=>FrameValid);							--帧标志插入信号， 
        
FrameValid		<=TXFrame;											--发送新数据可触发发送帧标志信号有效

--/**********************************************************************
--功能描述:  接收数据缓存模块
--输　  入:  模块时钟，复位，接收错误标志，读接收缓存信号，写接收缓存信号，接收到的并行数据输入，
--				接收完毕信号，接收完成后的有效数据长度
--输　  出:  并行数据输出，接收数据成功标志
--作　  者:  
--最后修改:           
--***********************************************************************/	
RxERROR			<= iFCSERR or iRxLengthERR or FrameERR;	--CRC校验错误与接收帧长度错误汇集为接收错误
RxErrorAll		<= RxERROR;							
U5: RxBuff generic map(WIDTH=>RXFIFODEPTH)       
 port map(
      CLK					=>CLK,                          
      nReset				=>nReset, 
		Data_Clk				=>Data_Clk,
      RxERROR				=>RxERROR,								--接收错误，from RXFCS			
		read					=>RxFIFORead,  						--接收FIFO读信号，from top
		write					=>RxFIFOWrite,    					--接收FIFO写信号，from RXFCS
		Dout 					=>EPPRXBUF,								--接收FIFO数据，to top
		Din         		=>RHR,									--接收FIFO数据，from RXFCS
		Empty					=>RxFIFOEmpty,
--		RXWP					=>'0',									--接收数据写保护命令，from top
		EOF         		=>EOF,									--接收数据完成标志，form RXFCS
		RXrdy       		=>RXrdy									--接收数据成功标志，to top
--		RxValidLength		=>RxValidLength						--接收数据长度，	from  RXFCS
		); 												

--/**********************************************************************
--功能描述:  接收数据控制模块
--输　  入:  模块时钟，复位，采样时钟，帧头检测到标志，串行总线空闲标志，字节接收完成标志，
--				接收帧错误标志，接收完成后的并行数据
--输　  出:  接收完成标志，启动接收命令，写接收缓存信号，接收数据校验错误，接收数据长度错误，
--				接收数据有效长度
--作　  者:  
--最后修改:            
--***********************************************************************/			
U6:RXFCS PORT map(
		clk   	   		=>clk,
		nReset				=>nReset,
		SCLK					=>'1',									--采样时钟									
		FlagDetect			=>FlagDetect,							--帧标志检测到信号 from  FlagDet
		Abort					=>Abort,									--接收串行总线上无数据标志，from FlagDet
		DRdy					=>DRdy,									--单字接收完成，from RXCON
		FErr					=>FErr,									--接收帧错误。from RXCON
		RHR					=>RHR,									--接收并行数据，from RXCON
		EOF					=>EOF,									--接收数据完成标志，to RxBuff									
		RXSTART				=>RXSTART,								--开始接收命令，to RXCON
		write					=>iRxFIFOWrite,						--接收FIFO写信号，to RxBuff
      FCSERR				=>iFCSERR,								--接收CRC校验错误标志，to RxBuff
		RxLengthERR			=>iRxLengthERR,						--接收帧错误标志，to RxBuff
		FrameERR				=>FrameERR								--接收帧错误标志，to RxBuff
--		RxValidLength		=>RxValidLength						--接收有效数据长度， to RxBuff
		);

--/**********************************************************************
--功能描述:  接收数据串并转换模块
--输　  入:  模块时钟，复位，采样时钟，启动接收命令，串行数据输入，
--输　  出:  字节接收完毕标志，接收帧错误标志，串并转换后的并行数据，
--作　  者:  
--最后修改:            
--***********************************************************************/				
U7: RXCON    port map (
		clk					=>clk,
		SCLK					=>'1',
		nReset				=>nReset,
		RXSTART				=>RXSTART,								--开始接收信号，from RXFCS  
		RxD 					=>RxD,									--接收串行数据输入， from top
		DRdy					=>DRdy,									--接收单字完成标志， to RXFCS
		FErr					=>FErr,									--接收帧错误， to RXFCS
		RHR					=>RHR);									--接收并行数据，to RXFCS

--/**********************************************************************
--功能描述:  帧头检测模块
--输　  入:  模块时钟，复位，采样时钟，串行数据输入，
--输　  出:  帧头检测到标志，串行数据总线空闲标志
--作　  者:  
--最后修改:            
--***********************************************************************/				
U8:	FlagDet port map (
		clk					=>clk,
		nReset				=>nReset,
		SCLK					=>'1',									--采样时钟
		RxD					=>RxD,									--接收串行数据输入， from top
		FlagDetect			=>FlagDetect,							--检测到帧标志， to RXFCS
		Abort					=>Abort);								--检测到串行接收空闲， to RXFCS

--/**********************************************************************
--功能描述:  接收缓存写微分信号产生
--输　  入:  写缓存信号
--输　  出:  写缓存微分信号
--作　  者:  
--最后修改:            
--***********************************************************************/
process (CLK, nReset)
variable iRxFIFOWrite_SHF:std_logic_vector(1 downto 0);
begin
if (nReset = '0') then
    iRxFIFOWrite_SHF:= (others => '0');
    RxFIFOWrite			<='0';
elsif (CLK'event and CLK = '1') then
    iRxFIFOWrite_SHF 	:= iRxFIFOWrite_SHF(0) & iRxFIFOWrite;
    RxFIFOWrite		 	<= (not iRxFIFOWrite_SHF(1)) and iRxFIFOWrite_SHF(0);
end if;
end process;

--/**********************************************************************
--功能描述:  波特率时钟产生
--输　  入:  模块时钟
--输　  出:  波特率时钟
--作　  者:  
--最后修改:            
--***********************************************************************/
process (nReset, CLK)
variable iCounter : integer range 0 to 8-1; -- Counter
begin
 if (nReset = '0') then
     iCounter := 0;
     TXCLK       		<= '0';
	  TxCMDbuf			<= '0';
 elsif (CLK'event and CLK='1') then
	  TxCMDbuf			<= TxCMD;
	  TXCLK <= '0';													
		if(TxCMD = '1' and TxCMDbuf = '0') then
			 iCounter:= 0;
		elsif (iCounter = (8-1)) then								--每个位采样8次
			 TXCLK 	<= '1';
			 iCounter:= 0;
		else	
			 iCounter:= iCounter + 1;
		end if;
 end if;
end process;

end rtl;


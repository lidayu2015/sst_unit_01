--/*======================================================*/
--/*           Copyright(c)           */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: ARQ.vhd           	                		 */
--/* Description: Transimtter data start and stop file    */
--/* Author:   				                            */
--/* Date:                                      */
--/*======================================================*/
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_signed.all;
use work.EPP_PACK.all;

entity ARQ is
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
end entity;

architecture rtl of ARQ is

type		STATUS	is	(IDLE,TxDataFrameSts,BufSts,TxDataFrameBufSts);
signal	p_state,n_state				:	STATUS;
signal	TxDataFrameQuest				:	std_logic;							--发送数据帧请求
signal	iTxStart							:	std_logic;							--发送命令
signal	TxRequestRst					:	std_logic;							--重发请求复位信号
signal	TxFrameDelay					:	std_logic;							--发送帧状态延时信号
signal	TxFrameDelayCounterEn		:	std_logic;							--发送帧状态延时计数器计数使能
signal	iReReadEn						:	std_logic;							--重读FIFO数据信号
signal	iTxDone							:	std_logic;							--发送完成信号
signal	TxDone_syn						:	std_logic_vector(1 downto 0);	--发送完成信号
--signal	TxDataFrameQuest_Approved	:	std_logic;							--发送数据有效信号
signal	iTxCmd,iTxCmd1,iTxCmd2		:	std_logic := '0';	
signal	iTxCmdShift						:	std_logic_vector(2 downto 0);	

begin

TxEnable					<=		iTxStart;
TxDataQuest				<=		TxDataFrameQuest;

--/**********************************************************************
--功能描述:  跨时钟域信号处理
--输　  入:  发送命令
--输　  出:  发送请求允许信号
--作　  者:  
--最后修改:            
--***********************************************************************/	  
process(nReset , Clk)
begin
	if (nReset = '0')	then
		iTxCmd				<=	'0';
		iTxCmd1				<= '0';
		iTxCmdShift			<= (others => '0');
	elsif	(Clk'event and Clk = '1')	then
		iTxCmd2				<= iTxCmd1;
		iTxCmd1				<= TxCmd;
		iTxCmd				<= iTxCmdShift(2);
		if iTxCmd2 = '0' then
			iTxCmdShift	<= (others => '0');
		else
			iTxCmdShift			<= iTxCmdShift(1 downto 0) & iTxCmd2;
		end if;
	end if;
end process;


TxDone	<= TxDone_syn(1);
process (Data_CLK, nReset)
begin
	if (nReset = '0') then
		TxDone_syn 			<= "00";
	elsif (Data_CLK'event and Data_CLK = '1') then
		TxDone_syn 			<= TxDone_syn(0) & iTxDone;
	end if;
end process;

--/**********************************************************************
--功能描述:  发送器空闲标志产生模块
--输　  入:  发送控制状态，发送数据请求标志
--输　  出:  发送器空闲标志
--作　  者:  
--最后修改:            
--***********************************************************************/	
process(nReset , Clk)
begin
	if (nReset = '0')	then
		iTxDone		<=		'0';
	elsif	(Clk'event and Clk = '1')	then
		if (p_state	=	IDLE)	then													--当ARQ状态机空闲时，发送完标志位置位
			iTxDone	<= '1';
		elsif	(TxDataFrameQuest	=	'1')	then									--当发送数据请求有效时，发送完成标志清零
			iTxDone	<=	'0';
		end if;
	end if;
end process;
--/**********************************************************************
--功能描述:  发送状态转移模块
--输　  入:  波特率时钟
--输　  出:  状态转移输出
--作　  者:  
--最后修改:            
--***********************************************************************/	
process(nReset , Clk)
begin
	if (nReset = '0')	then
		p_state		<=		IDLE;														--复位信号有效时，状态跳转到空闲
--		TxDone		<=		'0';
	elsif	(Clk'event and Clk = '1')	then										
--		TxDone		<=		iTxDone;							
		if (TxClk	=	'1')	then													--状态跳转，跳转时钟为波特率时钟
			p_state	<=		n_state;
		end if;
	end if;
end process;
--/**********************************************************************
--功能描述:  发送总状态机
--输　  入:  发送请求标志，延时信号
--输　  出:  启动发送命令，启动延时计数器命令，发送请求复位命令
--作　  者:  
--最后修改:            
--***********************************************************************/	
process(p_state,TxDataFrameQuest,TxFrameDelay,TxFrame,TxFIFOEmpty)
begin
	case p_state	is
		when	IDLE	=>																	--空闲状态				
			TxFrameDelayCounterEn	<=	'0';										--发送帧标志延时计数器使能信号清零
			TxRequestRst				<=	'0';										--发送请求复位信号清零
			iTxStart						<=	'0';										--发送命令清零
			if	(TxDataFrameQuest	=	'1')	then									--数据发送请求有效情况下，状态跳转到TxDataFrameBufSts
				n_state					<=	TxDataFrameBufSts;
			else
				n_state					<=	IDLE;
			end if;
		when	TxDataFrameBufSts	=>				
			TxFrameDelayCounterEn	<=	'0';                             --发送帧标志延时计数器使能信号清零
			TxRequestRst				<=	'0';                             --发送请求复位信号清零
			iTxStart						<=	'1';	                           --发送数据命令有效
			n_state						<=	TxDataFrameSts;						--跳转到TxDataFrameSts
		when	TxDataFrameSts	=>
			TxFrameDelayCounterEn	<=	TxFIFOEmpty and (not TXFrame);	--当数据发送完成后计时开始
			TxRequestRst				<=	'0';
			iTxStart						<=	'0';
			if	(TxFrameDelay	=	'1')	then										--数据发送完成后跳转到WaitResponseSts
				n_state					<=	BufSts;
			else	
				n_state					<=	TxDataFrameSts;
			end if;
		when	BufSts	=>																--重发状态				
			TxFrameDelayCounterEn	<=	'0';                             --发送帧标志延时计数器使能信号清零
			TxRequestRst				<=	'1';                             --发送请求复位信号清零
			iTxStart						<=	'0';	                           --发送命令清零
			n_state						<=	IDLE;										--状态跳转到RepeatTxSts
		when others	=>	null;
	end case;
end process;

--/**********************************************************************
--功能描述:  发送帧延时计数器
--输　  入:  波特率时钟，启动延时计数器命令
--输　  出:  延时信号
--作　  者:  
--最后修改:            
--***********************************************************************/	       
process(nReset , Clk)
variable	Counter	:	integer	range 0 to 15;
begin
	if (nReset = '0')	then
		Counter							:=	0;
		TxFrameDelay					<=	'0';
	elsif	(Clk'event and Clk = '1')	then
		if (TxClk	=	'1')	then
			if (TxFrameDelayCounterEn	=	'0')	then
				Counter					:=	0;
				TxFrameDelay			<=	'0';
			elsif	(Counter	=	9)	then
				Counter					:=	0;
				TxFrameDelay			<=	'1';
			else
				Counter					:=	Counter + 1;
				TxFrameDelay			<=	'0';
			end if;
		end if;
	end if;
end process;

--/**********************************************************************
--功能描述:  发送数据请求信号处理
--输　  入:  发送请求复位信号，发送命令，发送缓存空标志，发送请求信号
--输　  出:  发送请求允许信号
--作　  者:  
--最后修改:            
--***********************************************************************/	  
process(nReset , Clk)
begin
	if (nReset = '0')	then
		TxDataFrameQuest				<=	'0';
	elsif	(Clk'event and Clk = '1')	then
		if (TxRequestRst	=	'1')	then
			TxDataFrameQuest			<=	'0';
		elsif	(iTxCmd =	'1' and TxFIFOEmpty = '0' and TxDataFrameQuest = '0')	then
			TxDataFrameQuest			<=	'1';
		end if;
	end if;
end process;

--/**********************************************************************
--功能描述:  发送数据请求允许信号处理
--输　  入:  启动发送命令，发送命令，发送缓存空标志，发送请求信号
--输　  出:  发送请求允许信号
--作　  者:  
--最后修改:            
--***********************************************************************/	 
--process(nReset , Clk)
--begin
--	if (nReset = '0')	then
--		TxDataFrameQuest_Approved		<=	'0';
--	elsif	(Clk'event and Clk = '1')	then
--		if (iTxStart	=	'1')	then
--			TxDataFrameQuest_Approved	<=	'0';
--		elsif	(TxCmd =	'1' and TxFIFOEmpty = '0' and TxDataFrameQuest = '0')	then
--			TxDataFrameQuest_Approved	<=	'1';
--		end if;
--	end if;
--end process;


end rtl;

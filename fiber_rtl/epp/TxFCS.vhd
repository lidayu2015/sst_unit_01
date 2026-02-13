--/*======================================================*/
--/*           Copyright(c)           */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: TxFcs.vhd                           		 */
--/* Description: Transimtter data Control file    	 	 */
--/* Author:   				                            */
--/* Date:                                       */
--/*======================================================*/
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

use work.EPP_PACK.all;

ENTITY TxFcs IS                                
  PORT (
    Clk      		: IN  STD_LOGIC;                
    nReset     	: IN  STD_LOGIC; 
    TXCLK  			: IN  STD_LOGIC;   											--波特率时钟   
    TxDataAvail 	: IN  STD_LOGIC;                                   --发送数据有效标志， from TxBuff
    TXSTART     	: OUT STD_LOGIC;                                   --发送帧标志请求， to ARQ
	 TXFrame			: OUT STD_LOGIC;                                   --开始发送信号，to TXCON
    TSREMPTY    	: IN  STD_LOGIC;                                   --发送控制器数据发送完毕标志，from TXCON
    TXFIFOread  	: OUT STD_LOGIC;                                   --发送FIFO读信号，to TxBuff
    TSR         	: OUT STD_LOGIC_VECTOR(BYTE_WIDTH - 1 DOWNTO 0);   --发送数据， to TXCON
    TXFIFOQ  		: IN  STD_LOGIC_VECTOR(BYTE_WIDTH - 1 DOWNTO 0));  --发送数据， from TxBuff               
END ENTITY;


ARCHITECTURE RTL OF TxFcs IS
type state_type is (IDLE,TXEN, READ,TXRUN, DELAY1,DELAY2,TXEND,TXCRC1,TXCRC2,TXWait1,TXWait2,TXWait3,TXWait4);
signal State 		: state_type;
signal FCS_reg 	: STD_LOGIC_VECTOR(BYTE_WIDTH - 1 DOWNTO 0);
signal Timing		: std_logic;
signal CounternRst: std_logic;
signal init       : std_logic;
signal d_valid		: std_logic;

BEGIN

--/**********************************************************************
--功能描述:  发送数据控制模块
--输　  入:  数据有效标志，并串转换完成标志
--输　  出:  待并串转换数据输出，并串转换启动命令，发送数据缓存读信号，发送帧有效信号
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (CLK, nReset)
begin
    if (nReset = '0') then
        State    		<= IDLE;
        TSR    		<= (others => '0');
        TXStart    	<= '0';
        TXFIFORead 	<= '0';
        TXFrame	   <= '0';
        CounternRst 	<= '0';
    elsif (CLK'event and CLK = '1') then
        TXStart    	<= '0';													--开始发送信号无效
        TXFIFORead 	<= '0';													--发送FIFO读信号无效
        CounternRst 	<= '0';													--发送计数器复位无效
        case State is														
            when IDLE       =>  												--空闲状态
				if TXCLK='1' then	
					if (TxDataAvail = '1') then								--如果发送数据有效，则跳转到READ
							State <= READ;
						else
							State <= IDLE;
						end if;
					end if;
					TXFrame	   <= '0';											--发送帧标志信号无效
            when READ		=>  												--读状态
					State <= TXEN;													--状态跳转到TXEN
               TXFIFORead <= '1';  											--读FIFO信号有效
            when TXEN       => 												--发送开始状态
					State <= DELAY1;												--跳转到DELAY1
            when DELAY1		=>  												--缓冲状态
					TXStart 	 <= '1';												--开始发送信号有效
					TXFrame<= '1';												--帧标志发送信号有效
					State <= DELAY2;												--状态跳转到DELAY2
            when DELAY2		=>  												--缓冲状态
					TXStart 	<= '1';												--开始发送信号有效
					TXFrame<= '1';                                    --帧标志发送信号有
					State <= TXRUN;                                    --状态跳转到TXRUN
					TSR <= TXFIFOQ;												--并行数据送给TXCON模块
            when TXRUN      =>  												--发送状态
				if (TSREMPTY = '1') then     									--如果发送单字完成，则跳转到TXEND
                State <= TXEND;
            else
                State <= TXRUN;												--如果发送未完成，继续发送
            end if;
            TXStart   <= '1';													--开始发送信号有效
            when TXEND      =>  
				if (TxDataAvail = '1') then									--如果发送数据有效，则跳转到READ继续读取数据
					State <= READ;
				else
					State <= TXCRC2;												--如果全部数据发送完毕，则跳转到TXCRC1，发送CRC数据
				end if;
--            when TXCRC1		=>													--CRC数据发送
--					TSR <= x"00" & FCS_reg(15 downto 8);					--发送CRC数据
--					TXStart <= '1';												--开始发送信号有效
--					State <= TXWait1;												--状态跳转到TXWait1
--            when TXWait1    =>  												--缓冲状态
--					if (TSREMPTY = '1') then    								--如果CRC发送完成则跳转到TXWait3
--						State <= TXWait3;
--					else
--						State <= TXWait1;
--					end if;
--					TXStart   <= '1';
--            when TXWait3    =>  												--发送第二个CRC数据
--					State <= TXCRC2;						
            when TXCRC2		=>													
					TSR <= FCS_reg;												--发送CRC数据
					TXStart <= '1';                                    --开始发送信号有效
					State <= TXWait2;                                  --状态跳转到TXWait2
            when TXWait2    =>  	
					if (TSREMPTY = '1') then     								--如果CRC发送完成则跳转到TXWait4
                   State <= TXWait4;
               else
                   State <= TXWait2;
               end if;
               TXStart   <= '1';
            when TXWait4    =>  												--缓冲状态
				CounternRst <= '1'; 											--完成发送后计数器复位
					if Timing = '1' then										--如果延时完成，状态反馈IDLE
						State <= IDLE;	
						TXFrame	   <= '0';
					end if;
            when others     =>  
					State <= IDLE;
        end case;
    end if;
end process;


CRC: crc16_32
	port map
	(
   crc				=> FCS_reg,
   d					=> TXFIFOQ,
   calc				=> '1',
   init				=> init,
   d_valid			=> d_valid,
   clk				=> clk,
   reset				=> init
   );

--/**********************************************************************
--功能描述:  校验模块
--输　  入:  待发送的数据
--输　  出:  校验数据
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (nReset,Clk)
begin
if (nReset = '0') then
	init  <= '1';
	d_valid	<= '0';
elsif clk'event and clk = '1' then
	if State = TXWait4 then
	   init  <= '1';
		d_valid	<= '0';
	elsif State = DELAY1 then
		init  <= '0';
		d_valid	<= '1';
	else
		d_valid  <= '0';
	end if;

end if;
end process;

--/**********************************************************************
--功能描述:  延时模块
--输　  入:  计数器复位信号
--输　  出:  延时信号
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (nReset,Clk)
VARIABLE cnt	 : integer range 0 to 9;
begin
if (nReset = '0') then
    cnt      := 0;
    Timing <= '0' ;
elsif clk'event and clk = '1' then
	if TXCLK = '1' then
		if CounternRst = '0' then
		   Timing <= '0' ;
			cnt      := 0;
		elsif cnt = 9 then
			Timing <= '1' ;
		else
			cnt :=cnt + 1;
		end if;
	end if;
end if;
end process;
	
END RTL;

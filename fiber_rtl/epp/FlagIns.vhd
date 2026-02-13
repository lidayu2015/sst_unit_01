--/*======================================================*/
--/*           Copyright(c)          */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: FlagIns.vhd                           		 */
--/* Description: Transimtter data Flag head insert file  */
--/* Author:   				                            */
--/* Date:                                       */
--/*======================================================*/
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

use work.EPP_PACK.all;

entity FlagIns is
  port (
    clk        		: in  std_logic;  
    TXCLK 				: in  std_logic;     						--波特率时钟
    nReset     		: in  std_logic;                      
    oTxD       		: out std_logic;                       --对外发送信号，to  top
    iTxD       		: in  std_logic;                       --对内接收发送信号，from TXCON
    FrameValid     	: in  std_logic);								--帧标志插入信号，
end entity;

architecture rtl of FlagIns is

begin  

--/**********************************************************************
--功能描述:  帧头插入模块
--输　  入:  帧发送有效信号，波特率时钟
--输　  出:  插入帧头数据
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (clk, nReset)
variable transmit_reg : std_logic_vector(10 downto 0); 
variable state        : std_logic;                   
begin 
  if nReset = '0' then   
    transmit_reg := (others => '1');
    state        := '0';
    oTxD           <= '1';
  elsif clk'event and clk = '1' then
    if TXCLK = '1' then
      case state is
        when '0' =>																	
          transmit_reg:= transmit_reg(9 downto 0) & '1';			--空闲时，插入全部为‘1’
          if FrameValid = '1'  then										--插入帧有效时插入10个‘0’，
            state        := '1';
            transmit_reg := "00000000001";
          end if;
        when '1' =>
          transmit_reg:=  transmit_reg(9 downto 0) & iTxD;		--帧插入后，发送有效的数据
          if FrameValid = '0' then
            transmit_reg := "11111111111"; --插入10个‘1’
            state        := '0';
          end if;
        when others => null; -- never reached
      end case;
  end if; 
 end if;
  oTxD <= transmit_reg(10); 
end process;

end rtl;

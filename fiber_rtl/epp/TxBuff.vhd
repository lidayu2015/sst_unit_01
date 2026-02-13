--/*======================================================*/
--/*           Copyright(c)           */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: TxBuff.vhd                           		 */
--/* Description: Transimtter data buffer file    			 */
--/* Author:   				                            */
--/* Date:                                       */
--/*======================================================*/
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;
use work.EPP_pack.all;

entity TxBuff is
  generic (
    WIDTH : integer := 4);         
  port (
    Clk        	  	: in  std_logic; 
	 Data_CLK			: in 	std_logic;
    nReset        	: in  std_logic; 
    read          	: in  std_logic;                                         --发送FIFO读信号，from TxFcs
    write         	: in  std_logic;                                         --发送FIFo写信号，from  top 
    Dout 		  		: out std_logic_vector(BYTE_WIDTH - 1 downto 0);         --发送数据， to TxFcs
    Din  		  		: in  std_logic_vector(2*BYTE_WIDTH - 1 downto 0);       --发送数据， from top
    TxEnable      	: in  std_logic;                                         --开始发送信号，from ARQ
	 TxDataAvail   	: out std_logic;                                         --发送FIFO状态，to top
    Empty         	: out std_logic);                                        --发送FIFo空标志， to top 
end entity;
architecture rtl of TxBuff is

constant FIFO_DEPTH 	: std_logic_vector(WIDTH-1 downto 0) := (others => '1');	--发送FIFO深度
type states_typ is (IDLE_typ, WRITE_typ,READ_typ,Stop_typ);  						--发送FIFO状态
signal state 			: states_typ;
--signal FrameLength  	: std_logic_vector(TXFIFODEPTH - 1 downto 0) := (others => '1');	--发送FIFO数据长度
signal Write_Pointer :std_logic_vector(TXFIFODEPTH - 2 downto 0);					--发送FIFO读写指针
signal Read_Pointer_Reset:std_logic;														--发送FIFO读写指针复位信号
signal iEmpty :std_logic;																--发送FIFO写信号与空状态信号
--signal iwrite 			: std_logic_vector(1 downto 0);
--type RAM is array (integer range <>) of std_logic_vector(15 downto 0);			--FIFO存储单元
--signal data : RAM(0 to (2** WIDTH-1) ); 													--FIFO存储单元	

begin

--/**********************************************************************
--功能描述:  发送数据缓存模块
--输　  入:  模块时钟，复位，输入数据，读信号，写信号
--输　  出:  输出数据，缓存空标志，缓存使用深度
--作　  者:  
--最后修改:            
--***********************************************************************/
--U9: FIFO PORT map	(
--		aclr					=> Read_Pointer_Reset,
--		clock					=> CLK,
--		data					=> Din,
--		rdreq					=> read,
--		wrreq					=> write,
--		empty					=> iEmpty,
--		q		   			=> Dout,
--		usedw					=> Write_Pointer
--	);	
	
U10:Tx_FIFO_Manthester PORT map (
		aclr					=>	Read_Pointer_Reset,
		data			      =>	Din,
		rdclk			      => CLK,
		rdreq			      =>	read,
		wrclk			      => Data_CLK,
		wrreq			      =>	write,
		q				      =>	Dout,
		rdempty		      =>	iEmpty
--		rdusedw				=>
--		wrempty				=>	iEmpty,
--		wrusedw				=> Write_Pointer
		);
	

--/**********************************************************************
--功能描述:  发送数据缓存控制状态模块
--输　  入:  写信号，发送启动命令，缓存空标志
--输　  出:  数据有效标志，发送数据缓存复位信号，
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (CLK, nReset)
begin
 if (nReset = '0') then
	TxDataAvail 						<= '0';
	Read_Pointer_Reset				<= '1';
	state   <= IDLE_typ;
 elsif (CLK'event and CLK = '1') then
		case state is
			when IDLE_typ =>																		--空闲状态
				TxDataAvail 			<= '0';													--发送数据无效
				Read_Pointer_Reset	<= '0';													--发送FIFO读指针复位无效
				if iEmpty = '0' then																--如果写FIFO信号有效，则跳转到WRITE_typ
					state   				<= WRITE_typ;
				else														
					state   				<= IDLE_typ;
				end if;
			when WRITE_typ=>																		--写FIFO状态
				TxDataAvail 			<= '0';													--发送数据无效
				Read_Pointer_Reset	<= '0';                                      --发送FIFO读指针复位无效
				if (TxEnable = '1') then                                          --如果发送信号有效，则跳转到READ_typ
					state     			<= READ_typ;
				end if;
			when READ_typ =>																		--读FIFO状态
				Read_Pointer_Reset	<= '0';                                      --发送FIFO写指针复位无效
				if iEmpty = '1' then                                					--如果发送数据长度等于读指针，则状态跳转到Stop_typ
					state   				<= Stop_typ;
					TxDataAvail 			<= '0';                                      --发送FIFO读指针复位无效
				else
					state   				<= READ_typ;
					TxDataAvail 			<= '1';                                      --发送FIFO读指针复位无效
				end if;
			when Stop_typ =>																		--停止状态
				TxDataAvail 			<= '0';													--发送数据无效
				Read_Pointer_Reset	<= '1';                                      --发送FIFO读指针复位
				state   					<= IDLE_typ;											--状态跳转到空闲状态
			when others =>null;
		end case;
end if;
end process;

--/******************************************************************/
Empty	 		<= iEmpty;																			--FIFO空状态

end rtl;

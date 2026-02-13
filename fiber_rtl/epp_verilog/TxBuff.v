// File TxBuff.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
// vhd2vl settings:
//  * Verilog Module Declaration Style: 2001

// vhd2vl is Free (libre) Software:
//   Copyright (C) 2001-2023 Vincenzo Liguori - Ocean Logic Pty Ltd
//     http://www.ocean-logic.com
//   Modifications Copyright (C) 2006 Mark Gonzales - PMC Sierra Inc
//   Modifications (C) 2010 Shankar Giri
//   Modifications Copyright (C) 2002-2023 Larry Doolittle
//     http://doolittle.icarus.com/~larry/vhd2vl/
//   Modifications (C) 2017 Rodrigo A. Melo
//
//   vhd2vl comes with ABSOLUTELY NO WARRANTY.  Always check the resulting
//   Verilog for correctness, ideally with a formal verification tool.
//
//   You are welcome to redistribute vhd2vl under certain conditions.
//   See the license (GPLv2) file included with the source for details.

// The result of translation follows.  Its copyright status should be
// considered unchanged from the original VHDL.

///*======================================================*/
///*           Copyright(c)           */
///*                 ALL RIGHTS RESERVED                  */
///* Product: COMMON CONTROL                              */
///* Filename: TxBuff.vhd                           		 */
///* Description: Transimtter data buffer file    			 */
///* Author:   				                            */
///* Date:                                       */
///*======================================================*/
// no timescale needed
`include "epp_define.vh"
module TxBuff(
input wire CLK,
input wire Data_CLK,
input wire nReset,
input wire read,
input wire write,
output wire [BYTE_WIDTH - 1:0] Dout,
input wire [2 * BYTE_WIDTH - 1:0] Din,
input wire TxEnable,
output reg TxDataAvail,
output wire EMPTY
);

//parameter [31:0] WIDTH=4;
//发送FIFO读信号，from TxFcs
//发送FIFo写信号，from  top 
//发送数据， to TxFcs
//发送数据， from top
//开始发送信号，from ARQ
//发送FIFO状态，to top


//发送FIFo空标志， to top 

parameter [1:0]
  IDLE_typ = 0,
  WRITE_typ = 1,
  READ_typ = 2,
  Stop_typ = 3;
  //发送FIFO状态
reg [1:0] state;  //signal FrameLength  	: std_logic_vector(TXFIFODEPTH - 1 downto 0) := (others => '1');	--发送FIFO数据长度
//wire [TXFIFODEPTH - 2:0] Write_Pointer;  //发送FIFO读写指针
reg Read_Pointer_Reset;  //发送FIFO读写指针复位信号
wire iEmpty;  //发送FIFO写信号与空状态信号
//signal iwrite 			: std_logic_vector(1 downto 0);
//type RAM is array (integer range <>) of std_logic_vector(15 downto 0);			--FIFO存储单元
//signal data : RAM(0 to (2** WIDTH-1) ); 													--FIFO存储单元	

  ///**********************************************************************
  //功能描述:  发送数据缓存模块
  //输　  入:  模块时钟，复位，输入数据，读信号，写信号
  //输　  出:  输出数据，缓存空标志，缓存使用深度
  //作　  者:  
  //最后修改:            
  //***********************************************************************/
 wire [5 - 1:0] RDFIFOUsed;
 wire [4 - 1:0] WRFIFOUsed;
 wire wrempty;
 //in 32 out 16
 TX_FIFO_EPP U10(
    .aclr(CountRst),
    .data(Din),
    .rdclk(CLK),
    .rdreq(read),
    .wrclk(Data_CLK),
    .wrreq(write),
    .q(Dout),
    .rdempty(iEmpty),
    .rdusedw(RDFIFOUsed),
    .wrempty(wrempty),
    .wrusedw(WRFIFOUsed)
 );
    //	   wrempty				=>

  ///**********************************************************************
  //功能描述:  发送数据缓存控制状态模块
  //输　  入:  写信号，发送启动命令，缓存空标志
  //输　  出:  数据有效标志，发送数据缓存复位信号，
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(posedge CLK or negedge nReset) begin
    if((nReset == 1'b0)) begin
      TxDataAvail <= 1'b0;
      Read_Pointer_Reset <= 1'b1;
      state <= IDLE_typ;
    end else begin
      case(state)
      IDLE_typ : begin
        //空闲状态
        TxDataAvail <= 1'b0;
        //发送数据无效
        Read_Pointer_Reset <= 1'b0;
        //发送FIFO读指针复位无效
        if(iEmpty == 1'b0) begin
          //如果写FIFO信号有效，则跳转到WRITE_typ
          state <= WRITE_typ;
        end
        else begin
          state <= IDLE_typ;
        end
      end
      WRITE_typ : begin
        //写FIFO状态
        TxDataAvail <= 1'b0;
        //发送数据无效
        Read_Pointer_Reset <= 1'b0;
        //发送FIFO读指针复位无效
        if((TxEnable == 1'b1)) begin
          //如果发送信号有效，则跳转到READ_typ
          state <= READ_typ;
        end
      end
      READ_typ : begin
        //读FIFO状态
        Read_Pointer_Reset <= 1'b0;
        //发送FIFO写指针复位无效
        if(iEmpty == 1'b1) begin
          //如果发送数据长度等于读指针，则状态跳转到Stop_typ
          state <= Stop_typ;
          TxDataAvail <= 1'b0;
          //发送FIFO读指针复位无效
        end
        else begin
          state <= READ_typ;
          TxDataAvail <= 1'b1;
          //发送FIFO读指针复位无效
        end
      end
      Stop_typ : begin
        //停止状态
        TxDataAvail <= 1'b0;
        //发送数据无效
        Read_Pointer_Reset <= 1'b1;
        //发送FIFO读指针复位
        state <= IDLE_typ;
        //状态跳转到空闲状态
      end
      default : begin
      end
      endcase
    end
  end

  ///******************************************************************/
  assign EMPTY = iEmpty;
    //FIFO空状态

endmodule

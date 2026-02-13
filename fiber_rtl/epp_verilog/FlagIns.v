// File FlagIns.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///*           Copyright(c)          */
///*                 ALL RIGHTS RESERVED                  */
///* Product: COMMON CONTROL                              */
///* Filename: FlagIns.vhd                           		 */
///* Description: Transimtter data Flag head insert   10bit 0*/
///* Author:   				                            */
///* Date:                                       */
///*======================================================*/
// no timescale needed
  ///**********************************************************************
  //功能描述:  帧头插入模块
  //输　  入:  帧发送有效信号，波特率时钟
  //输　  出:  插入帧头数据
  //作　  者:  
  //最后修改:            
  //***********************************************************************/
`include "epp_define.vh"
module FlagIns(
input wire CLK,
input wire TXCLK,
input wire nReset,
output reg oTxD,
input wire iTxD,
input wire FrameValid
);

//波特率时钟
//对外发送信号，to  top
//对内接收发送信号，from TXCON
//帧标志插入信号，

reg [10:0] transmit_reg;
reg state;	
always @(posedge CLK or negedge nReset) begin 
    if(nReset == 1'b0) begin
      transmit_reg = {11{1'b1}};
      state = 1'b0;
      oTxD <= 1'b1;
    end else begin
      oTxD <= transmit_reg[10];
      if(TXCLK == 1'b1) begin
        case(state)
        1'b0 : begin
          transmit_reg = {transmit_reg[9:0],1'b1};
          //空闲时，插入全部为‘1’
          if(FrameValid == 1'b1) begin
            //插入帧有效时插入10个‘0’，
            state = 1'b1;
            transmit_reg = 11'b00000000001;
          end
        end
        1'b1 : begin //end insert 10 bit "1"
          transmit_reg = {transmit_reg[9:0],iTxD};
          //帧插入后，发送有效的数据
          if(FrameValid == 1'b0) begin
            transmit_reg = 11'b11111111111;
            state = 1'b0;
          end
        end
        default : begin
        end
        endcase
      end
    end
  end


endmodule

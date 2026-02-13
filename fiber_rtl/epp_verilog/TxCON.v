// File TxCON.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///* Filename: TXCON.vhd                           		 */
///* Description: Transimtter data serialize file    	 	 */
///* Author:   				                            */
///* Date:                                       */
///*======================================================*/
// no timescale needed
`include "epp_define.vh"
module TXCON(
input wire nReset,
input wire CLK,
input wire TXCLK,
input wire TXSTART,
input wire [BYTE_WIDTH - 1:0] TSR,
output wire TxD,
output wire TSREMPTY
);
parameter StopBit = 1;
parameter StartBit = 0;
reg iTxD;
reg iFinished;
localparam  IDLE = 0,
  START = 1,
  BIT0 = 2,
  BIT1 = 3,
  BIT2 = 4,
  BIT3 = 5,
  BIT4 = 6,
  BIT5 = 7,
  BIT6 = 8,
  BIT7 = 9,
  BIT8 = 10,
  BIT9 = 11,
  BIT10 = 12,
  BIT11 = 13,
  BIT12 = 14,
  BIT13 = 15,
  BIT14 = 16,
  BIT15 = 17,
  BITSTOP = 18,
  BITSTART = 19;

reg [4:0] CState; reg [4:0] NState;

  assign TxD = iTxD;
  assign TSREMPTY = iFinished;
  ///**********************************************************************
  //功能描述:  并串转换状态跳转模块
  //输　  入:  波特率时钟
  //输　  出:  跳转状态
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(negedge nReset or posedge CLK) begin
    if((nReset == 1'b0)) begin
       CState <= IDLE;
    end else begin
      if((TXCLK == 1'b1)) begin
        CState <= NState;
      end
    end
  end

  ///**********************************************************************
  //功能描述:  并串转换状态机模块
  //输　  入:  跳转状态
  //输　  出:  串行发送数据
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(CState or TXSTART or TSR) begin
    NState <= IDLE;
    iTxD <= 1'b1;
    case(CState)
    IDLE : begin
      if((TXSTART == 1'b1)) begin
        NState <= START;
      end
    end
    START : begin
      iTxD <= 1'b0;
      NState <= BIT0;
    end
    BIT0 : begin
      iTxD <= TSR[0];
      NState <= BIT1;
    end
    BIT1 : begin
      iTxD <= TSR[1];
      NState <= BIT2;
    end
    BIT2 : begin
      iTxD <= TSR[2];
      NState <= BIT3;
    end
    BIT3 : begin
      iTxD <= TSR[3];
      NState <= BIT4;
    end
    BIT4 : begin
      iTxD <= TSR[4];
      NState <= BIT5;
    end
    BIT5 : begin
      iTxD <= TSR[5];
      NState <= BIT6;
    end
    BIT6 : begin
      iTxD <= TSR[6];
      NState <= BIT7;
    end
    BIT7 : begin
      iTxD <= TSR[7];
      NState <= BITSTOP;
    end
    BITSTOP : begin
      iTxD <= StopBit;
      NState <= BITSTART;
    end
    BITSTART : begin
      iTxD <= StartBit;
      NState <= BIT8;
    end
    BIT8 : begin
      iTxD <= TSR[8];
      NState <= BIT9;
    end
    BIT9 : begin
      iTxD <= TSR[9];
      NState <= BIT10;
    end
    BIT10 : begin
      iTxD <= TSR[10];
      NState <= BIT11;
    end
    BIT11 : begin
      iTxD <= TSR[11];
      NState <= BIT12;
    end
    BIT12 : begin
      iTxD <= TSR[12];
      NState <= BIT13;
    end
    BIT13 : begin
      iTxD <= TSR[13];
      NState <= BIT14;
    end
    BIT14 : begin
      iTxD <= TSR[14];
      NState <= BIT15;
    end
    BIT15 : begin
      iTxD <= TSR[15];
      NState <= IDLE;
    end
    default : begin
    end
    endcase
  end

  ///**********************************************************************
  //功能描述:  并串转换完成标志输出模块
  //输　  入:  跳转状态
  //输　  出:  并串完成标志
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(posedge CLK or negedge nReset) begin : P1
    reg iLast;

    if((nReset == 1'b0)) begin
      iFinished <= 1'b0;
      iLast = 1'b0;
    end else begin
      iFinished <= 1'b0;
      if((iLast == 1'b0 && CState == IDLE)) begin
        iFinished <= 1'b1;
      end
      if((CState == IDLE)) begin
        iLast = 1'b1;
      end
      else begin
        iLast = 1'b0;
      end
    end
  end


endmodule

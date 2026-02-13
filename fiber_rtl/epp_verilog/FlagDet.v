// File FlagDet.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///* Filename: FlagDet.vhd                           		 */
///* Description: Transimtter data Flag head detect file  */
///* Author:   				                            */
///* Date:                                      */
///*======================================================*/
// no timescale needed
`include "epp_define.vh"
module FlagDet(
input wire CLK,
input wire nReset,
input wire SCLK,
input wire RxD,
output wire FlagDetect,
output wire Abort
);

// Flag detected

reg [7:0] ShiftReg = 1'b0;
reg [31:0] FlagSampleCnt = 0;
reg [31:0] AbortSampleCnt = 0;
wire iFlagDetect ;
wire iAbort ;

wire iRxD = ShiftReg[3];
  ///**********************************************************************
  //功能描述:  移位模块
  //输　  入:  串行数据，
  //输　  出:  移位寄存器结果
  //作　  者:  
  //最后修改:           
  //***********************************************************************/	
  always @(negedge nReset or posedge CLK) begin
    if(nReset == 1'b0) begin
      ShiftReg <= {8{1'b1}};
    end else begin
      ShiftReg <= {RxD,ShiftReg[7:1]};
    end
  end

  assign FlagDetect = iFlagDetect;
  assign Abort = iAbort;
  assign iFlagDetect = (FlagSampleCnt == 77 || FlagSampleCnt == 78) ? 1'b1 : 1'b0;
  assign iAbort = (AbortSampleCnt == 79 || AbortSampleCnt == 80) ? 1'b1 : 1'b0;
  ///**********************************************************************
  //功能描述:  帧头检测模块
  //输　  入:  接收到的串行数据，波特率时钟
  //输　  出:  计数器结果
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(negedge nReset or posedge CLK) begin
    if(nReset == 1'b0) begin
      FlagSampleCnt <= 0;
      AbortSampleCnt <= 0;
    end else begin
      if(SCLK == 1'b1) begin
        if(iRxD == StopBit) begin
          FlagSampleCnt <= 0;
        end
        else begin
          FlagSampleCnt <= FlagSampleCnt + 1;
        end
        if(iRxD == StartBit || AbortSampleCnt > 100) begin
          AbortSampleCnt <= 0;
        end
        else begin
          AbortSampleCnt <= AbortSampleCnt + 1;
        end
      end
    end
  end


endmodule

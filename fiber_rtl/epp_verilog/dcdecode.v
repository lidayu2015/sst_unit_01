// File dcdecode.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///*           Copyright(c)   ,    Co., Ltd.          */
///*                 ALL RIGHTS RESERVED                  */
///* Product: COMMON CONTROL                              */
///* Filename: dcdecode.vhd                         		 */
///* Description: Manthester code and decode file    		 */
///* Author:     				                            */
///* Date:    -6-19                                     */
///*======================================================*/
// no timescale needed

module dcdecode(
input wire clk,
input wire nReset,
input wire datain,
output wire dataout,
input wire datadein,
output wire datadeout
);




wire clk0; wire Clk_8Div; wire Clk_4Div;
wire [1:0] count;
wire dmcode;  ///**********************************************************************
//功能描述:  分频时钟模块
//输　  入:  模块时钟，复位信号
//输　  出:  分频时钟输出，0分频，8分频，4分频
//作　  者:    
//最后修改:    年6月19日          
//***********************************************************************/	

  clk_Div u1(
      .clk(clk),
    .nReset(nReset),
    .Clk_8Div(Clk_8Div),
    .Clk_4Div(Clk_4Div));

  dcode u3(
      .clk(clk),
    .Clk_8Div(Clk_8Div),
    .Clk_4Div(Clk_4Div),
    .nReset(nReset),
    .datain(datain),
    .dataout(dataout));

  ddecode u4(
      .clk0(clk),
    .Clk_8Div(Clk_8Div),
    .nReset(nReset),
    .datain(datadein),
    .dataout(datadeout));


endmodule

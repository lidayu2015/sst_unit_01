// File clk_Div.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///* Filename: EPP.vhd                           			 */
///* Description: Manthester code Clk Div  file				 */
///* Author:     				                            */
///* Date:    -6-19                                     */
///*======================================================*/
// no timescale needed

module clk_Div(
input wire clk,
input wire nReset,
output reg Clk_8Div,
output reg Clk_4Div
);




//signal a,b:integer:=0;

  ///**********************************************************************
  //功能描述:  分频时钟模块
  //输　  入:  模块时钟，复位信号
  //输　  出:  4分频时钟,8分频时钟
  //作　  者:    
  //最后修改:    年6月19日          
  //***********************************************************************/	
 reg [31:0] b;  
always @(posedge clk or negedge nReset) begin : P1
    if(nReset == 1'b0) begin
      Clk_4Div <= 1'b0;
      b = 0;
    end else begin
      if(b == 3) begin
        Clk_4Div <= 1'b1;
        Clk_8Div <=  ~Clk_8Div;
        b = 0;
      end
      else begin
        Clk_4Div <= 1'b0;
        b = b + 1;
      end
    end
  end

endmodule

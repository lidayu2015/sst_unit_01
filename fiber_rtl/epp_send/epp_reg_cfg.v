
//fiberEPP寄存器配置模块
//此模块只负责往外部发送，不更新数据
//send to module
module epp_reg_cfg (
    input clk,
    input nReset,
    
    input [7:0] p_addr,
   // input [31:0] rx_data,

    
    input tx_rd_en,
    output reg [31:0] tx_data,
    //input signal from module
    //input [15:0] pack_age_10,MinPulse_DAB_11,
    input wire[31:0] reg0,
    input wire[31:0] reg1,
    input wire[31:0] reg2,
    input wire[31:0] reg3,
    input wire[31:0] reg4,
    input wire[31:0] reg5,
    input wire[31:0] reg6,
    input wire[31:0] reg7,
    input wire[31:0] reg8

);

//每组8个32位
wire[31:0] reg9 = 32'd0;
wire[31:0] reg10 = 32'd0;
//read logic
always @( posedge clk or negedge nReset) begin
    if(!nReset)
        tx_data <= 0;
    else if(tx_rd_en) begin
        case(p_addr)
            8'h00: tx_data <= reg0;
            8'h01: tx_data <= reg1;
            8'h02: tx_data <= reg2;
            8'h03: tx_data <= reg3;
            8'h04: tx_data <= reg4;
            8'h05: tx_data <= reg5;
            8'h06: tx_data <= reg6;
            8'h07: tx_data <= reg7;
            8'h08: tx_data <= reg8;
            8'h09: tx_data <= reg9;
            8'h0A: tx_data <= reg10;
            default: tx_data <= 32'b0;
        endcase
    end else begin
        tx_data <= 32'b0;
    end
end
endmodule

//fiberEPP寄存器配置模块
//此模块只负责往外部发送，不更新数据
//send to module
module epp_rx_reg(
    input wire clk,
    input wire nReset,
    
    input wire[7:0] p_addr,  
    input wire rx_rd_en,
    input wire [31:0] rx_data,

    output wire[3:0] data_type,
    output wire[15:0] run_state,
    output reg[31:0] reg0,
    output reg[31:0] reg1,
    output reg[31:0] reg2,
    output reg[31:0] reg3,
    output reg[31:0] reg4,
    output reg[31:0] reg5,
    output reg[31:0] reg6,
    output reg[31:0] reg7,
    output reg[31:0] reg8

);
//每组8个32位
reg[31:0] reg9 ;
reg[31:0] reg10 ;
assign run_state = reg0[15:0];
assign data_type = reg0[2:0];
//read logic
always @(posedge clk or negedge nReset) begin
    if(!nReset) begin
        reg0 <= 32'd0;
        reg1 <= 32'd0;
        reg2 <= 32'd0;
        reg3 <= 32'd0;
        reg4 <= 32'd0;
        reg5 <= 32'd0;
        reg6 <= 32'd0;
        reg7 <= 32'd0;
        reg8 <= 32'd0;
        reg9 <= 32'd0;
        reg10 <= 32'd0;
    end else if(rx_rd_en) begin
        case(p_addr)
            8'h00:  reg0 <= rx_data;
            8'h01:  reg1 <= rx_data;
            8'h02:  reg2 <= rx_data;
            8'h03:  reg3 <= rx_data;
            8'h04:  reg4 <= rx_data;
            8'h05:  reg5 <= rx_data;
            8'h06:  reg6 <= rx_data;
            8'h07:  reg7 <= rx_data;
            8'h08:  reg8 <= rx_data;
            8'h09:  reg9 <= rx_data;
            8'h0A:  reg10 <= rx_data;
            default: ;
        endcase
    end 
end
endmodule
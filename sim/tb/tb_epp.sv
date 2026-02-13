//
//
// Company:        
// Engineer:       
// Create Date:    
// Module Name:     
// Project Name:   
// Target Devices: EP4CE6E22I7N
// Tool versions:  quartus 13.0sp1
// Description:    EPPTestBench
// Revision:       0.01 - File Created
// Additional Comments:
`timescale 1ns/1ns
interface EPP_if(input logic clk,input rst_n);
	logic[31:0] tx_buff;
	logic[31:0] rx_buff;
	logic TxFIFOWrite;
	logic TxCMD;
	logic TxDone;
	logic RXFIFORead;
	logic RXrdy;
	logic RXFIFOEmpty;
	logic RXErrorALL_H;
endinterface

module tb_epp;
reg clk;
reg rst_n;
logic clk_100MHz;
assign clk_100MHz = clk;
//模块
logic[1:0] TD;
logic[1:0] RD;
logic TxFIFOWrite_H;
logic TxCMD_H;
logic TxDone_H;
logic RxFIFORead_H;
logic RxFIFORead_L;
logic RXrdy_H;
logic RXrdy_L;
logic RxFIFOEmpty_H;
logic RxFIFOEmpty_L;
logic RxErrorAll_H;
logic RxErrorAll_L;
logic[31:0] tx_buff_H; 
logic[31:0] rx_buff_H; 
logic[31:0] rx_buff_L; 
//
/***************************通信模块*********************************************/
assign RD[0]=TD[1];
/**********************************与高压侧通讯EPP**************************************/	
EPP H_voltage(
				.CLK(clk_100MHz),					//input			系统输入时钟输出       
				.nReset(rst_n),						//input			系统复位输入
				.Data_CLK(clk_100MHz),				//input			采样时钟时钟
				.TxD(TD[0]),						//output		发送串行数据缓冲位
				.RxD(RD[0]),						//input			接收串行数据缓冲位
				.TxFIFOWrite(TxFIFOWrite_H),		//input			发送FIFO写信号，微分			                                                                  
				.TxCMD(TxCMD_H),					//input			发送数据命令
				.EPPTXBUF(tx_buff_H),				//input[31:0]	发送器buffer
				.TxDone(TxDone_H),					//output		发送FIFO数据入口                                                                     
				.RxFIFORead(RxFIFORead_H),			//input			接收FIFO读信号，微分接收FIFO复位命令		
				.EPPRXBUF(rx_buff_H),				//output[31:0]	接收FIFO数据入口
				.RXrdy(RXrdy_H),					//output		接收数据成功
				.RxFIFOEmpty(RxFIFOEmpty_H),		//output		接受fifo空标志位		
				.RxErrorAll(RxErrorAll_H)			//output		接收错误标志发送失败
					);
EPP model(
				.CLK(clk_100MHz),					//input			系统输入时钟输出       
				.nReset(rst_n),						//input			系统复位输入
				.Data_CLK(clk_100MHz),				//input			采样时钟时钟
				.TxD(TD[1]),						//output		发送串行数据缓冲位
				.RxD(RD[1]),						//input			接收串行数据缓冲位
				.TxFIFOWrite(TxFIFOWrite_H),		//input			发送FIFO写信号，微分			                                                                  
				.TxCMD(TxCMD_H),					//input			发送数据命令
				.EPPTXBUF(tx_buff_H),				//input[31:0]	发送器buffer
				.TxDone(TxDone_L),					//output		发送FIFO数据入口                                                                     
				.RxFIFORead(RxFIFORead_L&(~RxFIFOEmpty_L)),			//input			接收FIFO读信号，微分接收FIFO复位命令		
				.EPPRXBUF(rx_buff_L),				//output[31:0]	接收FIFO数据入口
				.RXrdy(RXrdy_L),					//output		接收数据成功
				.RxFIFOEmpty(RxFIFOEmpty_L),		//output		接受fifo空标志位		
				.RxErrorAll(RxErrorAll_L)			//output		接收错误标志发送失败
					);

localparam CLK_PERIOD = 10;
always #(CLK_PERIOD/2) clk=~clk;



parameter AXI_ADDR_WIDTH = 32;
parameter AXI_DATA_WIDTH = 16;

initial begin
    #1 rst_n<=1'bx;
	clk<=1'bx;
	TxFIFOWrite_H<=0;
	TxCMD_H<=0;
	RxFIFORead_H<=0;
	RxFIFORead_L<=0; 
    #(CLK_PERIOD*3) rst_n<=1;
    #(CLK_PERIOD*3) rst_n<=0;clk<=0;
    repeat(5) @(posedge clk);
    rst_n<=1;
    @(posedge clk);
    repeat(2) @(posedge clk);
	fork begin
		epp_write_frame_fix;
	//	epp_write_rand_frame;
		end
		begin
			epp_read;
		end

	join

end
initial begin
	    #0.031ms $finish;
end
task epp_write;
	input [AXI_ADDR_WIDTH-1:0] addr;
	input [AXI_DATA_WIDTH-1:0] data;
	
		@(posedge clk_100MHz)
		begin
			TxFIFOWrite_H <= 1; //写使能拉高
			tx_buff_H <= addr;				
		end

endtask		
	
task 	epp_cmd; //拉高CMD 3个时钟周期
begin
	@(posedge clk_100MHz);
	TxCMD_H <= 1;
	TxFIFOWrite_H <= 0;		
	repeat(3) @(posedge clk_100MHz);
		TxCMD_H <= 0;							
end
endtask

task epp_read; // RX rdy拉高后，读取数据直到FIFO读空//最后一个是空的
	wait (RXrdy_H);
	@(posedge clk_100MHz);
	RxFIFORead_H <=1;
	begin:read_while
		while(1)
		begin
			@(posedge clk_100MHz)
			if( RxFIFOEmpty_H == 1)
				begin
					RxFIFORead_H <= 1'b0;
					disable read_while; 	
				end
		end
	end
endtask

task epp_write_frame;
//产生随机数
		bit[31:0] data[4];
		//void'(std::randomize(data0)with{data>=0 && data0<=255});//
		//void'(std::randomize(data0)with{data>=0 && data0<=255});//
		foreach(data[i]) data[i]=$urandom_range(0,65535);
		repeat(2)begin
		epp_write(32'h12344321,0);
		epp_write(32'h56788765,0);
		epp_write(32'h9abccba9,0);
		epp_write(32'ha9cba9cb,0);
		end
		epp_cmd;
endtask
task epp_write_frame_fix;
//产生随机数
		bit[31:0] data[4];
		//void'(std::randomize(data0)with{data>=0 && data0<=255});//
		//void'(std::randomize(data0)with{data>=0 && data0<=255});//
		foreach(data[i]) data[i]=$urandom_range(0,65535);
		repeat(2)begin
		epp_write(32'h55aa55aa,0);
		epp_write(32'haa55aa55,0);
		epp_write(32'h55aa55aa,0);
		epp_write(32'haa55aa55,0);
		end
		epp_cmd;
endtask

task epp_write_rand_frame;
//产生随机数
		bit[31:0] data[4];
		//void'(std::randomize(data0)with{data>=0 && data0<=255});//
		//void'(std::randomize(data0)with{data>=0 && data0<=255});//
		//foreach(data[i]) data[i]=$urandom_range(0,65535);
		foreach(data[i]) data[i]=$urandom();
		repeat(2)begin
			foreach(data[i])
				epp_write(data[i],0);
		end
		epp_cmd;
endtask
endmodule

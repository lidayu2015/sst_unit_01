
`timescale 1ns/1ns
`include "D:/2026_01/23_uart_loopback/sim/script/base_test.sv"
interface chnl_intf;
    logic clk;
    logic rstn;
    logic [31:0] ch_data;
    logic        ch_valid;
    logic        ch_ready;
    clocking drv_ck @(posedge clk);
        default input #1ns output #1ns;
        output ch_data, ch_valid;
        input ch_ready;
    endclocking
    clocking mon_ck @(posedge clk);
        default input #1ns output #1ns;
        input ch_data, ch_valid, ch_ready;
    endclocking
endinterface

module epp_to_LL_tb;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import chnl_pkg::*;
  chnl_intf intf0();
    initial begin
      uvm_config_db#(virtual chnl_intf)::set(null, "uvm_test_top", "CHNL_VIF", intf0);
       // run_test("base_test");
        run_test("base_test");
    end
  // Parameters

  //Ports
  reg clk;
  reg nReset;

  wire epp_cmd;
  wire [31:0] cfg_data;
  wire cfg_rd_en;
  epp_to_LL  epp_to_LL_inst (
    .clk(clk),
    .nReset(nReset),
    .epp_cmd(epp_cmd),
    .cfg_data(cfg_data),
    .cfg_rd_en(cfg_rd_en)
  );
  wire[0:0] RD;
  wire[0:0] TX;
  assign RD[0] = TX[0];
  wire clk_100MHz;
  wire rst_n;
  assign clk_100MHz = clk;
  assign rst_n = nReset;
  wire TxFIFOWrite_H = cfg_rd_en;
  wire TxCMD_H = epp_cmd;
  wire [31:0] tx_buff_H = cfg_data;
  wire [31:0] rx_buff_H;
  wire TxDone_H;
  logic RxFIFORead_H;
  logic RxFIFOEmpty_H;
  logic RxErrorAll_H;
  wire RXrdy_H;
  EPP H_voltage(
				.CLK(clk_100MHz),					//input			系统输入时钟输出       
				.nReset(rst_n),						//input			系统复位输入
				.Data_CLK(clk_100MHz),				//input			采样时钟时钟
				.TxD(TX[0]),						//output		发送串行数据缓冲位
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

always #5  clk = ! clk ;
initial begin
	    #3ms $finish;
end
initial begin
   clk = 0;
   nReset = 1;
   RxFIFORead_H = 0;
   #10 nReset = 0;
   #10 nReset = 1;
end
initial begin
    forever begin
        epp_read;
    end
end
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
endmodule
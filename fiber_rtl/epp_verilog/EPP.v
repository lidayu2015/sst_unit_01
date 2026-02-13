// File EPP.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///* Filename: EPP.vhd                           			 */
///* Description: Communication Module Top layer file     */
///* Author:   				                            */
///* Date:                                       */
///*======================================================*/
// no timescale needed
`include "epp_define.vh"
module EPP(
input wire CLK,
input wire nReset,
input wire Data_CLK,
output wire TxD,
input wire RxD,
input wire TxFIFOWrite,
input wire TxCMD,
input wire [2 * BYTE_WIDTH - 1:0] EPPTXBUF,
output wire TxDone,
input wire RxFIFORead,
output wire [2 * BYTE_WIDTH - 1:0] EPPRXBUF,
output wire RXrdy,
output wire RxFIFOEmpty,
output wire RxErrorAll
);

//系统输入时钟输出        
//系统复位输入
//采样时钟时钟
//发送串行数据缓冲位
//接收串行数据缓冲位
//发送FIFO写信号，微分			                                                                  
//发送数据命令
//发送FIFO数据入口
//发送器空闲标志
//接收FIFO读信号，微分                                   --接收FIFO复位命令		
//接收FIFO数据入口
//接收数据成功
//接收FIFO空标志
//接收错误标志                                    --发送失败
///****************************************************************************/
//ARQ	signal
wire TxEnable;  //发送信号
wire [RXFIFODEPTH - 1:0] RxValidLength;  //接收数据长度
///****************************************************************************/
//Tx	signal
wire TXSTART;  //发送开始信号
wire TXFIFORead;  //发送FIFO读信号
wire [BYTE_WIDTH - 1:0] TSR;  //发送数据，单字
wire iTxFIFOWrite;  //发送FIFO写信号
wire [BYTE_WIDTH - 1:0] TXFIFOQ;  //重发次数
wire iTxFIFOEmpty;  //发送FIFO空标志
wire iTxD; 
wire dTxD;
wire iRxD;  //发送串行数据输出
wire FrameValid;  //数据帧有效标志
wire TxDataAvail;  //发送缓冲数据有效标志
wire TSREMPTY;  //发送控制器空闲标志
///****************************************************************************/
//Rx	 signal
wire RXSTART;  //接收开始信号	
reg RxFIFOWrite;  //接收FIFO写信号
wire iRxFIFOWrite;  //接收FIFO写信号缓冲
wire [BYTE_WIDTH - 1:0] RHR;  //接收数据，单字
wire EOF;  //接收帧结束信号
wire FlagDetect;  //帧头检测到标志	
wire Abort;  //接收端无数据信号
wire DRdy;  //单字接收完成标志
wire FErr;  //接收帧错误标志
wire RxERROR;  //接收数据错误标志
///****************************************************************************/
wire TXFrame;  //发送帧信号	
wire iFCSERR;  //CRC校验失败标志
wire TXDataQuest;  //发送数据请求
reg TXCLK;  //波特率时钟
wire iRxLengthERR;  //接收数据长度错误
//wire iFlagDetect;  //帧检测到标志缓冲位
wire FrameERR;
reg TxCMDbuf;

  ///**********************************************************************
  //功能描述:  发送数据模块启动控制模块
  //输　  入:  模块时钟，复位，波特率时钟，启动发送命令，发送缓存空，发送帧有效命令
  //输　  出:  启动并串转换命令，发送控制器空闲标志，发送请求标志
  //作　  者:  
  //最后修改:           
  //***********************************************************************/
  ARQ U0_ARQ(
    .CLK(CLK),
    .Data_CLK(Data_CLK),
    .nReset(nReset),
    .TXCLK(TXCLK),
    //波特率时钟
    .TxCMD(TxCMD),
    //发送命令，from top
    .TxFIFOEmpty(iTxFIFOEmpty),
    //发送FIFO空状态，from TxBuff
    .TXFrame(TXFrame),
    //发送帧头信号，from TXFrame
    .TxEnable(TxEnable),
    //发送开始信号，to TxBuff
    .TxDone(TxDone),
    //发送完成信号，to top
    .TXDataQuest(TXDataQuest));

  ///**************************************************************************************/
  assign iTxFIFOWrite = TxFIFOWrite & ( ~TXDataQuest);
  //放置正在发送时向发送缓存中写入数据
  ///**********************************************************************
  //功能描述:  发送数据缓存模块
  //输　  入:  模块时钟，复位，读缓存命令，写缓存命令，缓存输入数据，开始发送信号
  //输　  出:  缓存输出数据，发送数据有效标志，发送缓存空标志
  //作　  者:  
  //最后修改:            
  //***********************************************************************/
  TxBuff      U1_TxBuff(
    .CLK(CLK),
    .Data_CLK(Data_CLK),
    .nReset(nReset),
    .read(TXFIFORead),
    //发送FIFO读信号，from TxFcs
    .write(iTxFIFOWrite),
    //发送FIFo写信号，from  top 
    .Dout(TXFIFOQ),
    //发送数据， to TxFcs
    .Din(EPPTXBUF),
    //发送数据， from top
    .TxEnable(TxEnable),
    //开始发送信号，from ARQ
    .TxDataAvail(TxDataAvail),
    //发送FIFO数据有效标志，to TxFcs
    .EMPTY(iTxFIFOEmpty));

  //发送FIFo空标志， to top 
  ///**********************************************************************
  //功能描述:  发送数据控制模块
  //输　  入:  模块时钟，复位，波特率时钟，发送数据有效标志，发送帧有效标志，开始发送信号，待发送的并行数据，
  //输　  出:  发送字节完成标志，发送缓存读信号，处理后待发送的并行数据
  //作　  者:  
  //最后修改:            
  //***********************************************************************/
  TxFcs U2_TxFcs(
      .CLK(CLK),
    .nReset(nReset),
    .TXCLK(TXCLK),
    //波特率时钟
    .TxDataAvail(TxDataAvail),
    //发送数据有效标志， from TxBuff
    .TXFrame(TXFrame),
    //发送帧标志请求， to ARQ
    .TXSTART(TXSTART),
    //开始发送信号，to TXCON
    .TSREMPTY(TSREMPTY),
    //并串转换完成标志，from TXCON
    .TXFIFORead(TXFIFORead),
    //发送FIFO读信号，to TxBuff
    .TSR(TSR),
    //发送数据， to TXCON
    .TXFIFOQ(TXFIFOQ));

  //发送数据， from TxBuff               
  ///**********************************************************************
  //功能描述:  发送数据并串转换模块
  //输　  入:  模块时钟，复位，波特率时钟，启动转换命令，待发送的并行数据，
  //输　  出:  并串转换完成标志，串行数据输出
  //作　  者:  
  //最后修改:            
  //***********************************************************************/		
  TXCON U3_TXCON(
      .CLK(CLK),
    .nReset(nReset),
    .TXCLK(TXCLK),
    //波特率时钟
    .TSREMPTY(TSREMPTY),
    //发送控制器发送完毕标志， to TxFcs
    .TXSTART(TXSTART),
    //发送开始信号， from TxFcs
    .TxD(iTxD),
    //发送串行数据输出， to FlagINs
    .TSR(TSR));

  //并行数据输入， from TxFcs
  ///**********************************************************************
  //功能描述:  帧头插入模块
  //输　  入:  模块时钟，复位，波特率时钟，发送帧头有效标志，串行数据输入，
  //输　  出:  串行数据输出
  //作　  者:  
  //最后修改:            
  //***********************************************************************/				
  FlagIns U4_FlagIns(
      .CLK(CLK),
    .nReset(nReset),
    .TXCLK(TXCLK),
    //波特率时钟
    .oTxD(TxD),
    //对外发送信号，to  top
    .iTxD(iTxD),
    //对内接收发送信号，from TXCON
    .FrameValid(FrameValid));

  //帧标志插入信号， 
  assign FrameValid = TXFrame;
  //发送新数据可触发发送帧标志信号有效
  ///**********************************************************************
  //功能描述:  接收数据缓存模块
  //输　  入:  模块时钟，复位，接收错误标志，读接收缓存信号，写接收缓存信号，接收到的并行数据输入，
  //				接收完毕信号，接收完成后的有效数据长度
  //输　  出:  并行数据输出，接收数据成功标志
  //作　  者:  
  //最后修改:           
  //***********************************************************************/	
  assign RxERROR = iFCSERR | iRxLengthERR | FrameERR;
  //CRC校验错误与接收帧长度错误汇集为接收错误
  assign RxErrorAll = RxERROR;
  wire [2:0] FIFOST;
  wire [3:0] FrameLength;
  RxBuff U5_RxBUFF(
    .CLK(CLK),
    .nReset(nReset),
    .Data_CLK(Data_CLK),
    .RxERROR(RxERROR),
    //接收错误，from RXFCS			
    .read(RxFIFORead),
    //接收FIFO读信号，from top
    .write(RxFIFOWrite),
    //接收FIFO写信号，from RXFCS
    .Dout(EPPRXBUF),
    //接收FIFO数据，to top
    .Din(RHR),
    //接收FIFO数据，from RXFCS
    .Empty(RxFIFOEmpty),
    //		RXWP					=>'0',									--接收数据写保护命令，from top
    .EOF(EOF),
    .FIFOST(),
    .FrameLength(),
    //接收数据完成标志，form RXFCS
    .RXrdy(RXrdy));

  //接收数据成功标志，to top
  //		RxValidLength		=>RxValidLength						--接收数据长度，	from  RXFCS
  ///**********************************************************************
  //功能描述:  接收数据控制模块
  //输　  入:  模块时钟，复位，采样时钟，帧头检测到标志，串行总线空闲标志，字节接收完成标志，
  //				接收帧错误标志，接收完成后的并行数据
  //输　  出:  接收完成标志，启动接收命令，写接收缓存信号，接收数据校验错误，接收数据长度错误，
  //				接收数据有效长度
  //作　  者:  
  //最后修改:            
  //***********************************************************************/			
  wire RxBUSY;
    RXFCS U6_RXFCS(
    .CLK(CLK),
    .nReset(nReset),
    .SCLK(1'b1),
    //采样时钟									
    .FlagDetect(FlagDetect),
    //帧标志检测到信号 from  FlagDet
    .Abort(Abort),
    //接收串行总线上无数据标志，from FlagDet
    .DRdy(DRdy),
    //单字接收完成，from RXCON
    .FErr(FErr),
    //接收帧错误。from RXCON
    .RHR(RHR),
    //接收并行数据，from RXCON
    .EOF(EOF),
    //接收数据完成标志，to RxBuff									
    .RXSTART(RXSTART),
    //开始接收命令，to RXCON
    .write(iRxFIFOWrite),
    //接收FIFO写信号，to RxBuff
    .FCSERR(iFCSERR),
    //接收CRC校验错误标志，to RxBuff
    .RxLengthERR(iRxLengthERR),
    //接收帧错误标志，to RxBuff
    .FrameERR(FrameERR),
    .RxBUSY(RxBUSY) 
    );

  ///**********************************************************************
  //功能描述:  接收数据串并转换模块
  //输　  入:  模块时钟，复位，采样时钟，启动接收命令，串行数据输入，
  //输　  出:  字节接收完毕标志，接收帧错误标志，串并转换后的并行数据，
  //作　  者:  
  //最后修改:            
  //***********************************************************************/				
  RXCON U7_RXCON(
      .CLK(CLK),
    .SCLK(1'b1),
    .nReset(nReset),
    .RXSTART(RXSTART),
    //开始接收信号，from RXFCS  
    .RxD(RxD),
    //接收串行数据输入， from top
    .DRdy(DRdy),
    //接收单字完成标志， to RXFCS
    .FErr(FErr),
    //接收帧错误， to RXFCS
    .RHR(RHR));

  //接收并行数据，to RXFCS
  ///**********************************************************************
  //功能描述:  帧头检测模块
  //输　  入:  模块时钟，复位，采样时钟，串行数据输入，
  //输　  出:  帧头检测到标志，串行数据总线空闲标志
  //作　  者:  
  //最后修改:            
  //***********************************************************************/				
  FlagDet U8_FlagDet(
      .CLK(CLK),
    .nReset(nReset),
    .SCLK(1'b1),
    //采样时钟
    .RxD(RxD),
    //接收串行数据输入， from top
    .FlagDetect(FlagDetect),
    //检测到帧标志， to RXFCS
    .Abort(Abort));

  //检测到串行接收空闲， to RXFCS
  ///**********************************************************************
  //功能描述:  接收缓存写微分信号产生
  //输　  入:  写缓存信号
  //输　  出:  写缓存微分信号
  //作　  者:  
  //最后修改:            
  //***********************************************************************/
  reg [1:0] iRxFIFOWrite_SHF;
  always @(posedge CLK or negedge nReset) begin 
    if((nReset == 1'b0)) begin
      iRxFIFOWrite_SHF = {1{1'b0}};
      RxFIFOWrite <= 1'b0;
    end else begin
      iRxFIFOWrite_SHF = {iRxFIFOWrite_SHF[0],iRxFIFOWrite};
      RxFIFOWrite <= ( ~iRxFIFOWrite_SHF[1]) & iRxFIFOWrite_SHF[0];
    end
  end

  ///**********************************************************************
  //功能描述:  波特率时钟产生
  //输　  入:  模块时钟
  //输　  出:  波特率时钟
  //作　  者:  
  //最后修改:            
  //***********************************************************************/
  reg [3:0] iCounter;
  always @( posedge CLK or negedge nReset ) begin 

  // Counter for generating TXCLK
    if((nReset == 1'b0)) begin
      iCounter = 0;
      TXCLK <= 1'b0;
      TxCMDbuf <= 1'b0;
    end else begin
      TxCMDbuf <= TxCMD;
      TXCLK <= 1'b0;
      if((TxCMD == 1'b1 && TxCMDbuf == 1'b0)) begin
        iCounter = 0;
      end
      else if((iCounter == (8 - 1))) begin
        //每个位采样8次
        TXCLK <= 1'b1;
        iCounter = 0;
      end
      else begin
        iCounter = iCounter + 1;
      end
    end
  end


endmodule

// File DataProcess.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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

//use work.DataProcess_PACK.all;
// no timescale needed
`include "epp_define.vh"
module DataProcess(
input wire Clk,
input wire nReset,
input wire RxRdy,
input wire TxDone,
output reg TxCmd,
output reg [ADDR_WIDTH - 1:0] Addr_DRAM_W,
output wire ReadFIFO,
output reg WriteDRAM,
output wire ReadDRAM,
input wire TransmitDataRdy,
output wire [ADDR_WIDTH - 1:0] Addr_DRAM_R,
output reg WriteFIFO,
output reg ReceivedDone,
input wire TxBusy,
input wire Trig,
output wire TxEnableo
);

localparam   [1:0]
  R_IDLE_typ = 0,
  R_READ_typ_A = 1,
  R_READ_typ_B = 2,
  R_Stop_typ = 3;
 
reg [1:0] Readstate;
localparam [2:0]
  W_IDLE_typ = 0,
  W_WRITE_typ_A = 1,
  W_WRITE_typ_B = 2,
  W_Stop_typ = 3,
  W_WaitTxProcess = 4,
  W_WaitTxDone = 5;
  
reg [2:0] Writestate;
localparam [0:0] S_IDLE = 0,
                S_Start = 1;

reg state;
reg DRAMReset_W;
reg [ADDR_WIDTH - 1:0] iAddr_DRAM_W;
reg [ADDR_WIDTH - 1:0] iAddr_DRAM_W1;
reg [ADDR_WIDTH - 1:0] iAddr_DRAM_W2;
reg iWriteDRAM;
reg iWriteDRAM1;
wire iWriteDRAM2;
wire iWriteDRAM3;
reg DRAMReset_R;
reg [ADDR_WIDTH - 1:0] iAddr_DRAM_R;
reg iReadDRAM;
reg iWriteFIFO;
reg iWriteFIFO1;
reg iWriteFIFO2;
reg iTxCmd;
reg iTxCmd1;
reg iTxCmd2;
reg iReadFIFO;
reg TxEnable;

  assign TxEnableo = TxEnable;
  assign ReadFIFO = iReadFIFO;
  ///******************************Module Data Read************************/--
  reg [31:0] R_Cnt;
  always @(posedge Clk or negedge nReset) begin 
    if(nReset == 1'b0) begin
      iReadFIFO <= 1'b0;
      ReceivedDone <= 1'b0;
      DRAMReset_W <= 1'b0;
      iWriteDRAM <= 1'b0;
      Readstate <= R_IDLE_typ;
    end else begin
      WriteDRAM <= iWriteDRAM1;
      iWriteDRAM1 <= iWriteDRAM;
      case(Readstate)
      R_IDLE_typ : begin
        iReadFIFO <= 1'b0;
        ReceivedDone <= 1'b0;
        iWriteDRAM <= 1'b0;
        if(RxRdy == 1'b1) begin
          Readstate <= R_READ_typ_A;
          DRAMReset_W <= 1'b0;
        end
        else begin
          Readstate <= R_IDLE_typ;
          DRAMReset_W <= 1'b1;
        end
      end
      R_READ_typ_A : begin
        ReceivedDone <= 1'b0;
        DRAMReset_W <= 1'b0;
        if((iAddr_DRAM_W) == 2'b11) begin
          //63			--tiaozheng
          Readstate <= R_Stop_typ;
          iWriteDRAM <= 1'b0;
          iReadFIFO <= 1'b0;
        end
        else begin
          iReadFIFO <= 1'b1;
          Readstate <= R_READ_typ_B;
          iWriteDRAM <= 1'b1;
        end
      end
      R_Stop_typ : begin
        ReceivedDone <= 1'b1;
        DRAMReset_W <= 1'b0;
        iReadFIFO <= 1'b0;
        iWriteDRAM <= 1'b0;
        Readstate <= R_IDLE_typ;
      end
      default : begin
      end
      endcase
    end
  end

  ///********************Write DRAM ,Data From EPP FIFO************--
  always @(posedge Clk or negedge nReset) begin
    if(nReset == 1'b0) begin
      iAddr_DRAM_W <= {((ADDR_WIDTH - 1)-(0)+1){1'b0}};
      Addr_DRAM_W <= {((ADDR_WIDTH - 1)-(0)+1){1'b0}};
    end else begin
      Addr_DRAM_W <= iAddr_DRAM_W1;
      iAddr_DRAM_W1 <= iAddr_DRAM_W;
      iAddr_DRAM_W2 <= iAddr_DRAM_W;
      if(DRAMReset_W == 1'b1) begin
        iAddr_DRAM_W <= {((ADDR_WIDTH - 1)-(0)+1){1'b0}};
      end
      else if(iWriteDRAM == 1'b1) begin
        iAddr_DRAM_W <= iAddr_DRAM_W + 1'b1;
      end
    end
  end

  assign ReadDRAM = iReadDRAM;
  ///******************************Module Data Write************************/--
  always @(posedge Clk or negedge nReset) begin
    if(nReset == 1'b0) begin
      WriteFIFO <= 1'b0;
      iWriteFIFO <= 1'b0;
      iWriteFIFO1 <= 1'b0;
      iWriteFIFO2 <= 1'b0;
      DRAMReset_R <= 1'b0;
      iReadDRAM <= 1'b0;
      TxCmd <= 1'b0;
      iTxCmd <= 1'b0;
      iTxCmd1 <= 1'b0;
      iTxCmd2 <= 1'b0;
      Writestate <= W_IDLE_typ;
    end else begin
      WriteFIFO <= iWriteFIFO;
      //	iWriteFIFO1	<=	iWriteFIFO2;
      //	iWriteFIFO2	<=	iWriteFIFO;
      TxCmd <= iTxCmd;
      iTxCmd1 <= iTxCmd2;
      iTxCmd2 <= iTxCmd;
      case(Writestate)
      W_IDLE_typ : begin
        iWriteFIFO <= 1'b0;
        iReadDRAM <= 1'b0;
        iTxCmd <= 1'b0;
        if(TransmitDataRdy == 1'b1 && TxDone == 1'b1 && TxEnable == 1'b1) begin
          Writestate <= W_WRITE_typ_A;
          DRAMReset_R <= 1'b1;
        end
        else begin
          Writestate <= W_IDLE_typ;
          DRAMReset_R <= 1'b1;
        end
      end
      W_WRITE_typ_A : begin
        iTxCmd <= 1'b0;
        DRAMReset_R <= 1'b0;
        if((iAddr_DRAM_R) == 2'b11) begin
          Writestate <= W_Stop_typ;
          iReadDRAM <= 1'b0;
          iWriteFIFO <= 1'b0;
        end
        else begin
          iWriteFIFO <= 1'b1;
          Writestate <= W_WRITE_typ_B;
          iReadDRAM <= 1'b1;
        end
      end
      W_Stop_typ : begin
        if(TxDone == 1'b1 && TxBusy == 1'b0) begin
          iTxCmd <= 1'b1;
          Writestate <= W_WaitTxProcess;
        end
        else begin
          Writestate <= W_Stop_typ;
          iTxCmd <= 1'b0;
        end
        iWriteFIFO <= 1'b0;
        iReadDRAM <= 1'b0;
        DRAMReset_R <= 1'b0;
      end
      W_WaitTxProcess : begin
        if(TxDone == 1'b0) begin
          Writestate <= W_WaitTxDone;
        end
        else begin
          Writestate <= W_WaitTxProcess;
        end
        iWriteFIFO <= 1'b0;
        iReadDRAM <= 1'b0;
        DRAMReset_R <= 1'b0;
        iTxCmd <= 1'b0;
      end
      W_WaitTxDone : begin
        if(TxDone == 1'b1) begin
          Writestate <= W_IDLE_typ;
        end
        else begin
          Writestate <= W_WaitTxDone;
        end
        iWriteFIFO <= 1'b0;
        iReadDRAM <= 1'b0;
        DRAMReset_R <= 1'b1;
        iTxCmd <= 1'b0;
      end
      default : begin
      end
      endcase
    end
  end

  ///********************Read DRAM ,Data Write to EPP FIFO************--
  assign Addr_DRAM_R = iAddr_DRAM_R;
  always @(posedge Clk or negedge nReset) begin
    if(nReset == 1'b0) begin
      iAddr_DRAM_R <= {((ADDR_WIDTH - 1)-(0)+1){1'b0}};
    end else begin
      if(DRAMReset_R == 1'b1) begin
        iAddr_DRAM_R <= {((ADDR_WIDTH - 1)-(0)+1){1'b0}};
      end
      else if(iReadDRAM == 1'b1) begin
        iAddr_DRAM_R <= iAddr_DRAM_R + 1'b1;
      end
    end
  end

  always @(posedge Clk or negedge nReset) begin
    if(nReset == 1'b0) begin
      TxEnable <= 1'b0;
      state <= S_IDLE;
    end else begin
      case(state)
      S_IDLE : begin
        if(Trig == 1'b0 || RxRdy == 1'b1) begin
          state <= S_Start;
        end
        else begin
          state <= S_IDLE;
        end
        TxEnable <= 1'b0;
      end
      S_Start : begin
        state <= S_Start;
        TxEnable <= 1'b1;
      end
      default : begin
      end
      endcase
    end
  end


endmodule

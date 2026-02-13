`timescale 1ps/1ps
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

`include "base_test.sv"
module top_tb ();
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import chnl_pkg::*;
  chnl_intf intf0();
    initial begin
      uvm_config_db#(virtual chnl_intf)::set(null, "uvm_test_top", "CHNL_VIF", intf0);
       // run_test("base_test");
        run_test("base_test");
    end
endmodule
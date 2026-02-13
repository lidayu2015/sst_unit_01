package chnl_pkg;
`include "uvm_macros.svh"
import uvm_pkg::*;

  // channel sequence item
  class chnl_trans extends uvm_sequence_item;
    rand bit[31:0] data[];
    rand int ch_id;
    rand int pkt_id;
    rand int data_nidles;
    rand int pkt_nidles;
    bit rsp;

    constraint cstr{
      soft data.size inside {[4:32]};
      foreach(data[i]) data[i] == 'hC000_0000 + (this.ch_id<<24) + (this.pkt_id<<8) + i;
      soft ch_id == 0;
      soft pkt_id == 0;
      soft data_nidles inside {[0:2]};
      soft pkt_nidles inside {[1:10]};
    };

    `uvm_object_utils_begin(chnl_trans)
      `uvm_field_array_int(data, UVM_ALL_ON)
      `uvm_field_int(ch_id, UVM_ALL_ON)
      `uvm_field_int(pkt_id, UVM_ALL_ON)
      `uvm_field_int(data_nidles, UVM_ALL_ON)
      `uvm_field_int(pkt_nidles, UVM_ALL_ON)
      `uvm_field_int(rsp, UVM_ALL_ON)
    `uvm_object_utils_end

    function new (string name = "chnl_trans");
      super.new(name);
    endfunction
  endclass: chnl_trans
// channel driver
  class chnl_driver extends uvm_driver #(chnl_trans);
    local virtual chnl_intf intf;
    //TODO-1.1 remove the transaction bi-direction mailbox between the generator
    //and the driver

    `uvm_component_utils(chnl_driver)
  
    function new (string name = "chnl_driver", uvm_component parent);
      super.new(name, parent);
    endfunction
  
  virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      // get：名称必须和set的一致（CHNL_INTF），路径匹配
      if(!uvm_config_db#(virtual chnl_intf)::get(
        this,        // 当前组件
        "",          // 本地路径（空表示当前组件）
        "CHNL_INTF", // 接口名称（和set完全一致）
        intf          // 绑定到virtual句柄
      )) begin
        `uvm_fatal("VIF_ERR", "No matching virtual chnl_intf found!")
      end
    endfunction

    task run_phase(uvm_phase phase);
      fork
       this.do_drive();
       this.do_reset();
      join
    endtask

    task do_reset();
      forever begin
        @(negedge intf.rstn);
        intf.ch_valid <= 0;
        intf.ch_data <= 0;
      end
    endtask

    task do_drive();
      chnl_trans req, rsp;
      @(posedge intf.rstn);
      forever begin
        //TODO-1.1 Use seq_item_port to get request item
        seq_item_port.get_next_item(req);
        this.chnl_write(req);
        void'($cast(rsp, req.clone()));
        rsp.rsp = 1;
        //TODO-1.1 Use seq_item_port to put response item
        rsp.set_sequence_id(req.get_sequence_id());
        seq_item_port.item_done(rsp);
      end
    endtask
  
    task chnl_write(input chnl_trans t);
      foreach(t.data[i]) begin
        @(posedge intf.clk);
        intf.drv_ck.ch_valid <= 1;
        intf.drv_ck.ch_data <= t.data[i];
        @(negedge intf.clk);
        wait(intf.ch_ready === 'b1);
        `uvm_info(get_type_name(), $sformatf("sent data 'h%8x", t.data[i]), UVM_HIGH)
        repeat(t.data_nidles) chnl_idle();
      end
      repeat(t.pkt_nidles) chnl_idle();
    endtask
    
    task chnl_idle();
      @(posedge intf.clk);
      intf.drv_ck.ch_valid <= 0;
      intf.drv_ck.ch_data <= 0;
    endtask
  endclass: chnl_driver
 class chnl_sequencer extends uvm_sequencer #(chnl_trans);
    `uvm_component_utils(chnl_sequencer)
    function new (string name = "chnl_sequencer", uvm_component parent);
      super.new(name, parent);
    endfunction
  endclass: chnl_sequencer
 class chnl_virtual_sequencer extends uvm_sequencer;
    chnl_sequencer reg_sqr;
    `uvm_component_utils(chnl_virtual_sequencer)
    function new (string name = "chnl_virtual_sequencer", uvm_component parent);
      super.new(name, parent);
    endfunction
  endclass
class chnlAgent extends uvm_agent;
    `uvm_component_utils(chnlAgent)
    function new (string name = "chnlAgent", uvm_component parent);
      super.new(name, parent);
    endfunction
    // ... ignored
  endclass
class chnlEnv extends uvm_env;
    chnlAgent chnl_agt;
    `uvm_component_utils(chnlEnv);
    function new(string name = "chnlEnv",uvm_component parent = null);
        super.new(name,parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        this.chnl_agt = chnlAgent::type_id::create("chnl_agt",this);
    endfunction
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction
    virtual task  main_phase(uvm_phase phase);
        super.main_phase(phase);
    endtask
endclass //Env extends uvm_env

class base_test extends uvm_test;
    chnlEnv env;
    `uvm_component_utils(base_test);
    string typeName = "base_test";
    function new(string name = "base_test",uvm_component parent = null);
        super.new(name,parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = chnlEnv::type_id::create("env",this);
        `uvm_info(typeName,"build_phase",UVM_LOW);
    endfunction
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction
    virtual task  main_phase(uvm_phase phase);
        super.main_phase(phase);
        
        phase.phase_done.set_drain_time(this,100);
    endtask
endclass



endpackage
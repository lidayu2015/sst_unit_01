transcript on
if ![file isdirectory verilog_libs] {
	file mkdir verilog_libs
}
set UVM_DPI_HOME D:/modelsim/uvm-1.1d/win64
vlib verilog_libs/altera_ver
vmap altera_ver ./verilog_libs/altera_ver
vlog -vlog01compat -work altera_ver {c:/intelfpga/18.0/quartus/eda/sim_lib/altera_primitives.v}

vlib verilog_libs/lpm_ver
vmap lpm_ver ./verilog_libs/lpm_ver
vlog -vlog01compat -work lpm_ver {c:/intelfpga/18.0/quartus/eda/sim_lib/220model.v}

vlib verilog_libs/sgate_ver
vmap sgate_ver ./verilog_libs/sgate_ver
vlog -vlog01compat -work sgate_ver {c:/intelfpga/18.0/quartus/eda/sim_lib/sgate.v}

vlib verilog_libs/altera_mf_ver
vmap altera_mf_ver ./verilog_libs/altera_mf_ver
vlog -vlog01compat -work altera_mf_ver {c:/intelfpga/18.0/quartus/eda/sim_lib/altera_mf.v}

vlib verilog_libs/altera_lnsim_ver
vmap altera_lnsim_ver ./verilog_libs/altera_lnsim_ver
vlog -sv -work altera_lnsim_ver {c:/intelfpga/18.0/quartus/eda/sim_lib/altera_lnsim.sv}

vlib verilog_libs/cycloneive_ver
vmap cycloneive_ver ./verilog_libs/cycloneive_ver
vlog -vlog01compat -work cycloneive_ver {c:/intelfpga/18.0/quartus/eda/sim_lib/cycloneive_atoms.v}

if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/prj {D:/2026_01/23_uart_loopback/prj/RX_FIFO_EPP.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/prj {D:/2026_01/23_uart_loopback/prj/TX_FIFO_EPP.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/EPP.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/TxFCS.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/TxCON.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/TxBuff.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/RxFCS.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/RxCON.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/RxBuff.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/FlagIns.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/FlagDet.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/crc16_32.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog/ARQ.v}

vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_send/data_comp.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_send/posedge_side.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_send/epp_send_driver.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_send/epp_reg_cfg.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_send/epp_h_cfg_tx_front.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_send/epp_to_LL.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_send/int_gen.v}

vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_receive/epp_rx_slip_reg.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_receive/epp_rx_driver.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_receive/epp_rx_reg.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_receive/epp_rx_front.v}
vlog -sv -work work +incdir+D:/2026_01/23_uart_loopback/fiber_rtl/epp_verilog {D:/2026_01/23_uart_loopback/fiber_rtl/epp_receive/epp_from_LL.v}

vlog -L mtiavm -L mtl0vm -L mtlUvm -L mtiaUVF -sv -work work +incdir+D:/2026_01/23_uart_loopback/prj/../sim/tb {D:/2026_01/23_uart_loopback/prj/../sim/submodule/tb_epp_fir_tx_h_rx.sv}

vsim -c -sv_lib $UVM_DPI_HOME/uvm_dpi -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneive_ver -L rtl_work -L work -voptargs="+acc"  tb_epp_fir_tx_h_rx

#add wave *
#add wave tb_epp/H_voltage/*
#add wave tb_epp/model/*
#add wave tb_epp/H_voltage/U0_ARQ/*
#add wave tb_epp/H_voltage/U1_TxBuff/*
#add wave tb_epp/H_voltage/U2_TxFcs/*
#add wave tb_epp/H_voltage/U3_TXCON/*
#add wave tb_epp/H_voltage/U4_FlagIns/*
#add wave tb_epp/H_voltage/U5_RxBUFF/*
#add wave tb_epp/H_voltage/U6_RXFCS/*
#add wave tb_epp/H_voltage/U7/*
#add wave tb_epp/H_voltage/U8/*
view structure
view signals

module epp_tx_inner (
    input wire clk,
    input wire rst_n,
    input wire start_signal,
    //async input used to trigger send

    //fifo input signals to epp
    input wire tx_r_rd,
    input wire tx_r_rd_int,
    input wire tx_end_tog,
    input wire collision_occured,
    input wire late_coll_occured,
    input wire too_many_retries,

);
    
endmodule
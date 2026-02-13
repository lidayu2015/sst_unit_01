module int_gen (
    input CLK,
    input nReset,
    output reg int_20K_pulse

);
reg [15:0] int_gen_cnt;
localparam TIMECNT_20K = 5000; //20K 100M/20K= 5000
always @(posedge CLK or negedge nReset) begin
    if(!nReset) begin
        int_gen_cnt <= 0;
        int_20K_pulse <= 0;
    end else begin
        if(int_gen_cnt == TIMECNT_20K-1) begin
            int_gen_cnt <= 0;
            int_20K_pulse <= 1;
        end else begin
            int_gen_cnt <= int_gen_cnt + 1;
            int_20K_pulse <= 0;
        end
    end
end
endmodule
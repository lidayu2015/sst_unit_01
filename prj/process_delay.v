module process_delay (
    input clk,
    input rst,
   // input [31:0] delay,
   // input [31:0] data_in,
    input int_in,
    input clear,
    output reg out_int
    
);
//输入中断，必须要等待清除之后才能拉低
always @(posedge clk or posedge rst) begin
    if (rst) begin
        out_int <= 0;
    end else if(int_in)begin
        out_int <= 1;
    else if(clear)
        out_int <= 0;
    end
end
    
endmodule
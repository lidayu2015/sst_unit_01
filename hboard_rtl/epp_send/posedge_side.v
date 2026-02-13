module posedge_side(
    input clk,
    input nReset,
    input data_in,
    output data_out
);
reg data_in_r;
always @(posedge clk or negedge nReset)begin
    if(!nReset)
        data_in_r <= 0;
    else
        data_in_r <= data_in;
end
assign data_out = data_in &(~data_in_r);
endmodule
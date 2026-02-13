
`timescale 1ns/1ns
module main_ram_tb;

  // Parameters

  //Ports
  reg clock;
  reg [31:0] data;
  reg [5:0] rdaddress;
  reg rden;
  reg [5:0] wraddress;
  reg wren;
  wire [31:0] q;

  main_ram  main_ram_inst (
    .clock(clock),
    .data(data),
    .rdaddress(rdaddress),
    .rden(rden),
    .wraddress(wraddress),
    .wren(wren),
    .q(q)
  );
task initialize_inputs;
  begin
    clock = 0;
    data = 32'h0000_0000;
    rdaddress = 6'd0;
    rden = 1'b0;
    wraddress = 6'd0;
    wren = 1'b0;
  end
endtask
initial begin
  initialize_inputs;
  // Add stimulus here
  #20;
  // Write data to RAM
  @(posedge clock);
  data = 32'hDEAD_BEEF;
  wraddress = 6'd10;
  wren = 1'b1;
  @(posedge clock);
  wren = 1'b0;
  // Read data from RAM
  @(posedge clock);
  rdaddress = 6'd10;
  rden = 1'b1;
  @(posedge clock);
  rden = 1'b0;
  #20;
  $stop;
end
always #5  clock = ! clock ;

endmodule
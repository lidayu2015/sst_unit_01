//
//
//
module uart_process (
    input            sys_clk  ,   //外部50MHz时钟
    input            sys_rst_n,   //系外部复位信号，低有效
    
    //UART端口    
    input            uart_rxd ,   //UART接收端口
    output           uart_txd ,  //UART发送端口
    input     [3:0]  data_in_state,      // 输入数据状态
    input     [3:0]  key,      // 输入数据状态

    //seg_led interface
    output    [5:0]  seg_sel  ,       // 数码管位选信号
    output    [7:0]  seg_led  ,        // 数码管段选信号
    output    [3:0]  led
);
    

//parameter define
parameter CLK_FREQ = 100000000;    //定义系统时钟频率
parameter UART_BPS = 115200  ;    //定义串口波特率
//wire define
wire         uart_rx_done;    //UART接收完成信号
wire         uart_tx_done;    //UART完成信号
wire         uart_tx_busy;    //UART发送忙信号
wire         uart_tx_ready;   //UART发送就绪信号

wire  [7:0]  uart_rx_data;    //UART接收数据
wire  [7:0]  uart_tx_data;    //UART数据
wire uart_tx_en;  
wire clk = sys_clk;
wire rst_n = sys_rst_n;
reg [3:0] led_r = 1;
assign led = led_r;
//*****************************************************
//**                    main code
//*****************************************************
//串口接收模块
uart_rx #(
    .CLK_FREQ  (CLK_FREQ),
    .UART_BPS  (UART_BPS)
    )    
    u_uart_rx(
    .clk           (clk     ),
    .rst_n         (rst_n   ),
    .uart_rxd      (uart_rxd    ),
    .uart_rx_done  (uart_rx_done),
    .uart_rx_data  (uart_rx_data)
    );
//串口发送模块
uart_tx #(
    .CLK_FREQ  (CLK_FREQ),
    .UART_BPS  (UART_BPS)
    )    
    u_uart_tx(
    .clk          (clk     ),
    .rst_n        (rst_n   ),
    .uart_tx_en   (uart_tx_en),
    .uart_tx_data (uart_tx_data),
    .uart_txd     (uart_txd    ),
    .uart_tx_busy (uart_tx_busy )
    );
//第一包发送使能由手动触发，后续由busy触发
//------------------------------------------------------
reg[1:0] uart_tx_busy_r = 0;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        uart_tx_busy_r <= 2'd0;
    end
    else begin
        uart_tx_busy_r[0] <= uart_tx_busy;
        uart_tx_busy_r[1] <= uart_tx_busy_r[0];
    end
end
reg uart_tx_busy_neg = 0;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        uart_tx_busy_neg <= 1'd0;
    end
    else if(uart_tx_busy_r[1] &(!uart_tx_busy_r[0]) )
        uart_tx_busy_neg <= 1'd1;
    else
        uart_tx_busy_neg <= 1'd0;        
end
//------------------------------------------------------
reg first_trans = 0; //首次发送标志
reg first_read = 0;  //首次读取标志
reg[31:0] first_trans_cnt = 0;
reg[7:0] send_count = 0; //发送次数
//每隔1000ms发送一次数据
parameter TS_1S = 50000000;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        first_trans_cnt <= 1'd0;
    end
    else if(first_trans_cnt == TS_1S-1) begin
        first_trans_cnt <= 0;
        end
    else begin
        first_trans_cnt <= first_trans_cnt + 1'b1;
    end
end
//------------------------------------------------------
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        first_trans <= 0;
        send_count <= 0;
        led_r <= 4'd1;
    end
    else if(first_trans_cnt == 50) begin
        first_trans <= 1;
        send_count <= send_count + 1'b1;
        led_r <= {led[2:0],led[3]};
    end
    else begin
        first_trans <= 0;
    end
end
//------------------------------------------------------
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        first_read <= 0;
    end
    else if(first_trans_cnt == 60) begin
        first_read<= 1;
    end
    else begin
        first_read <= 0;
    end
end
//------------------------------------------------------
//把一个使能扩充成为N个
reg[3:0] trans_cnt=0; //传输计数器
reg trans_en=0; //传输使能
parameter N = 10; //传输次数
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
        trans_en <= 0;
		  end
    else if(first_trans) begin
        trans_en <= 1'd1;
    end else if(trans_cnt==N-1) begin
        trans_en <= 1'd0;   
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        trans_cnt <= 0;
    end else if(trans_en) begin
        trans_cnt <= trans_cnt + 1'd1;	  
    end else begin
        trans_cnt <= 0;
    end
end
//------------------------------------------------------
reg[7:0] data_out;
always @ (trans_cnt) begin
        case (trans_cnt)
            4'd0 : data_out <= {8'b11000000}; //显示数字 0
            4'd1 : data_out <= {8'b11111001}; //显示数字 1
            4'd2 : data_out <= {8'b10100100}; //显示数字 2
            4'd3 : data_out <= {8'b10110000}; //显示数字 3
            4'd4 : data_out <= {8'b10011001}; //显示数字 4
            4'd5 : data_out <= {8'b10010010}; //显示数字 5
            4'd6 : data_out <= {8'b10000010}; //显示数字 6
            4'd7 : data_out <= {8'b11111000}; //显示数字 7
            4'd8 : data_out <= data_in_state; //显示数字 8
            4'd9 : data_out <= key; //显示数字 9
            4'd10: data_out <= 8'b11111111;           //不显示任何字符
            4'd11: data_out <= 8'b10111111;           //显示负号(-)
            default: 
                   data_out <= {8'b11000000};
        endcase
end
//------------------------------------------------------
//发送缓冲
wire empty;
wire full;
wire[7:0] data = data_out;//data-in
wire rdreq = (first_read| uart_tx_busy_neg) & ~empty;
wire wrreq = trans_en & ~full;
reg rereq;  //重新请求  
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        rereq <= 1'b0;
    end
    else begin
        rereq <= rdreq;
    end
end
assign uart_tx_en = rereq;

tx_fifo  tx_fifo_inst (
    .clock(clk),
    .data(data),
    .rdreq(rdreq),
    .wrreq(wrreq),
    .empty(empty),
    .full(full),
    .q(uart_tx_data)
  );
//------------------------------------------------------   
//wire define
wire    [19:0]  data_disp;                 // 数码管显示的数值
wire    [ 5:0]  point = 0;                // 数码管小数点的位置
wire            en = 1;                   // 数码管显示使能信号
wire            sign;                 // 数码管显示数据的符号位
//assign data_disp = {12'd0,send_count};
assign data_disp = {16'd0,data_in_state}; //20位
//数码管动态显示模块
seg_led u_seg_led(
    .clk           (sys_clk  ),       // 时钟信号
    .rst_n         (sys_rst_n),       // 复位信号

    .data          (data_disp     ),       // 显示的数值
    .point         (point    ),       // 小数点具体显示的位置,高电平有效
    .en            (en       ),       // 数码管使能信号
    .sign          (sign     ),       // 符号位，高电平显示负号(-)
    
    .seg_sel       (seg_sel  ),       // 位选
    .seg_led       (seg_led  )        // 段选
);
    endmodule
//data；
//Description：
//version：1.0
//Author ：
module system_top 
(
input            sys_clk  ,   //外部50MHz时钟
input            sys_rst_n,   //系外部复位信号，低有效
// ==============================================
// 核心输入信号（i_前缀：外部/上位机/硬件检测）
// ==============================================
input   [3:0]  key,

// ==============================================
// 核心输出信号（o_前缀：驱动硬件/使能模块/状态指示）
// ==============================================

//UART端口    
input            uart_rxd ,   //UART接收端口
output           uart_txd ,  //UART发送端口
//seg_led interface
output    [5:0]  seg_sel  ,       // 数码管位选信号
output    [7:0]  seg_led  ,        // 数码管段选信号
output    [3:0]   led
);

//------------------------------------------------
wire [4-1:0]       o_curr_state_code;// 当前状态编码（供上位机监控/LED指示）
wire clk; //100MHz时钟
wire locked;
wire [3:0] key_filter; //消抖后按键值
sys_clk  sys_clk_inst (
    .areset(!sys_rst_n),
    .inclk0(sys_clk),
    .c0(clk),
    .locked(locked)
  );

// 声明生成变量
genvar i;

// generate-for批量例化D触发器
generate
    for(i = 0; i < 4; i = i + 1) begin : key_loop // 循环标签key_loop
        // 例化单个key，每个实例对应1位数据
    key_debounce  key_debounce_inst (
    .sys_clk(sys_clk),
    .sys_rst_n(sys_rst_n),
    .key(key[i]),
    .key_filter(key_filter[i])
     );
    end
endgenerate
/*

1. `data_in_state`：将当前状态码赋值给4位宽的信号。
2. `i_start_cmd`、`i_stop_cmd`、`i_auto_man_sel`、`i_fault_raw`：分别从`key_filter`的不同位提取单个按键信号。
3. `i_fault_clear`：当`key_filter[0]`和`key_filter[1]`同时为高时有效，表示故障清除命令。
4. `i_hw_init_done`：当`key_filter[0]`和`key_filter[2]`同时为高时有效，表示硬件初始化完成。
5. `i_self_check_ok`：当`key_filter[1]`和`key_filter[2]`同时为高时有效，表示自检成功。

6. `i_key_filter_en`：按键过滤器使能信号。
*/
wire [3:0] data_in_state = o_curr_state_code;
/*
wire i_start_cmd    =    key_filter[0] & (~key_filter[1]); // 10
wire i_stop_cmd     =     key_filter[0] & key_filter[1]; //11
wire i_auto_man_sel = (~key_filter[0]) & key_filter[1]; //01
wire i_fault_raw    =    key_filter[3];
wire i_fault_clear  =  key_filter[1] & (~key_filter[2]); // 10;
wire i_hw_init_done = key_filter[1] & key_filter[2]; //11;
wire i_self_check_ok =(~key_filter[1]) & key_filter[2];
*/
//wire i_key_filter_en = key_filter[4]; // 假设第5个按键为按键过滤器使能信号
// 以下信号定义用于系统状态和控制接口的连接
// 这些信号通常用于模块间的通信，表示系统的不同状态或控制命令
wire i_start_cmd    =    key_filter[0] ; // 10
wire i_stop_cmd     =    key_filter[1]; //11
wire i_auto_man_sel =    0; //01
wire i_fault_raw    =    key_filter[3];
wire i_fault_clear  =    key_filter[2]; // 10;
wire i_hw_init_done = 1; //11;
wire i_self_check_ok =1;
// 系统状态信号
wire o_sys_idle;          // 系统空闲状态指示信号
wire o_sys_ready;         // 系统就绪状态指示信号
wire o_sys_running;       // 系统运行状态指示信号
wire o_sys_fault;         // 系统故障状态指示信号

// PI（Process Interface）使能与命令信号
wire o_pi_en;             // PI使能信号
wire o_pi_cmd_en;         // PI命令使能信号
wire o_pi_cmd_start;      // PI启动命令信号
wire o_pi_cmd_stop;       // PI停止命令信号
wire o_pi_cmd_auto_man;   // PI自动/手动模式切换命令信号
wire o_pi_cmd_fault_clear;// PI故障清除命令信号
wire o_pi_cmd_hw_init_done;// PI硬件初始化完成命令信号
wire o_pi_cmd_self_check_ok;// PI自检成功命令信号

// 硬件初始化与自检相关信号
wire o_hw_init_en;        // 硬件初始化使能信号
wire o_hw_init_done;      // 硬件初始化完成信号
wire o_self_check_en;     // 自检使能信号

// 系统复位信号
wire o_sys_reset;         // 系统复位信号
uart_process  uart_process_inst (
    .sys_clk(clk),
    .sys_rst_n(sys_rst_n),
    .uart_rxd(uart_rxd),
    .uart_txd(uart_txd),
    .data_in_state(data_in_state),
    .seg_sel(seg_sel),
    .seg_led(seg_led),
    .key(key_filter),
    .led(led)
  );
system_run_state_machine system_run_state_machine_inst (
    .clk(clk),
    .i_rst_n(sys_rst_n),
    .i_start_cmd(i_start_cmd),
    .i_stop_cmd(i_stop_cmd),
    .i_auto_man_sel(i_auto_man_sel),
    .i_fault_raw(i_fault_raw),
    .i_fault_clear(i_fault_clear),
    .i_hw_init_done(i_hw_init_done),
    .i_self_check_ok(i_self_check_ok),
    .o_sys_idle(o_sys_idle),
    .o_sys_ready(o_sys_ready),
    .o_sys_running(o_sys_running),
    .o_sys_fault(o_sys_fault),
    .o_pi_en(o_pi_en),
    .o_hw_init_en(o_hw_init_en),
    .o_self_check_en(o_self_check_en),
    .o_curr_state_code(o_curr_state_code),
    .o_sys_reset(o_sys_reset)
  ); 

endmodule
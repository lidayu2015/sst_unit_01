//data；
//Description：
//version：1.0
//Author ：
module system_run_sm #(
   // SST系统FPGA状态机核心参数定义
    parameter SYS_CLK_FREQ    = 100_000_000,  // 系统时钟100MHz（与PI控制器一致）
   // parameter INIT_DLY_CNT    = 32'd100-000_000_000,// 初始化延时计数（10ms，等待硬件稳定）
    parameter INIT_DLY_CNT    = 32'd100-000_000_000,// 初始化延时计数（10ms，等待硬件稳定）
    parameter FAULT_DET_CNT   = 16'd10_000,   // 故障消抖计数（100μs，防止误触发）
    parameter STATE_W         = 4             // 状态位宽（支持16个状态，满足拓展需求）
) (
input                       clk,
// ==============================================
// 状态机核心输入信号（i_前缀：外部/上位机/硬件检测）
// ==============================================
input  wire               i_rst_n,          // 系统低电平复位（全局）
input  wire               i_start_cmd,      // 启动指令（上位机/按键，高有效）
input  wire               i_stop_cmd,       // 停止指令（上位机/按键，高有效）
input  wire               i_auto_man_sel,   // 自动/手动选择（1-自动，0-手动）
input  wire               i_fault_raw,      // 原始故障信号（硬件检测，高有效，需消抖）
input  wire               i_fault_clear,    // 故障清除指令（上位机，高有效）
input  wire               i_hw_init_done,   // 硬件初始化完成标志（各模块反馈）
input  wire               i_self_check_ok,  // 自检测通过标志（无故障则置1）

// ==============================================
// 状态机核心输出信号（o_前缀：驱动硬件/使能模块/状态指示）
// ==============================================
output reg               o_sys_idle,       // 空闲态指示（1-空闲）
output reg               o_sys_ready,      // 就绪态指示（1-就绪，可启动）
output reg               o_sys_running,    // 运行态指示（1-自动/手动运行）
output reg               o_sys_fault,      // 故障态指示（1-故障，锁存）
output reg               o_pi_en,          // PI控制器使能（仅运行态置1，与PI联动）
output reg               o_hw_init_en,     // 硬件初始化使能（初始化态置1）
output reg               o_self_check_en,  // 自检测使能（自检测态置1）
output reg [STATE_W-1:0]       o_curr_state_code,// 当前状态编码（供上位机监控/LED指示）
output reg               o_sys_reset       // 系统软复位（预初始化态置1）
);



// 状态枚举定义（Moore型，SST系统核心运行状态）
localparam    S_IDLE         = 4'b0000;  // 空闲态（初始上电/手动停机） //0
localparam    S_PRE_INIT     = 4'b0001;  // 预初始化态（硬件复位、寄存器清零） //1
localparam    S_HW_INIT      = 4'b0010;  // 硬件初始化态（外设/PI/AD/DA配置）//2
localparam    S_SELF_CHECK   = 4'b0100;  // 自检测态（硬件故障、通信、采样通道检测） //4
localparam    S_READY        = 4'b0101;  // 就绪态（等待启动指令，所有模块就绪）//5
localparam    S_RUN_AUTO     = 4'b0110;  // 自动运行态（核心态，PI闭环控制+SST主流程）//6
localparam    S_RUN_MANUAL   = 4'b0111;  // 手动运行态（调试用，上位机直接控制输出）//7
localparam    S_FAULT        = 4'b1000 ;  // 故障处理态（任意故障触发，停机+故障锁存）//8


// 状态机寄存器（当前状态/下一状态，同步时钟）
reg[STATE_W-1:0] curr_state;
reg[STATE_W-1:0] next_state;


// 状态机时序逻辑
// 第一段：状态寄存器（同步时钟，寄存当前状态）
always @(posedge clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        curr_state <= S_IDLE;  // 全局复位，回到空闲态
    end else begin
        curr_state <= next_state;  // 时钟沿更新当前状态
    end
end

// 第二段：下一状态组合逻辑（核心跳转规则，故障优先）
always @(*) begin
    next_state = curr_state;  // 默认保持当前状态，防止锁存
    case(curr_state)
        // 空闲态：上电/停机后，等待启动指令，复位则保持
        S_IDLE: begin
            if(i_start_cmd && !i_fault_raw) begin  // 有启动指令且无原始故障
                next_state = S_PRE_INIT;
            end
        end

        // 预初始化态：硬件复位、寄存器清零，固定延时后跳转到硬件初始化
        S_PRE_INIT: begin
            if(r_init_dly_done) begin  // r_init_dly_done：初始化延时完成标志（寄存器）
                next_state = S_HW_INIT;
            end
        end

        // 硬件初始化态：配置AD/DA/PI/通信，收到初始化完成标志后跳转到自检测
        S_HW_INIT: begin
            if(i_hw_init_done) begin  // 所有硬件模块初始化完成
                next_state = S_SELF_CHECK;
            end
        end

        // 自检测态：检测硬件/通信/采样通道，通过则就绪，失败则故障
        S_SELF_CHECK: begin
            if(i_self_check_ok) begin  // 自检测通过
                next_state = S_READY;
            end else begin  // 自检测失败，触发故障
                next_state = S_FAULT;
            end
        end

        // 就绪态：等待启动指令，选择自动/手动，收到指令则跳转对应运行态
        S_READY: begin
          //  if(i_start_cmd) begin
            if(i_stop_cmd) begin  // 收到停止指令，回到空闲
                next_state = S_IDLE;
            end else if(i_auto_man_sel) begin
                next_state = S_RUN_MANUAL;// 手动模式
            end else begin  
                next_state = S_RUN_AUTO;  // 自动模式
            end
          //  end 
        end

        // 自动运行态：核心闭环控制，停止则空闲，手动指令则切手动，故障则停机
        S_RUN_AUTO: begin
            if(i_stop_cmd) begin
                next_state = S_IDLE;
            end else if(i_auto_man_sel) begin  // 切手动模式
                next_state = S_RUN_MANUAL;
            end
        end

        // 手动运行态：调试模式，停止则空闲，自动指令则切自动，故障则停机
        S_RUN_MANUAL: begin
            if(i_stop_cmd) begin
                next_state = S_IDLE;
            end else if(i_auto_man_sel) begin  // 切自动模式
                next_state = S_RUN_AUTO;
            end
        end

        // 故障处理态：故障锁存，仅收到故障清除指令且无原始故障，回到空闲
        S_FAULT: begin
            if(i_fault_clear && !i_fault_raw) begin  // 故障清除且无当前故障
                next_state = S_IDLE;
            end
        end

        // 默认状态：防止状态跳变到未定义值，回到空闲态（容错设计）
        default: begin
            next_state = S_IDLE;
        end
    endcase

    // 故障优先：任意状态，只要检测到有效故障（消抖后），立即跳转到故障态
    if(r_fault_valid) begin
        next_state = S_FAULT;
    end
end

// 第三段：输出组合逻辑（Moore型，仅由当前状态决定）
always @(*) begin
    // 输出信号默认置0，防止组合逻辑毛刺
    o_sys_idle        = 1'b0;
    o_sys_ready       = 1'b0;
    o_sys_running     = 1'b0;
    o_sys_fault       = 1'b0;
    o_pi_en           = 1'b0;
    o_hw_init_en      = 1'b0;
    o_self_check_en   = 1'b0;
    o_curr_state_code = {STATE_W{1'b0}};
    o_sys_reset       = 1'b0;

    case(curr_state)
        S_IDLE: begin
            o_sys_idle        = 1'b1;
            o_curr_state_code = S_IDLE;
        end
        S_PRE_INIT: begin
            o_sys_reset       = 1'b1;  // 软复位使能
            o_curr_state_code = S_PRE_INIT;
        end
        S_HW_INIT: begin
            o_hw_init_en      = 1'b1;  // 硬件初始化使能
            o_curr_state_code = S_HW_INIT;
        end
        S_SELF_CHECK: begin
            o_self_check_en   = 1'b1;  // 自检测使能
            o_curr_state_code = S_SELF_CHECK;
        end
        S_READY: begin
            o_sys_ready       = 1'b1;  // 系统就绪指示
            o_curr_state_code = S_READY;
        end
        S_RUN_AUTO: begin
            o_sys_running     = 1'b1;  // 运行指示
            o_pi_en           = 1'b1;  // 使能PI控制器（核心）
            o_curr_state_code = S_RUN_AUTO;
        end
        S_RUN_MANUAL: begin
            o_sys_running     = 1'b1;  // 运行指示
            o_pi_en           = 1'b0;  // 手动模式，关闭PI控制器
            o_curr_state_code = S_RUN_MANUAL;
        end
        S_FAULT: begin
            o_sys_fault       = 1'b1;  // 故障指示（锁存）
            o_curr_state_code = S_FAULT;
        end
        default: begin
            o_curr_state_code = S_IDLE;
        end
    endcase
end

//第四段
//设计输出信号
always @(posedge clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
       // r_fault_sync <= 2'b00;
    end else if (o_sys_running) begin //判断
       // r_fault_sync <= {r_fault_sync[0], i_fault_raw};
    end
end
//-----------------------------------------------------------------------------
// 故障信号同步（两级寄存器，防止亚稳态）
reg [1:0] r_fault_sync;
always @(posedge clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        r_fault_sync <= 2'b00;
    end else begin
        r_fault_sync <= {r_fault_sync[0], i_fault_raw};
    end
end

// 故障信号消抖计数
reg [15:0] r_fault_cnt;
reg        r_fault_valid;
always @(posedge clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        r_fault_cnt   <= 16'd0;
        r_fault_valid <= 1'b0;
    end else begin
        if(r_fault_sync[1]) begin  // 同步后故障信号为高，开始计数
            if(r_fault_cnt == FAULT_DET_CNT) begin
                r_fault_cnt   <= r_fault_cnt;
                r_fault_valid <= 1'b1;  // 消抖完成，故障有效
            end else begin
                r_fault_cnt   <= r_fault_cnt + 16'd1;
                r_fault_valid <= 1'b0;
            end
        end else begin  // 故障信号为低，清零计数和有效标志
            r_fault_cnt   <= 16'd0;
            r_fault_valid <= 1'b0;
        end
    end
end
//-----------------------------------------------------------------------------   
// 初始化延时计数（1s，100MHz时钟→1_00_000_000个时钟周期）
reg [31:0] r_init_dly_cnt;
reg        r_init_dly_done;
always @(posedge clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        r_init_dly_cnt <= 20'd0;
        r_init_dly_done <= 1'b0;
    end else if(curr_state == S_PRE_INIT) begin  // 仅预初始化态计数
        if(r_init_dly_cnt == INIT_DLY_CNT) begin
            r_init_dly_cnt <= r_init_dly_cnt;
            r_init_dly_done <= 1'b1;
        end else begin
            r_init_dly_cnt <= r_init_dly_cnt + 20'd1;
            r_init_dly_done <= 1'b0;
        end
    end else begin  // 非预初始化态，清零计数和完成标志
        r_init_dly_cnt <= 20'd0;
        r_init_dly_done <= 1'b0;
    end
end
//-----------------------------------------------------------------------------


endmodule
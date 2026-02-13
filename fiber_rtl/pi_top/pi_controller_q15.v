module pi_controller_q15 (
    input clk,          // 100MHz 时钟
    input rst_n,        // 复位，低电平有效
    input [15:0] ref,   // 参考输入 Q15
    input [15:0] fb,    // 反馈输入 Q15
    output reg [15:0] ctrl_out // 控制输出 Q15
);

// 状态定义
typedef enum reg [1:0] {IDLE, CALC_P, CALC_I, UPDATE} state, next_state;

// 参数定义 (示例值，需根据实际调整)
parameter Kp_Q15 = 16'd16384; // 例如 0.5
parameter Ki_Q15 = 16'd327;   // 例如 0.01 (已经包含了Ts的影响)

// 内部信号
reg [15:0] error;
reg [31:0] p_term;      // 比例项乘法结果 Q30
reg [31:0] i_term_raw;  // 积分项乘法结果 Q30
reg [47:0] integrator;  // 积分累加器 (高位宽防止溢出)
reg [15:0] i_term_out;  // 积分项输出 Q15
reg [15:0] next_ctrl_out;

// 采样使能信号 (假设你有一个模块能将100MHz分频为10kHz使能信号)
// 这里假设 sample_en 是 10kHz 的脉冲
wire sample_en; 
assign sample_en = ...; // 需要你自己实现一个计数器，计数10000个时钟产生一个脉冲

// 状态机时序逻辑
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= IDLE;
    end else begin
        state <= next_state;
    end
end

// 组合逻辑：状态转移
always @(*) begin
    case (state)
        IDLE: if (sample_en) next_state = CALC_P; else next_state = IDLE;
        CALC_P: next_state = CALC_I;
        CALC_I: next_state = UPDATE;
        UPDATE: next_state = IDLE; // 等待下一次采样
        default: next_state = IDLE;
    endcase
end

// 计算逻辑
always @(posedge clk) begin
    if (!rst_n) begin
        error <= 0;
        p_term <= 0;
        i_term_raw <= 0;
        integrator <= 0;
        ctrl_out <= 0;
    end else begin
        
        case (state)
            IDLE: begin
                // 采样误差
                if (sample_en) begin
                    error <= ref - fb; // 计算误差
                end
            end
            
            CALC_P: begin
                // 计算比例项: Kp * Error
                // 结果是 Q30
                p_term <= $signed(Kp_Q15) * $signed(error);
            end
            
            CALC_I: begin
                // 计算积分项增量: Ki * Error
                i_term_raw <= $signed(Ki_Q15) * $signed(error);
                // 更新积分累加器 (Q30精度)
                // 注意：这里需要将i_term_raw符号扩展到48位
                integrator <= integrator + {{16{i_term_raw[31]}}, i_term_raw};
            end
            
            UPDATE: begin
                // 1. 截取积分项输出 (右移17位，保留Q15)
                // 2. 饱和处理逻辑（此处简化，实际需添加）
                i_term_out <= integrator[47:17]; // 取高16位作为Q15输出
                
                // 3. 计算最终输出: P + I
                // 同样需要将p_term转为Q15
                next_ctrl_out <= p_term[31:16] + i_term_out; // p_term右移16位
                
                // 4. 更新输出寄存器
                ctrl_out <= next_ctrl_out;
            end
            
            default: ;
        endcase
    end
end

endmodule
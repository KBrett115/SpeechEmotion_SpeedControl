function V_actual = pid_controller(V_ref, V_current, Kp, Ki, Kd, dt)
%% 离散PID控制器
% 输入：
%   V_ref - 参考速度
%   V_current - 当前速度
%   Kp, Ki, Kd - PID参数
%   dt - 时间步长
% 输出：
%   V_actual - 调整后的速度

% 持久变量用于存储积分项和上次误差
persistent integral_term previous_error;

% 初始化持久变量
if isempty(integral_term)
    integral_term = 0;
end
if isempty(previous_error)
    previous_error = 0;
end

% 计算当前误差
error = V_ref - V_current;

% 比例项
P = Kp * error;

% 积分项（带抗饱和）
if abs(error) < 0.5  % 误差小于0.5时冻结积分项
    % 积分项保持不变
else
    integral_term = integral_term + Ki * error * dt;
end

% 限制积分项范围，防止积分饱和
integral_term = max(-10, min(10, integral_term));

% 微分项
derivative = (error - previous_error) / dt;
D = Kd * derivative;

% 更新上次误差
previous_error = error;

% PID输出
pid_output = P + integral_term + D;

% 简单车辆模型（一阶惯性环节）
tau = 0.5;  % 时间常数
V_actual = V_current + (pid_output - V_current) * (dt / tau);

% 确保速度在合理范围内
V_actual = max(0, min(120, V_actual));
end
function V_ref = speed_mapping(K_t)
%% 将情绪系数映射为参考速度
% 使用Sigmoid函数：V_ref = 30 + 70 * 1/(1+exp(-5*(K_t-0.5)))

% 确保K_t在[0,1]范围内
K_t = max(0, min(1, K_t));

% Sigmoid映射
V_ref = 30 + 70 / (1 + exp(-5 * (K_t - 0.5)));

% 确保速度在合理范围内
V_ref = max(30, min(100, V_ref));
end
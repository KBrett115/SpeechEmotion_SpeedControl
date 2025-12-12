function [freq, mag_response] = compute_frequency_response(V_ref, V_actual, dt)
%% 计算频率响应函数

% 确保输入是列向量
V_ref = V_ref(:);
V_actual = V_actual(:);

% 去除直流分量
V_ref = V_ref - mean(V_ref);
V_actual = V_actual - mean(V_actual);

% 计算FFT
N = length(V_ref);
fs = 1/dt;

fft_ref = fft(V_ref);
fft_actual = fft(V_actual);

% 计算频率向量
freq = (0:N-1)' * fs / N;

% 计算幅频响应
mag_response = abs(fft_actual ./ fft_ref);

% 只保留正频率且避免除零
valid_idx = (freq > 0.01) & (freq < fs/2) & (abs(fft_ref) > 1e-6);
freq = freq(valid_idx);
mag_response = mag_response(valid_idx);

% 平滑处理
window_size = 5;
mag_response = movmean(mag_response, window_size);
end
function [processed_signal, time_frames] = preprocess_audio(...
    signal, fs, frame_length, frame_shift, lp_cutoff, butter_cutoff)
%% 语音信号预处理
% 输入：
%   signal - 原始语音信号
%   fs - 采样率
%   frame_length - 帧长（秒）
%   frame_shift - 帧移（秒）
%   lp_cutoff - 低通滤波器截止频率（Hz）
%   butter_cutoff - Butterworth滤波器截止频率（Hz）
% 输出：
%   processed_signal - 预处理后的信号
%   time_frames - 分帧后的信号矩阵

disp('  步骤1: 信号归一化...');
signal = signal / max(abs(signal));  % 归一化

disp('  步骤2: 分帧处理...');
frame_size = round(frame_length * fs);
shift_size = round(frame_shift * fs);

% 分帧
num_frames = floor((length(signal) - frame_size) / shift_size) + 1;
time_frames = zeros(frame_size, num_frames);

for i = 1:num_frames
    start_idx = (i-1)*shift_size + 1;
    end_idx = min(start_idx + frame_size - 1, length(signal));
    frame = signal(start_idx:end_idx);
    
    % 如果帧不够长，补零
    if length(frame) < frame_size
        frame = [frame; zeros(frame_size - length(frame), 1)];
    end
    
    time_frames(:, i) = frame;
end

disp('  步骤3: 加Hamming窗...');
hamming_window = hamming(frame_size);
for i = 1:num_frames
    time_frames(:, i) = time_frames(:, i) .* hamming_window;
end

disp('  步骤4: FIR低通滤波...');
% 设计FIR低通滤波器
fir_order = 100;  % FIR滤波器阶数
% 归一化截止频率：截止频率/(采样率/2)
normalized_cutoff = lp_cutoff / (fs/2);
fir_coeff = fir1(fir_order, normalized_cutoff, 'low');

% 对每帧滤波
for i = 1:num_frames
    time_frames(:, i) = filter(fir_coeff, 1, time_frames(:, i));
end

disp('  步骤5: 频域Butterworth滤波...');
% 设计Butterworth低通滤波器（使用归一化频率）
% 归一化截止频率：截止频率/(采样率/2)
butter_normalized = butter_cutoff / (fs/2);

% 确保归一化频率在(0,1)范围内
if butter_normalized >= 1
    butter_normalized = 0.9999;  % 设置为略小于1的值
    warning('Butterworth截止频率太高，已调整为%.4f', butter_normalized*(fs/2));
end

% 4阶Butterworth低通滤波器
[b, a] = butter(4, butter_normalized, 'low');

% 对每帧应用Butterworth滤波器（时域滤波）
for i = 1:num_frames
    time_frames(:, i) = filtfilt(b, a, time_frames(:, i));
end

disp('  步骤6: 重构信号...');
% 重叠相加法重构信号
processed_signal = zeros(length(signal), 1);
for i = 1:num_frames
    start_idx = (i-1)*shift_size + 1;
    end_idx = min(start_idx + frame_size - 1, length(processed_signal));
    processed_signal(start_idx:end_idx) = ...
        processed_signal(start_idx:end_idx) + time_frames(1:(end_idx-start_idx+1), i);
end

% 归一化输出信号
processed_signal = processed_signal / max(abs(processed_signal));

disp('语音预处理完成！');
end
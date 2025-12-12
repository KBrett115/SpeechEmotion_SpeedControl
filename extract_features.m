function [features, mel_spectrogram] = extract_features(...
    signal, fs, frame_length, frame_shift)
%% 提取语音特征（简化版Log-Mel谱图）
% 这个版本更适合新手，避免了复杂的索引计算

disp('  提取简化版Log-Mel特征...');

frame_size = round(frame_length * fs);
shift_size = round(frame_shift * fs);

% 分帧
num_frames = floor((length(signal) - frame_size) / shift_size) + 1;

% 设置Mel滤波器组参数
num_mel_filters = 128;  % 128个Mel滤波器
mel_spectrogram = zeros(num_mel_filters, num_frames);

% FFT长度
fft_size = 2^nextpow2(frame_size);

% 使用MATLAB内置函数生成Mel滤波器组
try
    % MATLAB R2018b中可能需要信号处理工具箱
    % 如果这个函数不存在，我们会使用简化方法
    [mel_filters, ~] = melfb(num_mel_filters, fft_size, fs);
catch
    % 如果melfb不存在，创建一个简化的Mel滤波器组
    mel_filters = create_simple_melfb(num_mel_filters, fft_size, fs);
end

% 计算每帧的Mel谱图
for i = 1:num_frames
    start_idx = (i-1)*shift_size + 1;
    end_idx = min(start_idx + frame_size - 1, length(signal));
    
    % 获取当前帧
    frame = signal(start_idx:end_idx);
    
    % 如果帧不够长，补零
    if length(frame) < frame_size
        frame = [frame; zeros(frame_size - length(frame), 1)];
    end
    
    % 加Hamming窗
    window = hamming(frame_size);
    frame = frame .* window;
    
    % FFT
    frame_fft = fft(frame, fft_size);
    power_spectrum = abs(frame_fft(1:fft_size/2+1)).^2;
    
    % 应用Mel滤波器组
    mel_spectrum = mel_filters * power_spectrum;
    
    % 取对数
    mel_spectrogram(:, i) = log10(mel_spectrum + eps);  % 使用eps避免log(0)
end

% 提取特征（取均值和标准差）
features = [mean(mel_spectrogram, 2); std(mel_spectrogram, 0, 2)];

% 调整到128维
if length(features) > 128
    features = features(1:128);
elseif length(features) < 128
    features = [features; zeros(128 - length(features), 1)];
end

disp('特征提取完成！');
end

%% 辅助函数：创建简化的Mel滤波器组
function mel_filters = create_simple_melfb(num_filters, fft_size, fs)
% 创建简化的Mel滤波器组
num_fft_bins = fft_size/2 + 1;
mel_filters = zeros(num_filters, num_fft_bins);

% 在Mel尺度上均匀分布
low_mel = 0;
high_mel = 2595 * log10(1 + (fs/2)/700);
mel_points = linspace(low_mel, high_mel, num_filters + 2);

% 转换回Hz
hz_points = 700 * (10.^(mel_points/2595) - 1);

% 转换为FFT bin索引
bin_indices = floor(hz_points / (fs/2) * (num_fft_bins-1)) + 1;
bin_indices = max(1, min(num_fft_bins, bin_indices));

% 创建三角形滤波器
for i = 1:num_filters
    left = bin_indices(i);
    center = bin_indices(i+1);
    right = bin_indices(i+2);
    
    % 确保索引有效
    left = max(1, left);
    center = max(1, center);
    right = max(1, min(num_fft_bins, right));
    
    % 创建三角形
    if left <= center
        for k = left:center
            if center ~= left
                mel_filters(i, k) = (k - left) / (center - left);
            end
        end
    end
    
    if center <= right
        for k = center:right
            if right ~= center
                mel_filters(i, k) = (right - k) / (right - center);
            end
        end
    end
end
end
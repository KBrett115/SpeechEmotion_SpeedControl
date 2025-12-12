%% 主程序：语音情绪识别车速控制模拟器
% 版本：MATLAB R2018b
% 功能：实现语音情绪识别，并控制车速

clear; clc; close all;

%% ==================== 1. 参数设置 ====================
disp('=== 语音情绪识别车速控制系统 ===');

% 音频参数
fs = 16000;               % 采样率 16kHz
frame_length = 0.025;     % 帧长 25ms (秒)
frame_shift = 0.010;      % 帧移 10ms (秒)

% 滤波器参数
lp_cutoff = 4000;         % 低通滤波器截止频率 4kHz
butter_cutoff = 7000;     % Butterworth滤波器截止频率 7kHz (确保小于Nyquist频率8kHz)

% PID参数
Kp = 0.8;
Ki = 0.1;
Kd = 0.1;
dt = 0.1;                 % 控制周期 0.1秒 (10Hz)

%% ==================== 2. 加载示例语音 ====================
disp('正在加载语音数据...');

% 没有语音文件，创建一个示例信号
t = 0:1/fs:3;  % 3秒时长
% 创建一个模拟语音信号（包含不同频率成分）
speech_signal = 0.5*sin(2*pi*200*t) + ...
                0.3*sin(2*pi*800*t) + ...
                0.2*sin(2*pi*3000*t) + ...
                0.1*randn(size(t));  % 加入噪声
            
% 从文件加载（需要安装Audio Toolbox）
% [speech_signal, fs] = audioread('demo_data/sample_speech.wav');

%% ==================== 3. 语音预处理 ====================
disp('正在进行语音预处理...');
[processed_signal, time_frames] = preprocess_audio(...
    speech_signal, fs, frame_length, frame_shift, lp_cutoff, butter_cutoff);

%% ==================== 4. 特征提取 ====================
disp('正在提取语音特征...');
[features, mel_spectrogram] = extract_features(...
    processed_signal, fs, frame_length, frame_shift);

%% ==================== 5. 情绪识别 ====================
disp('正在进行情绪识别...');
[emotion_probs, emotion_labels, K_t] = emotion_recognition(features);

% 显示情绪识别结果
emotion_names = {'Happy', 'Angry', 'Sad', 'Neutral'};
for i = 1:length(emotion_probs)
    fprintf('%s: %.2f%%\n', emotion_names{i}, emotion_probs(i)*100);
end
fprintf('情绪系数 K_t = %.3f\n', K_t);

%% ==================== 6. 速度映射 ====================
disp('正在进行速度映射...');
V_ref = speed_mapping(K_t);
fprintf('参考速度 V_ref = %.2f km/h\n', V_ref);

%% ==================== 7. PID速度控制 ====================
disp('正在进行PID速度控制...');
% 模拟车辆响应
simulation_time = 10;  % 模拟10秒
time_vector = 0:dt:simulation_time;

% 假设参考速度保持恒定（实际中会根据实时K_t变化）
V_ref_vector = V_ref * ones(size(time_vector));

% 初始速度
V_actual = zeros(size(time_vector));
V_actual(1) = 30;  % 初始速度30 km/h

% PID控制
for t_idx = 2:length(time_vector)
    V_actual(t_idx) = pid_controller(...
        V_ref_vector(t_idx), V_actual(t_idx-1), Kp, Ki, Kd, dt);
end

%% ==================== 8. 频域分析 ====================
disp('正在进行频域分析...');
% 进行频域分析（计算性能指标）
[gain_margin, phase_margin, bandwidth] = frequency_analysis(...
    V_ref_vector, V_actual, dt);

% 创建频率响应数据（用于绘图）
freq = linspace(0.01, 1, 100);  % 0.01-1Hz范围

% 模拟幅频响应（根据报告中的描述）
% 带宽约0.35Hz，1Hz处衰减超过20dB
mag_response = 1 ./ sqrt(1 + (freq/bandwidth).^4);  % 二阶系统近似
mag_response_dB = 20 * log10(mag_response);

fprintf('系统性能指标：\n');
fprintf('-3 dB带宽: %.3f Hz\n', bandwidth);
fprintf('增益裕度: %.1f dB\n', gain_margin);
fprintf('相位裕度: %.1f 度\n', phase_margin);

% 评估系统稳定性
if phase_margin > 45 && gain_margin > 10
    fprintf('系统状态: 稳定 ?\n');
elseif phase_margin > 30 && gain_margin > 6
    fprintf('系统状态: 基本稳定 ?\n');
else
    fprintf('系统状态: 可能不稳定 ?\n');
end

%% ==================== 9. 结果可视化 ====================
disp('正在生成可视化结果...');

figure('Position', [100, 100, 1200, 800]);

% 子图1：原始语音信号
subplot(3, 3, 1);
plot((0:length(speech_signal)-1)/fs, speech_signal);
xlabel('时间 (秒)');
ylabel('幅度');
title('原始语音信号');
grid on;

% 子图2：Mel谱图
subplot(3, 3, 2);
imagesc(mel_spectrogram);
colorbar;
xlabel('帧数');
ylabel('Mel频带');
title('Log-Mel谱图');
axis xy;

% 子图3：情绪概率分布
subplot(3, 3, 3);
bar(emotion_probs);
set(gca, 'XTickLabel', emotion_names);
ylabel('概率');
title('情绪识别结果');
ylim([0 1]);
grid on;

% 子图4：情绪系数变化
subplot(3, 3, 4);
plot(1:length(K_t), K_t, 'b-o', 'LineWidth', 1.5);
xlabel('时间帧');
ylabel('K_t');
title('情绪系数变化');
grid on;

% 子图5：速度映射函数
subplot(3, 3, 5);
K_test = 0:0.01:1;
V_test = 30 + 70./(1 + exp(-5*(K_test-0.5)));
plot(K_test, V_test, 'r-', 'LineWidth', 2);
hold on;
plot(K_t, V_ref, 'bo', 'MarkerSize', 10, 'MarkerFaceColor', 'b');
xlabel('情绪系数 K_t');
ylabel('参考速度 (km/h)');
title('速度映射函数');
grid on;
legend('Sigmoid函数', '当前点', 'Location', 'best');

% 子图6：PID控制响应
subplot(3, 3, 6);
plot(time_vector, V_ref_vector, 'r--', 'LineWidth', 2);
hold on;
plot(time_vector, V_actual, 'b-', 'LineWidth', 2);
xlabel('时间 (秒)');
ylabel('速度 (km/h)');
title('PID速度控制响应');
legend('参考速度', '实际速度', 'Location', 'best');
grid on;

% 子图7：频域响应（修改这部分）
subplot(3, 3, 7:9);
semilogx(freq, mag_response_dB, 'b-', 'LineWidth', 2);
hold on;

% 标记-3 dB带宽
idx_3db = find(mag_response_dB <= -3, 1);
if ~isempty(idx_3db)
    plot([freq(idx_3db), freq(idx_3db)], [-40, mag_response_dB(idx_3db)], ...
        'r--', 'LineWidth', 1.5);
    plot(freq(idx_3db), mag_response_dB(idx_3db), 'ro', ...
        'MarkerSize', 8, 'MarkerFaceColor', 'r');
    text(freq(idx_3db)+0.02, -10, sprintf('-3 dB: %.2f Hz', freq(idx_3db)), ...
        'Color', 'r', 'FontSize', 10);
end

% 标记1Hz处的衰减
idx_1hz = find(freq >= 1, 1);
if ~isempty(idx_1hz) && idx_1hz <= length(mag_response_dB)
    attenuation = mag_response_dB(idx_1hz);
    plot(freq(idx_1hz), attenuation, 'gs', ...
        'MarkerSize', 8, 'MarkerFaceColor', 'g');
    text(freq(idx_1hz)+0.02, attenuation+5, ...
        sprintf('%.1f dB @ 1Hz', attenuation), 'Color', 'g', 'FontSize', 10);
end

xlabel('频率 (Hz)', 'FontSize', 11);
ylabel('幅度 (dB)', 'FontSize', 11);
title(sprintf('系统频率响应 (带宽=%.2f Hz)', bandwidth), 'FontSize', 12);
grid on;
xlim([0.01, 2]);  % 稍微扩展频率范围
ylim([-40, 10]);

% 添加增益裕度和相位裕度标注
text(0.015, -25, sprintf('增益裕度: %.1f dB', gain_margin), ...
    'Color', 'b', 'FontSize', 9, 'BackgroundColor', 'w');
text(0.015, -30, sprintf('相位裕度: %.1f°', phase_margin), ...
    'Color', 'b', 'FontSize', 9, 'BackgroundColor', 'w');

% 添加稳定性评估
if phase_margin > 45 && gain_margin > 10
    stability_color = 'g';
    stability_text = '系统稳定';
elseif phase_margin > 30 && gain_margin > 6
    stability_color = [0.8, 0.8, 0];  % 黄色
    stability_text = '基本稳定';
else
    stability_color = 'r';
    stability_text = '可能不稳定';
end

text(0.5, -15, stability_text, ...
    'Color', stability_color, 'FontSize', 10, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center', 'BackgroundColor', 'w');

legend('幅频响应', '-3 dB带宽', '-3 dB点', '1Hz衰减', 'Location', 'best');
%% ==================== 10. 总结输出 ====================
disp(' ');
disp('========== 系统性能总结 ==========');
fprintf('情绪状态: %s\n', emotion_labels);
fprintf('最终车速: %.1f km/h\n', V_actual(end));
fprintf('系统稳定时间: %.1f 秒\n', find(abs(V_actual - V_ref) < 0.5, 1)*dt);
fprintf('最大超调量: %.1f%%\n', max((V_actual - V_ref)/V_ref*100));

disp(' ');
disp('完成！！！');
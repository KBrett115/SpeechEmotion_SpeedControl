function plot_frequency_response()
%% 绘制频率响应图
% 从工作空间获取数据并绘制

% 检查数据是否存在
if ~evalin('base', 'exist(''freq_response_data'', ''var'')')
    error('未找到频域响应数据，请先运行frequency_analysis函数');
end

% 获取数据
data = evalin('base', 'freq_response_data');

freq = data.freq;
mag_dB = data.mag_dB;
bandwidth = data.bandwidth;
gain_margin = data.gain_margin;
phase_margin = data.phase_margin;

% 创建图形
figure('Position', [100, 100, 800, 500]);

% 绘制幅频响应
subplot(2, 1, 1);
semilogx(freq(2:end), mag_dB(2:end), 'b-', 'LineWidth', 2);
hold on;

% 标记-3 dB点
[~, idx_3db] = min(abs(mag_dB(2:end) - (max(mag_dB(2:end)) - 3)));
freq_3db = freq(idx_3db + 1);
mag_3db = mag_dB(idx_3db + 1);

plot([freq_3db, freq_3db], [-40, mag_3db], 'r--', 'LineWidth', 1.5);
plot(freq_3db, mag_3db, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');

% 标记增益裕度
[~, idx_gm] = min(abs(data.phase(2:end) + 180));
if ~isempty(idx_gm) && idx_gm < length(mag_dB)
    freq_gm = freq(idx_gm + 1);
    mag_gm = mag_dB(idx_gm + 1);
    plot(freq_gm, mag_gm, 'gs', 'MarkerSize', 8, 'MarkerFaceColor', 'g');
    text(freq_gm, mag_gm + 3, sprintf('GM=%.1f dB', gain_margin), ...
        'Color', 'g', 'FontSize', 10);
end

xlabel('频率 (Hz)', 'FontSize', 12);
ylabel('幅度 (dB)', 'FontSize', 12);
title('系统幅频响应', 'FontSize', 14);
grid on;
xlim([0.01, 1]);  % 根据报告中的0.01-1Hz范围
ylim([-40, 20]);

% 添加图例和标注
legend('幅频响应', '-3 dB带宽', '-3 dB点', '增益裕度点', 'Location', 'best');

% 添加性能指标文本
text(0.02, -25, sprintf('-3 dB带宽: %.3f Hz', bandwidth), ...
    'Color', 'r', 'FontSize', 10, 'BackgroundColor', 'w');
text(0.02, -30, sprintf('增益裕度: %.1f dB', gain_margin), ...
    'Color', 'g', 'FontSize', 10, 'BackgroundColor', 'w');

% 绘制相频响应
subplot(2, 1, 2);
semilogx(freq(2:end), data.phase(2:end), 'r-', 'LineWidth', 2);
hold on;

% 标记相位裕度
[~, idx_pm] = min(abs(mag_dB(2:end)));
if ~isempty(idx_pm) && idx_pm < length(data.phase)
    freq_pm = freq(idx_pm + 1);
    phase_pm = data.phase(idx_pm + 1);
    plot(freq_pm, phase_pm, 'mo', 'MarkerSize', 8, 'MarkerFaceColor', 'm');
    plot([freq_pm, freq_pm], [-180, phase_pm], 'm--', 'LineWidth', 1.5);
    text(freq_pm, phase_pm + 10, sprintf('PM=%.1f°', phase_margin), ...
        'Color', 'm', 'FontSize', 10);
end

% 绘制-180°参考线
plot([freq(2), freq(end)], [-180, -180], 'k--', 'LineWidth', 1);

xlabel('频率 (Hz)', 'FontSize', 12);
ylabel('相位 (度)', 'FontSize', 12);
title('系统相频响应', 'FontSize', 14);
grid on;
xlim([0.01, 1]);
ylim([-270, 0]);

% 添加系统稳定性评估
if phase_margin > 45 && gain_margin > 10
    stability = '稳定';
    color = 'g';
elseif phase_margin > 30 && gain_margin > 6
    stability = '基本稳定';
    color = 'y';
else
    stability = '可能不稳定';
    color = 'r';
end

sgtitle(sprintf('系统频率响应分析 - 系统状态: %s', stability), ...
    'FontSize', 16, 'Color', color);
end
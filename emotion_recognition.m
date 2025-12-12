function [emotion_probs, emotion_label, K_t] = emotion_recognition(features)
%% 情绪识别（简化版）
% 注意：真实项目需要训练好的CNN-LSTM模型
% 这里使用一个简化的替代方案

disp('  使用简化情绪识别模型...');

% 由于没有训练好的深度学习模型，我们使用一个模拟的神经网络
% 在实际项目中，这里应该加载预训练的模型

% 模拟一个简单的神经网络层
hidden_weights = randn(64, 128) * 0.1;
hidden_bias = randn(64, 1) * 0.1;
output_weights = randn(4, 64) * 0.1;
output_bias = randn(4, 1) * 0.1;

% 前向传播
hidden_layer = tanh(hidden_weights * features + hidden_bias);
output_layer = output_weights * hidden_layer + output_bias;

% Softmax激活函数
exp_output = exp(output_layer - max(output_layer));
emotion_probs = exp_output / sum(exp_output);

% 确定主要情绪
[~, emotion_idx] = max(emotion_probs);
emotion_names = {'Happy', 'Angry', 'Sad', 'Neutral'};
emotion_label = emotion_names{emotion_idx};

% 计算情绪系数 K_t（根据中期报告中的公式）
% K_t = 0.2*p_happy + 0.5*p_angry + 0.2*p_sad + 0.1*p_neutral
weights = [0.2, 0.5, 0.2, 0.1];
K_t = dot(weights, emotion_probs);

% 添加一些随机变化以模拟实时情绪变化
K_t = K_t + 0.05 * (rand() - 0.5);  % 使用均匀分布，幅度更小
K_t = max(0.05, min(0.95, K_t));    % 避免太接近边界

disp('情绪识别完成！');
end
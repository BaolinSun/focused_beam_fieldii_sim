function plot_multichannel_rf(rf_line, t_start_s, fs_hz, scan_angle_deg, line_idx, output_png)
%PLOT_MULTICHANNEL_RF Save multichannel RF waveform plot for one scan line.

[num_samples, num_channels] = size(rf_line);
time_us = ((0:num_samples-1)' ./ fs_hz + t_start_s) * 1e6;

channels_to_plot = unique(round(linspace(1, num_channels, 8)));

fig = figure('Visible', 'off', 'Color', 'w');
hold on;

for k = 1:numel(channels_to_plot)
    ch = channels_to_plot(k);
    wave = rf_line(:, ch);
    wave = wave ./ (max(abs(wave)) + eps);
    plot(time_us, wave + (k - 1) * 2.0, 'LineWidth', 1.0);
end

hold off;
grid on;
xlabel('Time [us]');
ylabel('Normalized RF + offset');
title(sprintf('Multichannel RF (line %d, angle %.2f deg)', line_idx, scan_angle_deg));

exportgraphics(fig, output_png, 'Resolution', 200);
close(fig);
end

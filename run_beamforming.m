% run_beamforming.m
% Stage 2: DAS beamforming and B-mode generation from saved raw RF data.

clear;
clc;

cfg = config_project();
addpath(cfg.paths.functions_dir);

ensure_project_dirs(cfg);

if ~isfile(cfg.paths.rf_mat)
    error('Raw RF data not found: %s. Run run_simulation.m first.', cfg.paths.rf_mat);
end

rf = load(cfg.paths.rf_mat);
required_fields = {'rf_data', 't_start', 'scan_angles', 'scatterer_positions', 'config', 'element_x_m'};
for i = 1:numel(required_fields)
    if ~isfield(rf, required_fields{i})
        error('Missing field in rf_data.mat: %s', required_fields{i});
    end
end

bf = das_beamform_fan(rf.rf_data, rf.t_start, rf.scan_angles, rf.element_x_m, rf.config);

line_idx = min(max(cfg.visualization.line_to_plot, 1), numel(rf.scan_angles));
rf_line_png = fullfile(cfg.paths.results_dir, sprintf('rf_multichannel_line%02d.png', line_idx));
plot_multichannel_rf(rf.rf_data(:, :, line_idx), rf.t_start(line_idx), rf.config.system.fs_hz, rf.scan_angles(line_idx), line_idx, rf_line_png);

fig_polar = figure('Visible', 'off', 'Color', 'w');
imagesc(bf.r_axis_m * 1e3, bf.scan_angles_deg, bf.polar_db, [-cfg.imaging.dynamic_range_db, 0]);
axis tight;
colormap(gray(256));
colorbar;
xlabel('Depth [mm]');
ylabel('Scan angle [deg]');
title('Point-Scatterer Fan Image (Polar DAS)');
exportgraphics(fig_polar, cfg.paths.polar_png, 'Resolution', 200);
close(fig_polar);

fig_cart = figure('Visible', 'off', 'Color', 'w');
imagesc(bf.x_axis_m * 1e3, bf.z_axis_m * 1e3, bf.cart_db, [-cfg.imaging.dynamic_range_db, 0]);
set(gca, 'YDir', 'reverse');
axis image;
colormap(gray(256));
colorbar;
xlabel('Lateral x [mm]');
ylabel('Depth z [mm]');
title('Focused Beam B-mode (DAS)');
exportgraphics(fig_cart, cfg.paths.bmode_png, 'Resolution', 200);
close(fig_cart);

save(cfg.paths.bmode_mat, 'bf', '-v7.3');

fprintf('Saved RF line plot    : %s\n', rf_line_png);
fprintf('Saved polar image     : %s\n', cfg.paths.polar_png);
fprintf('Saved B-mode PNG      : %s\n', cfg.paths.bmode_png);
fprintf('Saved B-mode MAT      : %s\n', cfg.paths.bmode_mat);

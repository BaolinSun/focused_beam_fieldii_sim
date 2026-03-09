% run_simulation.m
% Stage 1: Field II simulation for raw channel RF data only.

clear;
clc;

cfg = config_project();
addpath(cfg.paths.functions_dir);

ensure_project_dirs(cfg);
rng(cfg.random.seed, 'twister');

[scatterer_positions, scatterer_amplitudes, scatterer_meta] = generate_cross_scatterers(cfg);
plot_scatterers_layout(scatterer_positions, cfg);

rf = simulate_fieldii_rf(cfg, scatterer_positions, scatterer_amplitudes);
rf.scatterer_meta = scatterer_meta;

save(cfg.paths.rf_mat, '-struct', 'rf', '-v7.3');

fprintf('Saved raw channel data: %s\n', cfg.paths.rf_mat);
fprintf('Saved scatterer plot  : %s\n', cfg.paths.scatterers_png);

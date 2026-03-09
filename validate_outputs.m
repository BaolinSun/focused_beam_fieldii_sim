% validate_outputs.m
% Validate generated artifacts and core dimensions for focused_beam_fieldii_64_v2.

clear;
clc;

cfg = config_project();

if ~isfile(cfg.paths.rf_mat)
    error('Missing raw RF MAT: %s. Run run_simulation first.', cfg.paths.rf_mat);
end

rf = load(cfg.paths.rf_mat);

required_rf_fields = {'rf_data', 't_start', 'scan_angles', 'scatterer_positions', 'config'};
for i = 1:numel(required_rf_fields)
    f = required_rf_fields{i};
    if ~isfield(rf, f)
        error('rf_data.mat missing required field: %s', f);
    end
end

[num_samples, num_rx, num_lines] = size(rf.rf_data);

assert(num_rx == 64, 'Expected 64 RX elements, got %d.', num_rx);
assert(num_lines == 64, 'Expected 64 scan lines, got %d.', num_lines);
assert(numel(rf.scan_angles) == 64, 'Expected 64 scan angles, got %d.', numel(rf.scan_angles));
assert(abs(min(rf.scan_angles) - (-45)) < 1e-9, 'scan_angles min is not -45 deg.');
assert(abs(max(rf.scan_angles) - 45) < 1e-9, 'scan_angles max is not 45 deg.');
assert(numel(rf.t_start) == 64, 'Expected 64 t_start values, got %d.', numel(rf.t_start));
assert(size(rf.scatterer_positions, 2) == 3, 'scatterer_positions must be N x 3.');

fprintf('RF data check passed.\n');
fprintf('  rf_data size: [%d, %d, %d]\n', num_samples, num_rx, num_lines);
fprintf('  scan angle range: [%.2f, %.2f] deg\n', min(rf.scan_angles), max(rf.scan_angles));
fprintf('  scatterers: %d\n', size(rf.scatterer_positions, 1));

if ~isfile(cfg.paths.bmode_mat) || ~isfile(cfg.paths.bmode_png)
    error('Missing B-mode outputs. Run run_beamforming first.');
end

fprintf('B-mode outputs check passed.\n');
fprintf('  %s\n', cfg.paths.bmode_mat);
fprintf('  %s\n', cfg.paths.bmode_png);


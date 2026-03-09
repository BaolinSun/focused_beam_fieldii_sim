function rf = simulate_fieldii_rf(cfg, scatterer_positions, scatterer_amplitudes)
%SIMULATE_FIELDII_RF Simulate raw channel RF data with Field II.
% Output rf_data dimensions: [num_samples, num_rx_elements, num_lines].

if nargin < 3
    error('simulate_fieldii_rf requires cfg, scatterer_positions, and scatterer_amplitudes.');
end

if exist('field_init', 'file') ~= 2 && isfolder(cfg.paths.fieldii_dir)
    addpath(cfg.paths.fieldii_dir);
end

if exist('field_init', 'file') ~= 2
    error('Field II is unavailable. Check cfg.paths.fieldii_dir: %s', cfg.paths.fieldii_dir);
end

c = cfg.acoustic.c_m_per_s;
fs = cfg.system.fs_hz;
fc = cfg.system.fc_hz;
frac_bw = cfg.pulse.fractional_bw_6db;

num_elements = cfg.transducer.num_elements;
pitch_m = cfg.transducer.pitch_m;
width_m = cfg.transducer.width_m;
height_m = cfg.transducer.height_m;
kerf_m = cfg.transducer.kerf_m;

angles_deg = cfg.scan.angles_deg;
angles_rad = deg2rad(angles_deg(:));
num_lines = numel(angles_rad);

% Element center coordinates along x axis.
element_x_m = ((0:num_elements-1) - (num_elements - 1) / 2) .* pitch_m;

[impulse, ~] = gaussian_impulse_from_bw(fs, fc, frac_bw, cfg.pulse.impulse_sigma_factor);
excitation = toneburst_hanning(fc, fs, cfg.pulse.tx_cycles);

th = [];
rh = [];
field_inited = false;

try
    field_init(-1);
    field_inited = true;

    set_sampling(fs);
    set_field('c', c);
    set_field('show_times', 0);

    th = xdc_linear_array(num_elements, width_m, height_m, kerf_m, ...
        cfg.transducer.sub_x, cfg.transducer.sub_y, [0, 0, cfg.scan.focus_depth_m]);
    rh = xdc_linear_array(num_elements, width_m, height_m, kerf_m, ...
        cfg.transducer.sub_x, cfg.transducer.sub_y, [0, 0, 0]);

    xdc_impulse(th, impulse);
    xdc_impulse(rh, impulse);
    xdc_excitation(th, excitation);

    xdc_apodization(th, 0, ones(1, num_elements));
    xdc_apodization(rh, 0, ones(1, num_elements));

    rf_cell = cell(1, num_lines);
    t_start = zeros(num_lines, 1);

    z_focus = cfg.scan.focus_depth_m;

    for line_idx = 1:num_lines
        theta = angles_rad(line_idx);

        % Focus point for this steering direction (fan scan focused transmit).
        focus_point = [z_focus * sin(theta), 0, z_focus * cos(theta)];

        dist_to_focus = sqrt((element_x_m - focus_point(1)).^2 + focus_point(3).^2);
        tx_delay = (max(dist_to_focus) - dist_to_focus) ./ c;

        xdc_focus_times(th, 0, tx_delay);
        xdc_focus_times(rh, 0, zeros(1, num_elements));

        [rf_line, t_line] = calc_scat_multi(th, rh, scatterer_positions, scatterer_amplitudes);

        rf_cell{line_idx} = rf_line;
        t_start(line_idx) = t_line;

        fprintf('Field II line %d/%d completed (samples=%d).\n', line_idx, num_lines, size(rf_line, 1));
    end

    num_samples_max = max(cellfun(@(x) size(x, 1), rf_cell));
    rf_data = zeros(num_samples_max, num_elements, num_lines);

    for line_idx = 1:num_lines
        rf_line = rf_cell{line_idx};
        rf_data(1:size(rf_line, 1), :, line_idx) = rf_line;
    end

    rf = struct();
    rf.rf_data = rf_data;
    rf.rf_data_cell = rf_cell;
    rf.t_start = t_start;
    rf.scan_angles = angles_deg;
    rf.scatterer_positions = scatterer_positions;
    rf.scatterer_amplitudes = scatterer_amplitudes;
    rf.element_x_m = element_x_m(:);
    rf.config = cfg;

    rf.data_dimensions = struct();
    rf.data_dimensions.rf_data = '[num_samples, num_rx_elements, num_lines]';
    rf.data_dimensions.t_start = '[num_lines, 1]';
    rf.data_dimensions.scan_angles = '[1, num_lines] in deg';
    rf.data_dimensions.scatterer_positions = '[num_scatterers, 3] in meters as [x, y, z]';

catch err
    cleanup_fieldii_handles(th, rh, field_inited);
    rethrow(err);
end

cleanup_fieldii_handles(th, rh, field_inited);
end

function cleanup_fieldii_handles(th, rh, field_inited)
if ~isempty(th)
    try
        xdc_free(th);
    catch
    end
end

if ~isempty(rh)
    try
        xdc_free(rh);
    catch
    end
end

if field_inited
    try
        field_end;
    catch
    end
end
end

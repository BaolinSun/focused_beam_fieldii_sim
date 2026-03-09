function bf = das_beamform_fan(rf_data, t_start, scan_angles_deg, element_x_m, cfg)
%DAS_BEAMFORM_FAN Baseline DAS beamforming for focused fan-scan RF channel data.

c = cfg.acoustic.c_m_per_s;
fs = cfg.system.fs_hz;

angles_rad = deg2rad(scan_angles_deg(:));
num_lines = numel(angles_rad);
r_axis_m = (cfg.imaging.z_min_m : cfg.imaging.r_step_m : cfg.imaging.z_max_m).';
num_r = numel(r_axis_m);

[num_samples, num_elements, num_lines_data] = size(rf_data);
if num_lines_data ~= num_lines
    error('rf_data line dimension (%d) does not match scan angles (%d).', num_lines_data, num_lines);
end

if numel(element_x_m) ~= num_elements
    error('Number of element_x_m entries (%d) does not match rf_data channels (%d).', numel(element_x_m), num_elements);
end

element_x_m = element_x_m(:);
apod = build_apodization(num_elements, cfg.beamforming.rx_apodization);

polar_rf = zeros(num_lines, num_r);
polar_env = zeros(num_lines, num_r);

sample_axis = (1:num_samples).';
z_focus = cfg.scan.focus_depth_m;

for line_idx = 1:num_lines
    theta = angles_rad(line_idx);
    rf_line = double(rf_data(:, :, line_idx));

    x_pts = r_axis_m .* sin(theta);
    z_pts = r_axis_m .* cos(theta);

    focus_x = z_focus * sin(theta);
    focus_z = z_focus * cos(theta);
    dist_to_focus = sqrt((element_x_m - focus_x).^2 + focus_z.^2);
    tx_delay = (max(dist_to_focus) - dist_to_focus) ./ c;

    tx_time = inf(num_r, 1);
    for tx_idx = 1:num_elements
        path_time = tx_delay(tx_idx) + sqrt((x_pts - element_x_m(tx_idx)).^2 + z_pts.^2) ./ c;
        tx_time = min(tx_time, path_time);
    end

    line_sum = zeros(num_r, 1);

    for rx_idx = 1:num_elements
        rx_time = sqrt((x_pts - element_x_m(rx_idx)).^2 + z_pts.^2) ./ c;
        total_time = tx_time + rx_time;

        sample_idx = (total_time - t_start(line_idx)) .* fs + 1;
        delayed = interp1(sample_axis, rf_line(:, rx_idx), sample_idx, ...
            cfg.beamforming.interp_method, cfg.beamforming.out_of_range_fill);

        line_sum = line_sum + apod(rx_idx) .* delayed;
    end

    polar_rf(line_idx, :) = line_sum.';

    if exist('hilbert', 'file') == 2
        polar_env(line_idx, :) = abs(hilbert(line_sum)).';
    else
        polar_env(line_idx, :) = abs(line_sum).';
    end
end

polar_env = polar_env ./ (max(polar_env(:)) + eps);
polar_db = 20 * log10(max(polar_env, eps));
polar_db = polar_db - max(polar_db(:));
polar_db(polar_db < -cfg.imaging.dynamic_range_db) = -cfg.imaging.dynamic_range_db;

[x_axis_m, z_axis_m, cart_env, cart_db] = scan_convert_polar_to_cartesian(angles_rad, r_axis_m, polar_env, cfg);

bf = struct();
bf.r_axis_m = r_axis_m;
bf.scan_angles_deg = scan_angles_deg(:).';
bf.scan_angles_rad = angles_rad(:).';
bf.polar_rf = polar_rf;
bf.polar_env = polar_env;
bf.polar_db = polar_db;
bf.x_axis_m = x_axis_m;
bf.z_axis_m = z_axis_m;
bf.cart_env = cart_env;
bf.cart_db = cart_db;
end

function apod = build_apodization(num_elements, mode)
switch lower(mode)
    case 'hanning'
        apod = hanning(num_elements);
    case 'uniform'
        apod = ones(num_elements, 1);
    otherwise
        error('Unsupported apodization mode: %s', mode);
end

apod = apod ./ max(apod);
end

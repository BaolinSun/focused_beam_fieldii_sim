function [scatterer_positions, scatterer_amplitudes, scatterer_meta] = generate_cross_scatterers(cfg)
%GENERATE_CROSS_SCATTERERS Build cross-shaped point scatterers for PSF testing.

if ~cfg.phantom.cross.enabled
    scatterer_positions = zeros(0, 3);
    scatterer_amplitudes = zeros(0, 1);
    scatterer_meta = struct('num_scatterers', 0);
    return;
end

cross_cfg = cfg.phantom.cross;

axial_x = cross_cfg.axial_line.x_m .* ones(numel(cross_cfg.axial_line.z_list_m), 1);
axial_y = cross_cfg.y_m .* ones(numel(cross_cfg.axial_line.z_list_m), 1);
axial_z = cross_cfg.axial_line.z_list_m(:);
axial_pos = [axial_x, axial_y, axial_z];

lat_x = cross_cfg.lateral_line.x_list_m(:);
lat_y = cross_cfg.y_m .* ones(numel(lat_x), 1);
lat_z = cross_cfg.lateral_line.z_m .* ones(numel(lat_x), 1);
lateral_pos = [lat_x, lat_y, lat_z];

all_pos = unique([axial_pos; lateral_pos], 'rows', 'stable');

in_bounds = all_pos(:, 1) >= cfg.imaging.x_min_m & all_pos(:, 1) <= cfg.imaging.x_max_m & ...
            all_pos(:, 3) >= cfg.imaging.z_min_m & all_pos(:, 3) <= cfg.imaging.z_max_m;

scatterer_positions = all_pos(in_bounds, :);
scatterer_amplitudes = cross_cfg.amplitude .* ones(size(scatterer_positions, 1), 1);

scatterer_meta = struct();
scatterer_meta.pattern = 'cross';
scatterer_meta.num_scatterers = size(scatterer_positions, 1);
scatterer_meta.axial_points_configured = numel(cross_cfg.axial_line.z_list_m);
scatterer_meta.lateral_points_configured = numel(cross_cfg.lateral_line.x_list_m);
scatterer_meta.scatterer_positions_m = scatterer_positions;
end

function [x_axis_m, z_axis_m, cart_env, cart_db] = scan_convert_polar_to_cartesian(scan_angles_rad, r_axis_m, polar_env, cfg)
%SCAN_CONVERT_POLAR_TO_CARTESIAN Convert polar fan data to Cartesian image.

x_axis_m = cfg.imaging.x_min_m : cfg.imaging.dx_m : cfg.imaging.x_max_m;
z_axis_m = cfg.imaging.z_min_m : cfg.imaging.dz_m : cfg.imaging.z_max_m;

[xx, zz] = meshgrid(x_axis_m, z_axis_m);
theta_query = atan2(xx, zz);
r_query = hypot(xx, zz);

if size(polar_env, 1) ~= numel(scan_angles_rad)
    error('polar_env first dimension must match number of scan angles.');
end
if size(polar_env, 2) ~= numel(r_axis_m)
    error('polar_env second dimension must match number of radial samples.');
end

F = griddedInterpolant({scan_angles_rad(:), r_axis_m(:)}, double(polar_env), 'linear', 'none');
cart_env = F(theta_query, r_query);

outside = theta_query < min(scan_angles_rad) | theta_query > max(scan_angles_rad) | ...
          r_query < min(r_axis_m) | r_query > max(r_axis_m);
cart_env(outside) = 0;
cart_env(~isfinite(cart_env)) = 0;
cart_env = max(cart_env, eps);

cart_db = 20 * log10(cart_env);
cart_db = cart_db - max(cart_db(:));
cart_db(cart_db < -cfg.imaging.dynamic_range_db) = -cfg.imaging.dynamic_range_db;
end

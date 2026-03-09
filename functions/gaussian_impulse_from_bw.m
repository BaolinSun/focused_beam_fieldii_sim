function [impulse, t] = gaussian_impulse_from_bw(fs_hz, f0_hz, frac_bw_6db, sigma_factor)
%GAUSSIAN_IMPULSE_FROM_BW Build Gaussian-modulated sinusoid for target -6 dB bandwidth.

bw_hz = frac_bw_6db * f0_hz;
delta_f = bw_hz / 2;
sigma_f = delta_f / sqrt(2 * log(2));
sigma_t = 1 / (2 * pi * sigma_f);

t = (-sigma_factor * sigma_t : 1 / fs_hz : sigma_factor * sigma_t);
impulse = exp(-(t .^ 2) ./ (2 * sigma_t ^ 2)) .* sin(2 * pi * f0_hz * t);

impulse = impulse - mean(impulse);
impulse = impulse ./ (max(abs(impulse)) + eps);
end

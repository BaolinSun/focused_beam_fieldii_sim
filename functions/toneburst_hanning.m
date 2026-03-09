function tx = toneburst_hanning(fc_hz, fs_hz, num_cycles)
%TONEBURST_HANNING Build a Hanning-windowed toneburst excitation.

t = 0 : 1 / fs_hz : num_cycles / fc_hz;
tx = sin(2 * pi * fc_hz * t);
win = hanning(numel(tx)).';
tx = tx .* win;

if any(tx)
    tx = tx ./ max(abs(tx));
end
end

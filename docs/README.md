# focused_beam_fieldii_64_v2

Field II simulation project for 1D linear-array focused-beam fan-scan imaging.

## What this project outputs

1. Raw channel RF data before beamforming (`data/rf_data.mat`)
2. DAS beamforming result and B-mode image (`results/bmode_fan.mat`, `results/bmode_fan.png`)
3. Intermediate plots:
   - Scatterer layout (`results/scatterers_layout.png`)
   - One multichannel RF line plot (`results/rf_multichannel_lineXX.png`)
   - Polar fan image (`results/point_scatterers_polar.png`)

## Run order

1. Start MATLAB and change to this folder:
   - `cd('D:/MyProjects/matlab/focused_beam_fieldii_64_v2')`
2. Run simulation stage first:
   - `run_simulation`
3. Run beamforming stage second:
   - `run_beamforming`

Optional one-click chain:
- `run_all`

## Fixed parameters used (as required)

- Array: 1D linear, 64 elements
- Pitch: 0.254 mm
- Center frequency: 3 MHz
- Sampling frequency: 25 MHz
- Fractional bandwidth (-6 dB): 80%
- Focus depth: 80 mm
- Fan angles: -45 deg to +45 deg
- Number of scan lines: 64
- Max imaging depth: 150 mm

## Default supplementary parameters (centralized in `config_project.m`)

- Speed of sound: `1540 m/s`
- Kerf: `0.1 * pitch`
- Width: `pitch - kerf`
- Element height: `5 mm`
- Transmit cycles: `2` (Hanning-windowed toneburst)
- Min imaging depth: `10 mm`
- Time window: `2*z_max/c + margin`
- Dynamic range: `60 dB`
- Envelope: `abs(hilbert(.))`
- Log compression: `20*log10(.)`

## Device specification notes

- Sensitivity: `-58.72 dB`
- Damping: `50 Ohm`

These are retained as device metadata.
This implementation does not force an incorrect electrical-equivalent mapping in Field II.
Main simulation modeling is based on geometry, center frequency, bandwidth, excitation, and impulse response.

## RF MAT structure (`data/rf_data.mat`)

- `rf_data`: `[num_samples, num_rx_elements, num_lines]`
- `t_start`: `[num_lines, 1]`
- `scan_angles`: `[1, num_lines]` (deg)
- `scatterer_positions`: `[num_scatterers, 3]` in meters as `[x, y, z]`
- `config`: full config snapshot
- `element_x_m`: element center coordinates
- `data_dimensions`: explicit dimension semantics for saved arrays

## Notes for future algorithm replacement

- Beamforming logic is isolated in `functions/das_beamform_fan.m`.
- You can replace this function with another beamformer while reusing `rf_data.mat` and plotting/saving scripts.

## Beamforming defaults used here

- Delay model: transmit + receive propagation time per imaging point
- Interpolation: `interp1(..., 'linear', 0)`
- Envelope: Hilbert transform magnitude (`abs(hilbert(.))`)
- Log compression: `20*log10(.)`
- Dynamic range clipping: `60 dB`

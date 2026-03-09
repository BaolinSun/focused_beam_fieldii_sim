function cfg = config_project()
%CONFIG_PROJECT Centralized configuration for 64-element focused-beam Field II simulation.
% All values are in SI units unless explicitly noted.

project_dir = fileparts(mfilename('fullpath'));

% Paths
cfg.paths.project_dir = project_dir;
cfg.paths.functions_dir = fullfile(project_dir, 'functions');
cfg.paths.data_dir = fullfile(project_dir, 'data');
cfg.paths.results_dir = fullfile(project_dir, 'results');
cfg.paths.docs_dir = fullfile(project_dir, 'docs');
cfg.paths.fieldii_dir = fullfile(fileparts(project_dir), 'Field_II_ver_3_30_windows');

cfg.paths.rf_mat = fullfile(cfg.paths.data_dir, 'rf_data.mat');
cfg.paths.bmode_mat = fullfile(cfg.paths.results_dir, 'bmode_fan.mat');
cfg.paths.bmode_png = fullfile(cfg.paths.results_dir, 'bmode_fan.png');
cfg.paths.polar_png = fullfile(cfg.paths.results_dir, 'point_scatterers_polar.png');
cfg.paths.scatterers_png = fullfile(cfg.paths.results_dir, 'scatterers_layout.png');
cfg.paths.rf_line_png_pattern = fullfile(cfg.paths.results_dir, 'rf_multichannel_line%02d.png');

% Device notes (recorded but not directly mapped to Field II electrical model)
cfg.device.sensitivity_db = -58.72;
cfg.device.damping_ohm = 50;
cfg.device.note = ['Sensitivity and damping are recorded as device specifications only; ', ...
    'this simulation primarily models geometry, center frequency, fractional bandwidth, ', ...
    'excitation, and impulse response in Field II.'];

% Random seed
cfg.random.seed = 20260308;

% Acoustic medium
cfg.acoustic.c_m_per_s = 1540; % Speed of sound [m/s]

% System and pulse
cfg.system.fc_hz = 3e6; % Center frequency [Hz]
cfg.system.fs_hz = 25e6; % Sampling frequency [Hz]
cfg.pulse.fractional_bw_6db = 0.80; % Fractional bandwidth at -6 dB
cfg.pulse.tx_cycles = 2; % Number of transmit toneburst cycles
cfg.pulse.impulse_sigma_factor = 3.0; % Time support factor for Gaussian impulse synthesis

% 1D linear array geometry
cfg.transducer.num_elements = 64; % Number of array elements
cfg.transducer.pitch_m = 0.254e-3; % Pitch [m]
cfg.transducer.kerf_m = 0.10 * cfg.transducer.pitch_m; % Kerf [m]
cfg.transducer.width_m = cfg.transducer.pitch_m - cfg.transducer.kerf_m; % Element width [m]
cfg.transducer.height_m = 5e-3; % Element height [m]
cfg.transducer.sub_x = 1; % Mathematical sub-elements in x
cfg.transducer.sub_y = 5; % Mathematical sub-elements in y

% Focused fan scan
cfg.scan.theta_min_deg = -45; % Fan start angle [deg]
cfg.scan.theta_max_deg = 45; % Fan end angle [deg]
cfg.scan.num_lines = 64; % Number of focused scan lines
cfg.scan.angles_deg = linspace(cfg.scan.theta_min_deg, cfg.scan.theta_max_deg, cfg.scan.num_lines);
cfg.scan.focus_depth_m = 80e-3; % Fixed transmit focal depth [m]

% Imaging region and display
cfg.imaging.z_min_m = 10e-3; % Minimum depth [m]
cfg.imaging.z_max_m = 150e-3; % Maximum depth [m]
cfg.imaging.r_step_m = cfg.acoustic.c_m_per_s / (2 * cfg.system.fs_hz); % Radial sampling [m]
cfg.imaging.dynamic_range_db = 60; % Display dynamic range [dB]
cfg.imaging.lambda_m = cfg.acoustic.c_m_per_s / cfg.system.fc_hz; % Wavelength [m]
cfg.imaging.dx_m = cfg.imaging.lambda_m / 2; % Cartesian lateral step [m]
cfg.imaging.dz_m = cfg.imaging.lambda_m / 2; % Cartesian depth step [m]

max_abs_angle = max(abs([cfg.scan.theta_min_deg, cfg.scan.theta_max_deg]));
cfg.imaging.x_max_m = cfg.imaging.z_max_m * sind(max_abs_angle); % Fan width limit [m]
cfg.imaging.x_min_m = -cfg.imaging.x_max_m;

% Acquisition time window (documented default)
cfg.acquisition.time_margin_s = 20e-6; % Safety margin [s]
cfg.acquisition.time_window_s = 2 * cfg.imaging.z_max_m / cfg.acoustic.c_m_per_s + cfg.acquisition.time_margin_s;

% Cross point-scatterer PSF phantom
cfg.phantom.cross.enabled = true;
cfg.phantom.cross.y_m = 0; % Elevation coordinate [m]
cfg.phantom.cross.amplitude = 1.0; % Relative scatterer amplitude
cfg.phantom.cross.axial_line.x_m = 0; % Lateral coordinate of axial branch [m]
cfg.phantom.cross.axial_line.z_list_m = (20e-3 : 10e-3 : 140e-3); % Axial branch depth list [m]
cfg.phantom.cross.lateral_line.z_m = 40e-3; % Depth of lateral branch [m]
cfg.phantom.cross.lateral_line.x_list_m = (-30e-3 : 10e-3 : 30e-3); % Lateral branch x list [m]

% Beamforming defaults
cfg.beamforming.rx_apodization = 'hanning';
cfg.beamforming.interp_method = 'linear';
cfg.beamforming.out_of_range_fill = 0;

% Visualization defaults
cfg.visualization.line_to_plot = ceil(cfg.scan.num_lines / 2);
end

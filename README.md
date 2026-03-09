# focused_beam_fieldii_64_v2

Field II 仿真工程：64 阵元一维线阵、聚焦波扇扫成像（-45 deg 到 +45 deg，64 条线）。

## 运行顺序

1. 在 MATLAB 中进入工程目录：
   - `cd('D:/MyProjects/matlab/focused_beam_fieldii_64_v2')`
2. 先运行原始数据仿真（仅生成 channel RF）：
   - `run_simulation`
3. 再运行波束形成与成像：
   - `run_beamforming`

可选一键串联：
- `run_all`

## 输出文件

- 原始通道数据：`data/rf_data.mat`
- 中间图像：
  - `results/scatterers_layout.png`
  - `results/rf_multichannel_lineXX.png`
  - `results/point_scatterers_polar.png`
- 最终 B-mode：
  - `results/bmode_fan.png`
  - `results/bmode_fan.mat`

## Field II 路径

- 默认从 `../Field_II_ver_3_30_windows` 加载 Field II（可在 `config_project.m` 修改）。

详细说明见 `docs/README.md`。

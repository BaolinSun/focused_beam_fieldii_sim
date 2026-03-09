function plot_scatterers_layout(scatterer_positions, cfg)
%PLOT_SCATTERERS_LAYOUT Save scatterer position plot.

fig = figure('Visible', 'off', 'Color', 'w');
scatter(scatterer_positions(:, 1) * 1e3, scatterer_positions(:, 3) * 1e3, 45, 'filled');
grid on;
xlabel('Lateral x [mm]');
ylabel('Depth z [mm]');
title('Cross Point Scatterer Layout');
set(gca, 'YDir', 'reverse');
axis equal;

exportgraphics(fig, cfg.paths.scatterers_png, 'Resolution', 200);
close(fig);
end

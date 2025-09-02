function plot_dashboard(data, results, cfg)
%PLOT_DASHBOARD Simple plots to visualize theft and faults.

t = data.t_hr;
N = size(data.I_meter,1);

figure('Name','Electricity Theft Monitoring','Color','w');

%% Plot transformer vs sum of meters
subplot(3,1,1);
plot(t, data.I_transformer, 'b-', 'LineWidth',1.2); hold on;  % blue
plot(t, sum(data.I_meter,1), 'r-', 'LineWidth',1.0);          % red
legend({'I_{transformer} (blue)','\Sigma I_{meter} (red)'}, 'Location','best');
xlabel('Time (hours)'); ylabel('Current (A)');
title('Transformer vs Sum of Meter Currents');

% Mark feeder-theft intervals
for r = 1:size(results.agg.intervals,1)
    x = data.t_hr(results.agg.intervals(r,1):results.agg.intervals(r,2));
    y = ylim; 
    patch([x(1) x(end) x(end) x(1)], ...
          [y(1) y(1) y(2) y(2)], ...
          [1 0 0], 'FaceAlpha',0.15, 'EdgeColor','none'); 
end

%% Plot all houses
subplot(3,1,2);
cols = lines(N);
for h = 1:N
    plot(t, data.I_pole(h,:), 'Color', cols(h,:), 'LineStyle','-'); hold on;
    plot(t, data.I_meter(h,:), 'Color', cols(h,:), 'LineStyle','--');
end
xlabel('Time (hours)'); ylabel('Current (A)');
title('Per-house currents: pole (solid) vs meter (dashed)');

%% Event raster
subplot(3,1,3);
hold on;
set(gca,'YTick',1:N,'YTickLabel',cellstr(num2str((1:N)'))); 
ylim([0 N+1]);
xlabel('Time (hours)'); 
title('Detected events (theft/faults)');

for h = 1:N
    % Theft intervals
    if results.theft(h).has_event
        for r = 1:size(results.theft(h).intervals,1)
            x0 = data.t_hr(results.theft(h).intervals(r,1)); 
            x1 = data.t_hr(results.theft(h).intervals(r,2));
            patch([x0 x1 x1 x0], ...
                  [h-0.4 h-0.4 h+0.4 h+0.4], ...
                  [1 0 0],'FaceAlpha',0.7,'EdgeColor','none'); % red
        end
    end
    
    % Faults
    for e = 1:numel(results.faults(h).events)
        ev = results.faults(h).events(e);
        x0 = data.t_hr(ev.start_min+1); 
        x1 = data.t_hr(ev.end_min+1);

        if strcmp(ev.type,'overload')
            c = [1 0.6 0];   % saffron
        elseif strcmp(ev.type,'short')
            c = [0.2 0.2 0.2]; % dark gray
        elseif strcmp(ev.type,'ground_leak')
            c = [0 0 1];       % blue
        else
            c = [0.5 0.5 0.5];
        end

        patch([x0 x1 x1 x0], ...
              [h-0.4 h-0.4 h+0.4 h+0.4], ...
              c, 'FaceAlpha',0.7,'EdgeColor','none');
    end
end

%% Text-only legend
annotation('textbox', [0.82, 0.2, 0.15, 0.3], ... % position: [x y w h]
    'String', {'theft (red)', ...
               'overload (saffron)', ...
               'short (dark gray)', ...
               'ground leak (blue)'}, ...
    'FitBoxToText','on', ...
    'EdgeColor','none', ...
    'FontSize',9);
end

function agg = aggregator_transformer(data, cfg)
%AGGREGATOR_TRANSFORMER Compare transformer feed vs sum of metered loads.

sum_meters = sum(data.I_meter, 1);
I_trf = data.I_transformer;
diff = I_trf - sum_meters; % unmetered draw + losses

% dynamic tolerance: allow 5% of transformer current + some noise band
w = max(5, round(30/cfg.dt_minutes));
sig = utils.moving_std(diff, w);
tol = 0.05*I_trf + 3*sig + 0.5;

exceed = diff > tol;
ivals = utils.boolean_runs(exceed, max(3, round(10/cfg.dt_minutes)));

agg.intervals = ivals;
agg.score = mean(diff(exceed)./max(tol(exceed),1e-3));
if isempty(agg.score) || isnan(agg.score); agg.score = 0; end

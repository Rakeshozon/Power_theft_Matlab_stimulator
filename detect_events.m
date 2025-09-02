function results = detect_events(data, cfg)
% Compatible version: no categorical/string

theft = detect_theft(data, cfg);
faults = detect_faults(data, cfg);
agg = aggregator_transformer(data, cfg);

T = {};

% Theft rows
for k = 1:numel(theft)
    if theft(k).has_event
        for r = 1:size(theft(k).intervals,1)
            row = {'theft_house', k, theft(k).intervals(r,1), theft(k).intervals(r,2), theft(k).score, theft(k).mode};
            T(end+1,:) = row; %#ok<AGROW>
        end
    end
end

% Fault rows
for k = 1:numel(faults)
    for e = 1:numel(faults(k).events)
        ev = faults(k).events(e);
        row = {char(ev.type), k, ev.start_min, ev.end_min, ev.score, ev.detail};
        T(end+1,:) = row; %#ok<AGROW>
    end
end

% Feeder theft rows
for r = 1:size(agg.intervals,1)
    row = {'theft_feeder', 0, agg.intervals(r,1), agg.intervals(r,2), agg.score, 'DT variance'};
    T(end+1,:) = row; %#ok<AGROW>
end

results.theft  = theft;
results.faults = faults;
results.agg    = agg;
results.events_table = T;

function faults = detect_faults(data, cfg)
%DETECT_FAULTS Detect overload, short-like spikes, and ground/leakage-like events.

N = size(data.I_meter,1);
faults = repmat(struct('events',[]), N, 1);

for h = 1:N
    I = data.I_meter(h,:);

    % Start with an empty struct array instead of []
    events = struct('type', {}, 'start_min', {}, 'end_min', {}, 'score', {}, 'detail', {});

    % Overload: sustained > 1.2 * I_rated
    over = I > (1.2*cfg.I_rated);
    over_int = utils.boolean_runs(over, max(3, round(5/cfg.dt_minutes)));
    for r = 1:size(over_int,1)
        seg = over_int(r,1):over_int(r,2);
        sc = mean(I(seg))/cfg.I_rated;
        events(end+1) = struct('type','overload', ...
            'start_min',over_int(r,1)-1, ...
            'end_min',over_int(r,2)-1, ...
            'score',sc, ...
            'detail','I > 1.2*Irated'); %#ok<AGROW>
    end

    % Short-circuit-like: instantaneous spike > 4 * I_rated
    short_idx = find(I > (4*cfg.I_rated));
    for k = 1:numel(short_idx)
        s = short_idx(k)-1; e = short_idx(k)-1;
        sc = I(short_idx(k))/cfg.I_rated;
        events(end+1) = struct('type','short', ...
            'start_min',s, ...
            'end_min',e, ...
            'score',sc, ...
            'detail','spike > 4*Irated'); %#ok<AGROW>
    end

    % Leakage/Ground-fault-like
    D = abs(data.I_pole(h,:) - data.I_meter(h,:));
    modest = I < 0.4*cfg.I_rated;
    leak = (D > 1.5) & modest;
    leak_int = utils.boolean_runs(leak, max(3, round(15/cfg.dt_minutes)));
    for r = 1:size(leak_int,1)
        seg = leak_int(r,1):leak_int(r,2);
        sc = mean(D(seg));
        events(end+1) = struct('type','ground_leak', ...
            'start_min',leak_int(r,1)-1, ...
            'end_min',leak_int(r,2)-1, ...
            'score',sc, ...
            'detail','>1.5A diff with low load'); %#ok<AGROW>
    end

    faults(h).events = events;
end

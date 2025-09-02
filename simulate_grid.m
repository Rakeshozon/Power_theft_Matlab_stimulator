function data = simulate_grid(cfg)
% Compatible version using old rand seed syntax

rand('seed', cfg.seed);
randn('seed', cfg.seed);

nSteps = cfg.duration_hours*60 / cfg.dt_minutes;
t_min  = (0:nSteps-1)*cfg.dt_minutes;
t_hr   = t_min/60;

N = cfg.N_customers;
I_base = zeros(N, nSteps);
for k = 1:N
    base_level = 3 + 2*rand();
    diurnal    = 4*sin(2*pi*(t_hr-6)/24) + 4;
    noise      = 0.5*randn(1, nSteps);
    I_base(k,:)= max(0, base_level + diurnal + noise);
end

I_pole  = I_base;
I_meter = I_base;

% Overload
if isfield(cfg,'inject') && isfield(cfg.inject,'overload_ids')
    for idx = 1:numel(cfg.inject.overload_ids)
        h  = cfg.inject.overload_ids(idx);
        s0 = cfg.inject.overload_start_min(idx);
        D  = cfg.inject.overload_duration_min(idx);
        s1 = min(s0 + D, nSteps-1);
        seg = s0+1:s1;
        if ~isempty(seg)
            I_meter(h, seg) = I_meter(h, seg) + 0.4*cfg.I_rated + 5;
            I_pole(h, seg) = I_meter(h, seg);
        end
    end
end

% Short spikes
if isfield(cfg,'inject') && isfield(cfg.inject,'short_ids')
    for idx = 1:numel(cfg.inject.short_times_min)
        h = cfg.inject.short_ids( min(idx, numel(cfg.inject.short_ids)) );
        s = cfg.inject.short_times_min(idx);
        s = max(1, min(nSteps, s));
        spike = 5*cfg.I_rated;
        I_meter(h, s) = I_meter(h, s) + spike;
        I_pole(h, s)  = I_meter(h, s);
    end
end

% Leakage
if isfield(cfg,'inject') && isfield(cfg.inject,'leak_ids')
    for idx = 1:numel(cfg.inject.leak_ids)
        h  = cfg.inject.leak_ids(idx);
        s0 = cfg.inject.leak_start_min(idx);
        D  = cfg.inject.leak_duration_min(idx);
        s1 = min(s0 + D, nSteps-1);
        seg = s0+1:s1;
        leak_current = 2 + 0.5*rand();
        I_pole(h, seg) = I_meter(h, seg) + leak_current;
    end
end

% Theft
if isfield(cfg,'inject') && isfield(cfg.inject,'theft_house_ids')
    for idx = 1:numel(cfg.inject.theft_house_ids)
        h  = cfg.inject.theft_house_ids(idx);
        s0 = cfg.inject.theft_start_min(idx);
        D  = cfg.inject.theft_duration_min(idx);
        mode = cfg.inject.theft_mode{idx};
        s1 = min(s0 + D, nSteps-1);
        seg = s0+1:s1;
        if strcmpi(mode,'bypass')
            I_meter(h, seg) = 0.3*I_pole(h, seg);
        elseif strcmpi(mode,'hook')
            I_pole(h, seg) = I_pole(h, seg) + 6;
        end
    end
end

% Noise
I_pole  = I_pole  + 0.1*randn(size(I_pole));
I_meter = I_meter + 0.1*randn(size(I_meter));
I_pole  = max(0, I_pole);
I_meter = max(0, I_meter);

line_loss = 0.02 + 0.01*randn(1, nSteps);
line_loss = max(0, line_loss);
I_transformer = sum(I_pole,1) .* (1 + line_loss);

data.t_min = t_min;
data.t_hr  = t_hr;
data.I_pole = I_pole;
data.I_meter = I_meter;
data.I_transformer = I_transformer;

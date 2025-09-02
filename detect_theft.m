function theft = detect_theft(data, cfg)
%DETECT_THEFT House-level theft detection from |I_pole - I_meter|.

N = size(data.I_pole, 1);

% Parameters
alpha = 0.25;
kstd  = 3;
minPersist = max(3, round(10/cfg.dt_minutes));

theft = repmat(struct('has_event',false,'intervals',[],'score',0,'mode','unknown'), N, 1);

for h = 1:N
    D = abs(data.I_pole(h,:) - data.I_meter(h,:));
    w = max(5, round(30/cfg.dt_minutes));
    sig = utils.moving_std(D, w);
    tol = alpha*(0.05*data.I_pole(h,:) + kstd*sig + 0.5);

    exceed = D > tol;
    ivals = utils.boolean_runs(exceed, minPersist);

    if ~isempty(ivals)
        theft(h).has_event = true;
        theft(h).intervals = ivals;

        % confidence score
        s = mean(D(exceed)./max(tol(exceed),1e-3));
        theft(h).score = s;

        % classify mode
        modes = cell(size(ivals,1),1); 
        for r = 1:size(ivals,1)
            seg = ivals(r,1):ivals(r,2);
            dseg = data.I_pole(h,seg) - data.I_meter(h,seg);
            if mean(dseg) > 0.5
                modes{r} = 'hook_or_leak'; 
            elseif mean(dseg) < -0.5
                modes{r} = 'reverse';     
            else
                modes{r} = 'unknown';
            end
        end
        theft(h).mode = unique(modes);  % still cell array, OK
    end
end
end

classdef utils
    methods (Static)
        function s = moving_std(x, w)
    %MOVING_STD Simple moving std with window w

    % --- FIX: old versions of MATLAB have no isrow ---
    if size(x,1) == 1   % row vector
        x = x(:)';      % ensure row
    elseif size(x,2) == 1  % column vector
        x = x(:)';      % make row
    end

    n = length(x);
    s = zeros(1,n);
    for i = 1:n
        i0 = max(1, i-w+1);
        s(i) = std(x(i0:i));
    end
end

        function ivals = boolean_runs(b, minLen)
            %BOOLEAN_RUNS Return [start end] indices where b is true for >= minLen
            b = logical(b(:)');
            db = diff([false b false]);
            starts = find(db==1);
            ends   = find(db==-1)-1;
            lens = ends - starts + 1;
            keep = lens >= minLen;
            ivals = [starts(keep)' ends(keep)'];
        end
    end
end

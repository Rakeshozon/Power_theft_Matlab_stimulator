function write_events_csv(T, outpath)
%WRITE_EVENTS_CSV Writes events to CSV, supports struct or cell array (old MATLAB compatible)

fid = fopen(outpath, 'w');
if fid < 0, error('Cannot open %s for writing', outpath); end
cleanupObj = onCleanup(@() fclose(fid));

% Header
fprintf(fid, 'event,house_id,start_min,end_min,score,detail\n');

if isstruct(T)
    % Struct array case
    for i = 1:numel(T)
        fprintf(fid, '%s,%d,%d,%d,%.3f,%s\n', ...
            char(T(i).event), ...
            double(T(i).house_id), ...
            double(T(i).start_min), ...
            double(T(i).end_min), ...
            double(T(i).score), ...
            char(T(i).detail));
    end

elseif iscell(T)
    % Cell array case
    for i = 1:size(T,1)
        ev   = T{i,1}; if iscell(ev), ev = ev{1}; end
        hid  = T{i,2}; if iscell(hid), hid = hid{1}; end
        smin = T{i,3}; if iscell(smin), smin = smin{1}; end
        emin = T{i,4}; if iscell(emin), emin = emin{1}; end
        sc   = T{i,5}; if iscell(sc), sc = sc{1}; end
        det  = T{i,6}; if iscell(det), det = det{1}; end

        fprintf(fid, '%s,%d,%d,%d,%.3f,%s\n', ...
            char(ev), double(hid), double(smin), double(emin), double(sc), char(det));
    end
else
    error('Unsupported data type for T. Must be struct array or cell array.');
end

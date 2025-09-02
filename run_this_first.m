% Electricity Theft Monitoring — main script (compat version)
clear; clc; close all;

%% === User Settings ===
cfg.N_customers     = 6;
cfg.dt_minutes      = 1;
cfg.duration_hours  = 12;
cfg.I_rated         = 32;
cfg.V_rms           = 230;
cfg.seed            = 42;

cfg.inject.theft_house_ids    = [2 5];
cfg.inject.theft_start_min    = [120 360];
cfg.inject.theft_duration_min = [120 90];
cfg.inject.theft_mode         = {'bypass','hook'};

cfg.inject.overload_ids       = [3];
cfg.inject.overload_start_min = [200];
cfg.inject.overload_duration_min = [60];

cfg.inject.short_ids          = [4];
cfg.inject.short_times_min    = [180 540];

cfg.inject.leak_ids           = [1];
cfg.inject.leak_start_min     = [480];
cfg.inject.leak_duration_min  = [120];

%% === Simulate time-series ===
data = simulate_grid(cfg);

%% === Detect Events ===
results = detect_events(data, cfg);

%% === Visualize ===
plot_dashboard(data, results, cfg);

%% === Export CSV ===
if ~exist(fullfile(pwd, 'out'), 'dir'), mkdir('out'); end
write_events_csv(results.events_table, fullfile('out','events_log.csv'));

disp('Done. Events table saved to out/events_log.csv');

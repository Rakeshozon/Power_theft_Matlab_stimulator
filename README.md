# Power_theft_Matlab_stimulator
# Electricity Theft Monitoring — MATLAB Starter Project

This starter reproduces the core idea from the paper you shared: compare **current before the meter** vs **after the meter** to find tampering, and also compare **transformer feed** vs **sum of metered consumption** to catch feeder-level theft. It’s simulation-first, so you can run everything without hardware.

## Quick Start
1. Open this folder in MATLAB: `electricity-theft-matlab`.
2. Open and run **`run_this_first.m`**. It:
   - Simulates a small distribution zone with 6 consumers for 12 hours (1‑min sampling).
   - Injects a few theft and fault scenarios.
   - Detects: theft (house-level), feeder theft (transformer-level), overload, short-circuit-like spikes, and leakage/ground-fault-like behavior.
   - Plots results and exports a CSV log to `out/events_log.csv`.

3. Tweak settings at the top of `run_this_first.m` and re-run.

## File Map
- `src/run_this_first.m` — main entry point (start here).
- `src/simulate_grid.m` — builds time-series for each consumer and transformer.
- `src/detect_events.m` — wrapper that calls detection modules and builds an event table.
- `src/detect_theft.m` — house-level theft detection via dynamic thresholding + persistence.
- `src/detect_faults.m` — rules for overload, short, ground/leakage.
- `src/aggregator_transformer.m` — transformer vs sum-meter comparison (feeder theft).
- `src/plot_dashboard.m` — quick plots to visualize detections.
- `src/utils.m` — helpers (moving stats, run-length encode, clamping).
- `src/write_events_csv.m` — writes events table to `out/events_log.csv`.

## Notes
- Everything is plain MATLAB (no toolboxes required). Simulink integration can be added later.
- If you want email/SMS alerts, wire MATLAB’s `sendmail` or a webhook from `detect_events.m` where the TODO is placed.

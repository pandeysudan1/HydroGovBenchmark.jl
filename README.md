# HydroGovBenchmark.jl

`HydroGovBenchmark.jl` is a Julia package for a controlled same-ground
benchmark of five hydro governor model families:

- M1 IEEE dashpot governor
- M2 PI governor
- M3 PID electro-hydraulic governor
- M4 transient droop compensated PID
- M5 surge-tank extended governor

The package supports the `Modeling/HydroGovernors` LaTeX paper workspace. It
already simulates the five benchmark models, computes common step-response
metrics, exports benchmark tables, and now includes an SVG-based plotting path
for benchmark figures. The main remaining work is runtime verification,
artifact polishing, and deeper analysis workflows before full paper
integration.

## Status

Core benchmark simulation and metric export are implemented. See `PLANS.md`
for the remaining completion work.

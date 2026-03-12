module HydroGovBenchmark

using Statistics
using LinearAlgebra
using Printf
using SciMLBase
using OrdinaryDiffEqTsit5

include("types.jl")
include("inputs.jl")
include("models/M1_ieee_dashpot.jl")
include("models/M2_pi_governor.jl")
include("models/M3_pid_electrohydraulic.jl")
include("models/M4_transient_droop_pid.jl")
include("models/M5_surge_tank_extended.jl")
include("metrics.jl")
include("plotting.jl")
include("benchmark.jl")

export BenchmarkParams,
       SimulationResult,
       MetricSummary,
       default_parameters,
       step_input,
       simulate_model,
       simulate_all_models,
       compute_metrics,
       benchmark_table,
       plot_input,
       plot_outputs,
       plot_normalized_outputs,
       plot_gate_trajectories,
       save_benchmark_artifacts

end

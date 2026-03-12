## ============================================================
## phase1_export_all.jl
## Phase 1 driver: runs all data-extraction functions and
## writes every CSV artefact for the HydroGovernors study.
##
## Usage:
##   julia --project=. scripts/phase1_export_all.jl
## ============================================================

using Pkg
Pkg.activate(joinpath(@__DIR__, ".."))
using HydroGovBenchmark
using CSV, DataFrames, Statistics, LinearAlgebra, Dates, Printf

include(joinpath(@__DIR__, "results_schema.jl"))

println("=" ^ 60)
println("HydroGovernors – Phase 1: Data Extraction")
println("=" ^ 60)

params  = default_parameters()
tspan   = (0.0, 60.0)
results = simulate_all_models(; params=params, tspan=tspan)

paths = String[]

# 1. Raw time-series traces for all 5 models
println("\n[1/7] Time-series traces …")
push!(paths, write_timeseries_csv(results))

# 2. Modal data (FD Jacobian eigenvalues)
println("[2/7] Modal / eigenvalue data …")
push!(paths, write_modal_csv(params))

# 3. KPI table
println("[3/7] Scalar KPI table …")
push!(paths, write_kpi_csv(results; params=params))

# 4. Sensitivity sweep (R × Tw for M1 and M3)
println("[4/7] Parametric sensitivity sweep (R × Tw) …")
push!(paths, write_sensitivity_csv())

# 5. Surge-tank sweep (M5: Ts × Tws × Dt)
println("[5/7] Surge-tank hydraulic parameter sweep …")
push!(paths, write_surge_sweep_csv())

# 6. Economics summary
println("[6/7] Economics / NPV / revenue-at-risk …")
push!(paths, write_economics_csv(results; params=params))

# 7. Grid-code compliance flags
println("[7/7] Compliance / grid-code flags …")
push!(paths, write_compliance_csv())

# Manifest
println("\nWriting manifest …")
push!(paths, write_manifest(paths; label="gov"))

println("\n" * "=" ^ 60)
println("Phase 1 complete.  $(length(paths)) artefacts written.")
println("Output directory: $(results_dir())")
println("=" ^ 60)

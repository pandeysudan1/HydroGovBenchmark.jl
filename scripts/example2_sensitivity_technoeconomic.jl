## ============================================================
## Example 2: Parametric Sensitivity & Technoeconomic Mapping
## HydroGovBenchmark.jl
## ============================================================
## Objective:
##   Sweep droop (R) and water-starting-time (Tw) across a grid
##   for M1 (dashpot) and M3 (PID). Map dynamic KPIs to an
##   annualised revenue-at-risk metric: poor regulation causes
##   frequency deviations that trigger regulating-reserve
##   penalties in Nordic electricity markets.
## ============================================================

using Pkg
Pkg.activate(joinpath(@__DIR__, ".."))
using HydroGovBenchmark
using Printf, Statistics

println("=" ^ 60)
println("Example 2: Parametric Sensitivity & Technoeconomic Mapping")
println("=" ^ 60)

# ── Market constants (Nordic FCR-D, approximate 2024 values) ──
const INSTALLED_MW    = 100.0          # plant capacity [MW]
const FCR_DAILY_EUR   = 3_500.0        # daily FCR-D income [EUR/day]
const PENALTY_PER_S   = 120.0          # EUR per second of excess settling
const BASELINE_STL    = 18.0           # baseline dashpot settling time [s]

function revenue_at_risk(settling_s::Float64)
    excess_s = max(0.0, settling_s - BASELINE_STL)
    daily_penalty = PENALTY_PER_S * excess_s
    return daily_penalty * 365.0           # annual EUR
end

# ── Sweep grids ───────────────────────────────────────────────
R_values  = [0.03, 0.05, 0.07, 0.10]
Tw_values = [1.0, 1.8, 2.5, 3.5]

println("\n── M1 (IEEE Dashpot): Sensitivity Table ──")
@printf("%-6s  %-6s  %-10s  %-10s  %-12s  %-14s\n",
        "R", "Tw", "Overshoot%", "Settling[s]", "IAE", "RevenueRisk[EUR/yr]")
println("-" ^ 65)

for R in R_values, Tw in Tw_values
    p   = BenchmarkParams(R=R, Tw=Tw)
    res = simulate_model(:M1; params=p, tspan=(0.0, 60.0))
    met = compute_metrics(res.time, res.input, res.output; model=:M1)
    stl = ismissing(met.settling_time) ? 60.0 : met.settling_time
    ov  = ismissing(met.overshoot_percent) ? 0.0 : met.overshoot_percent
    rr  = revenue_at_risk(stl)
    @printf("%.2f    %.1f    %9.2f   %10.3f   %11.5f   %.0f\n",
            R, Tw, ov, stl, met.iae, rr)
end

println("\n── M3 (PID Electro-Hydraulic): Sensitivity Table ──")
@printf("%-6s  %-6s  %-10s  %-10s  %-12s  %-14s\n",
        "R", "Tw", "Overshoot%", "Settling[s]", "IAE", "RevenueRisk[EUR/yr]")
println("-" ^ 65)

for R in R_values, Tw in Tw_values
    p   = BenchmarkParams(R=R, Tw=Tw)
    res = simulate_model(:M3; params=p, tspan=(0.0, 60.0))
    met = compute_metrics(res.time, res.input, res.output; model=:M3)
    stl = ismissing(met.settling_time) ? 60.0 : met.settling_time
    ov  = ismissing(met.overshoot_percent) ? 0.0 : met.overshoot_percent
    rr  = revenue_at_risk(stl)
    @printf("%.2f    %.1f    %9.2f   %10.3f   %11.5f   %.0f\n",
            R, Tw, ov, stl, met.iae, rr)
end

# ── Best operating point ──────────────────────────────────────
println("\n── Optimal Operating Points (minimum settling time) ──")
best_M1 = (R=0.0, Tw=0.0, stl=Inf, iae=Inf)
best_M3 = (R=0.0, Tw=0.0, stl=Inf, iae=Inf)
for R in R_values, Tw in Tw_values
    for (sym, best_ref) in ((:M1, :best_M1), (:M3, :best_M3))
        p   = BenchmarkParams(R=R, Tw=Tw)
        res = simulate_model(sym; params=p, tspan=(0.0,60.0))
        met = compute_metrics(res.time, res.input, res.output; model=sym)
        stl = ismissing(met.settling_time) ? 60.0 : met.settling_time
        if sym == :M1 && stl < best_M1.stl
            global best_M1 = (R=R, Tw=Tw, stl=stl, iae=met.iae)
        elseif sym == :M3 && stl < best_M3.stl
            global best_M3 = (R=R, Tw=Tw, stl=stl, iae=met.iae)
        end
    end
end

@printf("M1 best: R=%.2f  Tw=%.1f  settling=%.3fs  IAE=%.5f  rev-risk=%.0f EUR/yr\n",
        best_M1.R, best_M1.Tw, best_M1.stl, best_M1.iae, revenue_at_risk(best_M1.stl))
@printf("M3 best: R=%.2f  Tw=%.1f  settling=%.3fs  IAE=%.5f  rev-risk=%.0f EUR/yr\n",
        best_M3.R, best_M3.Tw, best_M3.stl, best_M3.iae, revenue_at_risk(best_M3.stl))

println("\nExample 2 complete.")

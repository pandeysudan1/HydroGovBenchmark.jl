## ============================================================
## Example 3: Surge-Tank Model (M5) – Capacity Value Analysis
## HydroGovBenchmark.jl
## ============================================================
## Objective:
##   Investigate how hydraulic inertia (surge-tank parameters
##   Ts, Tws, Dt) affect frequency regulation quality for M5.
##   Map dynamic performance to: (a) FCR-N capacity value, and
##   (b) penalty-adjusted lifetime NPV of governor investment.
## ============================================================

using Pkg
Pkg.activate(joinpath(@__DIR__, ".."))
using HydroGovBenchmark
using Printf, Statistics, LinearAlgebra

println("=" ^ 60)
println("Example 3: Surge-Tank Dynamics & Capacity Value Analysis")
println("=" ^ 60)

# ── Technoeconomic constants ──────────────────────────────────
const MW_RATED        = 120.0   # plant size [MW]
const FCR_N_EUR_PER_MW_PER_YEAR = 45_000.0  # FCR-N market, ~2024 Nordic
const GOVERNOR_CAPEX  = 280_000.0  # EUR, PID electro-hydraulic retrofit
const DISCOUNT_RATE   = 0.07
const LIFETIME_YR     = 20
function npv_factor(r, n)
    return (1 - (1+r)^(-n)) / r
end
NPV_FACTOR = npv_factor(DISCOUNT_RATE, LIFETIME_YR)

# ── Capacity value function: higher settling → lower FCR share ─
function fcr_capacity_fraction(settling_s::Float64)
    # Empirical: full capacity if settling <= 20 s; linear derate to 0 at 60 s
    clamp((60.0 - settling_s) / 40.0, 0.0, 1.0)
end

function annual_revenue(settling_s::Float64)
    fcr_capacity_fraction(settling_s) * MW_RATED * FCR_N_EUR_PER_MW_PER_YEAR
end

function investment_npv(settling_s_base::Float64, settling_s_upgrade::Float64)
    base_rev    = annual_revenue(settling_s_base)
    upgrade_rev = annual_revenue(settling_s_upgrade)
    delta_annual = upgrade_rev - base_rev
    return delta_annual * NPV_FACTOR - GOVERNOR_CAPEX
end

# ── Surge-tank parameter sweep ────────────────────────────────
println("\n── M5 (Surge-Tank) Hydraulic Parameter Sweep ──")
Ts_vals  = [2.5, 3.5, 5.0]
Tws_vals = [1.5, 2.2, 3.0]
Dt_vals  = [0.25, 0.35, 0.50]

rows = []
for Ts in Ts_vals, Tws in Tws_vals, Dt in Dt_vals
    p   = BenchmarkParams(Ts=Ts, Tws=Tws, Dt=Dt)
    res = simulate_model(:M5; params=p, tspan=(0.0, 60.0))
    met = compute_metrics(res.time, res.input, res.output; model=:M5)
    stl = ismissing(met.settling_time) ? 60.0 : met.settling_time
    ov  = ismissing(met.overshoot_percent) ? 0.0 : met.overshoot_percent
    cap = fcr_capacity_fraction(stl)
    rev = annual_revenue(stl)
    push!(rows, (Ts, Tws, Dt, stl, ov, met.iae, cap, rev))
end

@printf("%-5s  %-5s  %-5s  %-10s  %-10s  %-10s  %-8s  %-14s\n",
        "Ts", "Tws", "Dt", "Settling[s]", "Overshoot%", "IAE", "FCR-frac", "Revenue[EUR/yr]")
println("-" ^ 80)
for r in rows
    @printf("%-5.1f  %-5.1f  %-5.2f  %-10.3f  %-10.2f  %-10.5f  %-8.3f  %-14.0f\n",
            r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8])
end

# ── Compare M5 default vs. M3 default ────────────────────────
println("\n── Governor Upgrade NPV: M1 (Dashpot) → M5 (Surge-Tank-Extended) ──")
p_base    = BenchmarkParams()
p_m5_opt  = BenchmarkParams(Ts=2.5, Tws=1.5, Dt=0.25)
res_base  = simulate_model(:M1; params=p_base, tspan=(0.0, 60.0))
res_m5    = simulate_model(:M5; params=p_m5_opt, tspan=(0.0, 60.0))
met_base  = compute_metrics(res_base.time, res_base.input, res_base.output; model=:M1)
met_m5    = compute_metrics(res_m5.time,   res_m5.input,   res_m5.output;   model=:M5)
stl_base  = ismissing(met_base.settling_time) ? 60.0 : met_base.settling_time
stl_m5    = ismissing(met_m5.settling_time)   ? 60.0 : met_m5.settling_time
npv_val   = investment_npv(stl_base, stl_m5)

@printf("  M1 settling = %.3f s   M5 settling = %.3f s\n", stl_base, stl_m5)
@printf("  Base annual revenue  = %.0f EUR/yr\n", annual_revenue(stl_base))
@printf("  M5   annual revenue  = %.0f EUR/yr\n", annual_revenue(stl_m5))
@printf("  Governor CAPEX       = %.0f EUR\n", GOVERNOR_CAPEX)
@printf("  Investment NPV (20yr, 7%%)  = %.0f EUR\n", npv_val)
if npv_val > 0
    println("  → Investment is ECONOMICALLY VIABLE")
else
    println("  → Investment is NOT economically viable at this market price")
end

# ── Payback period ────────────────────────────────────────────
delta_annual = annual_revenue(stl_m5) - annual_revenue(stl_base)
if delta_annual > 0
    payback = GOVERNOR_CAPEX / delta_annual
    @printf("  Simple payback period = %.1f years\n", payback)
end

println("\nExample 3 complete.")

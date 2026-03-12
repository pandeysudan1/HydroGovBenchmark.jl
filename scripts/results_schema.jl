## ============================================================
## results_schema.jl
## Shared data-extraction and CSV-writing helpers for the
## HydroGovernors benchmark study.
##
## Schema overview
## ───────────────
## 1. timeseries       – raw ODE traces per model
## 2. modal_data       – eigenvalues from FD Jacobian
## 3. kpi_table        – scalar step-response metrics
## 4. sensitivity      – param-sweep (R×Tw) KPIs + economics
## 5. surge_sweep      – M5 (Ts×Tws×Dt) sweep + FCR revenue
## 6. economics        – annualised risk, NPV, payback
## 7. compliance       – settling-time grid-code pass/fail
## 8. manifest         – index of all produced artefacts
## ============================================================

using Printf, Statistics, LinearAlgebra, CSV, DataFrames, Dates

# ── Output directory ──────────────────────────────────────────
function results_dir()
    d = joinpath(@__DIR__, "..", "results", "data")
    mkpath(d)
    return d
end

function fig_dir()
    d = joinpath(@__DIR__, "..", "results", "figures")
    mkpath(d)
    return d
end

# ═══════════════════════════════════════════════════════════════
# 1. TIMESERIES
# ═══════════════════════════════════════════════════════════════

"""
Write per-model ODE traces to CSV.
Columns: time, input, output, gate, [states...] (if available)
"""
function write_timeseries_csv(results; suffix="")
    df_list = DataFrame[]
    for r in results
        n = length(r.time)
        df = DataFrame(
            model  = fill(String(r.model), n),
            family = fill(r.family, n),
            time   = r.time,
            input  = r.input,
            output = r.output,
            gate   = r.gate,
        )
        # Flatten state matrix columns
        if !isempty(r.states)
            for k in 1:size(r.states, 2)
                df[!, Symbol("x$(k)")] = r.states[:, k]
            end
        end
        push!(df_list, df)
    end
    out = vcat(df_list...; cols=:union)
    tag = isempty(suffix) ? "" : "_$(suffix)"
    path = joinpath(results_dir(), "gov_timeseries$(tag).csv")
    CSV.write(path, out)
    println("  → $(path)")
    return path
end

# ═══════════════════════════════════════════════════════════════
# 2. MODAL DATA  (eigenvalues from FD Jacobian)
# ═══════════════════════════════════════════════════════════════

"""
Returns a DataFrame with one row per eigenvalue per model.
Columns: model, family, eig_index, re, im, damping_ratio, nat_freq_rad_s, stable
"""
function modal_dataframe(params; models=(:M1,:M2,:M3,:M4,:M5))
    rows = []
    for sym in models
        tag = HydroGovBenchmark.model_tag(sym)
        u0  = HydroGovBenchmark.initial_state(tag, params)
        n   = length(u0)
        J   = zeros(n, n)
        f0  = zeros(n); HydroGovBenchmark.model_dynamics!(tag, f0, u0, params, 0.0)
        eps_fd = 1e-6
        for j in 1:n
            up = copy(u0); up[j] += eps_fd
            fp = zeros(n); HydroGovBenchmark.model_dynamics!(tag, fp, up, params, 0.0)
            J[:, j] = (fp .- f0) ./ eps_fd
        end
        evs = eigvals(J)
        fam = HydroGovBenchmark.family_name(tag)
        for (k, ev) in enumerate(evs)
            re = real(ev); im_part = imag(ev)
            wn = abs(ev)
            dr = wn > 0 ? -re / wn : NaN   # damping ratio (standard def.)
            push!(rows, (model=String(sym), family=fam, eig_index=k,
                         re=re, im=im_part, damping_ratio=dr,
                         nat_freq_rad_s=wn, stable=(re < 0)))
        end
    end
    return DataFrame(rows)
end

function write_modal_csv(params)
    df = modal_dataframe(params)
    path = joinpath(results_dir(), "gov_modal_data.csv")
    CSV.write(path, df)
    println("  → $(path)")
    return path
end

# ═══════════════════════════════════════════════════════════════
# 3. KPI TABLE  (scalar metrics for all models)
# ═══════════════════════════════════════════════════════════════

"""
Returns a DataFrame with one row per model.
Columns: model, family, rise_time_s, settling_time_s, overshoot_pct, iae, ise,
         max_re_eig, damping_ratio_dominant, stable, fcr_d_compliant
"""
function kpi_dataframe(results; params=nothing, fcr_threshold_s=30.0)
    rows = []
    for r in results
        met = HydroGovBenchmark.compute_metrics(r.time, r.input, r.output;
                                                model=r.model, family=r.family)
        stl = ismissing(met.settling_time) ? 60.0 : met.settling_time
        rt  = ismissing(met.rise_time) ? NaN : met.rise_time
        ov  = ismissing(met.overshoot_percent) ? NaN : met.overshoot_percent

        # Modal data from Jacobian if params provided
        max_re = NaN; dr_dom = NaN; stable = missing
        if !isnothing(params)
            tag = HydroGovBenchmark.model_tag(r.model)
            u0  = HydroGovBenchmark.initial_state(tag, params)
            n   = length(u0)
            J   = zeros(n, n); f0 = zeros(n)
            HydroGovBenchmark.model_dynamics!(tag, f0, u0, params, 0.0)
            for j in 1:n
                up = copy(u0); up[j] += 1e-6
                fp = zeros(n)
                HydroGovBenchmark.model_dynamics!(tag, fp, up, params, 0.0)
                J[:, j] = (fp .- f0) ./ 1e-6
            end
            evs = eigvals(J)
            max_re = maximum(real.(evs))
            dom_ev = evs[argmax(abs.(evs))]
            wn = abs(dom_ev)
            dr_dom = wn > 0 ? -real(dom_ev)/wn : NaN
            stable = max_re < 1e-8
        end

        push!(rows, (
            model            = String(r.model),
            family           = r.family,
            rise_time_s      = rt,
            settling_time_s  = stl,
            overshoot_pct    = ov,
            iae              = met.iae,
            ise              = met.ise,
            max_re_eig       = max_re,
            damping_ratio_dom = dr_dom,
            stable           = stable,
            fcr_d_compliant  = stl <= fcr_threshold_s,
        ))
    end
    return DataFrame(rows)
end

function write_kpi_csv(results; params=nothing)
    df = kpi_dataframe(results; params=params)
    path = joinpath(results_dir(), "gov_kpi_table.csv")
    CSV.write(path, df)
    println("  → $(path)")
    return path
end

# ═══════════════════════════════════════════════════════════════
# 4. SENSITIVITY SWEEP  (R × Tw for M1 and M3)
# ═══════════════════════════════════════════════════════════════

const PENALTY_PER_S  = 120.0
const BASELINE_STL_S = 18.0

function revenue_at_risk(stl)
    max(0.0, stl - BASELINE_STL_S) * PENALTY_PER_S * 365.0
end

"""
Returns a DataFrame with one row per (model, R, Tw) combination.
Columns: model, R, Tw, settling_s, overshoot_pct, iae, revenue_at_risk_eur_yr
"""
function sensitivity_dataframe(; models=(:M1,:M3),
                                 R_vals=[0.03,0.05,0.07,0.10],
                                 Tw_vals=[1.0,1.8,2.5,3.5])
    rows = []
    for sym in models, R in R_vals, Tw in Tw_vals
        p   = BenchmarkParams(R=R, Tw=Tw)
        res = simulate_model(sym; params=p, tspan=(0.0, 60.0))
        met = compute_metrics(res.time, res.input, res.output; model=sym)
        stl = ismissing(met.settling_time) ? 60.0 : met.settling_time
        ov  = ismissing(met.overshoot_percent) ? 0.0 : met.overshoot_percent
        push!(rows, (
            model                   = String(sym),
            R                       = R,
            Tw                      = Tw,
            settling_s              = stl,
            overshoot_pct           = ov,
            iae                     = met.iae,
            revenue_at_risk_eur_yr  = revenue_at_risk(stl),
        ))
    end
    return DataFrame(rows)
end

function write_sensitivity_csv()
    df = sensitivity_dataframe()
    path = joinpath(results_dir(), "gov_sensitivity_sweep.csv")
    CSV.write(path, df)
    println("  → $(path)")
    return path
end

# ═══════════════════════════════════════════════════════════════
# 5. SURGE-TANK SWEEP  (M5: Ts × Tws × Dt)
# ═══════════════════════════════════════════════════════════════

const MW_RATED_GOV        = 120.0
const FCR_EUR_MW_YR       = 45_000.0
const GOVERNOR_CAPEX      = 280_000.0
const DISCOUNT_RATE_GOV   = 0.07
const LIFETIME_YR_GOV     = 20

function _fcr_fraction(stl)
    clamp((60.0 - stl) / 40.0, 0.0, 1.0)
end
function _annual_rev(stl)
    _fcr_fraction(stl) * MW_RATED_GOV * FCR_EUR_MW_YR
end
function _npv_20yr(stl_base, stl_upg)
    delta = _annual_rev(stl_upg) - _annual_rev(stl_base)
    fac   = (1 - (1+DISCOUNT_RATE_GOV)^(-LIFETIME_YR_GOV)) / DISCOUNT_RATE_GOV
    delta * fac - GOVERNOR_CAPEX
end

"""
Returns a DataFrame with one row per (Ts, Tws, Dt) combination for M5.
Columns: Ts, Tws, Dt, settling_s, overshoot_pct, iae, fcr_fraction, annual_rev_eur, npv_20yr_eur
"""
function surge_sweep_dataframe(; Ts_vals=[2.5,3.5,5.0],
                                  Tws_vals=[1.5,2.2,3.0],
                                  Dt_vals=[0.25,0.35,0.50])
    p_base = BenchmarkParams()
    res_base = simulate_model(:M1; params=p_base, tspan=(0.0, 60.0))
    met_base = compute_metrics(res_base.time, res_base.input, res_base.output; model=:M1)
    stl_base = ismissing(met_base.settling_time) ? 60.0 : met_base.settling_time

    rows = []
    for Ts in Ts_vals, Tws in Tws_vals, Dt in Dt_vals
        p   = BenchmarkParams(Ts=Ts, Tws=Tws, Dt=Dt)
        res = simulate_model(:M5; params=p, tspan=(0.0, 60.0))
        met = compute_metrics(res.time, res.input, res.output; model=:M5)
        stl = ismissing(met.settling_time) ? 60.0 : met.settling_time
        ov  = ismissing(met.overshoot_percent) ? 0.0 : met.overshoot_percent
        push!(rows, (
            Ts            = Ts,
            Tws           = Tws,
            Dt            = Dt,
            settling_s    = stl,
            overshoot_pct = ov,
            iae           = met.iae,
            fcr_fraction  = _fcr_fraction(stl),
            annual_rev_eur = _annual_rev(stl),
            npv_20yr_eur  = _npv_20yr(stl_base, stl),
        ))
    end
    return DataFrame(rows)
end

function write_surge_sweep_csv()
    df = surge_sweep_dataframe()
    path = joinpath(results_dir(), "gov_surge_sweep.csv")
    CSV.write(path, df)
    println("  → $(path)")
    return path
end

# ═══════════════════════════════════════════════════════════════
# 6. ECONOMICS SUMMARY
# ═══════════════════════════════════════════════════════════════

"""
Returns a DataFrame with one row per model at default parameters.
Columns: model, settling_s, fcr_fraction, annual_rev_eur, revenue_at_risk_eur_yr,
         npv_vs_m1_eur
"""
function economics_dataframe(results; params=nothing)
    p_base   = isnothing(params) ? BenchmarkParams() : params
    res_base = simulate_model(:M1; params=p_base, tspan=(0.0, 60.0))
    met_base = compute_metrics(res_base.time, res_base.input, res_base.output; model=:M1)
    stl_base = ismissing(met_base.settling_time) ? 60.0 : met_base.settling_time

    rows = []
    for r in results
        met = compute_metrics(r.time, r.input, r.output; model=r.model)
        stl = ismissing(met.settling_time) ? 60.0 : met.settling_time
        push!(rows, (
            model                   = String(r.model),
            family                  = r.family,
            settling_s              = stl,
            fcr_fraction            = _fcr_fraction(stl),
            annual_rev_eur          = _annual_rev(stl),
            revenue_at_risk_eur_yr  = revenue_at_risk(stl),
            npv_vs_m1_eur           = _npv_20yr(stl_base, stl),
        ))
    end
    return DataFrame(rows)
end

function write_economics_csv(results; params=nothing)
    df = economics_dataframe(results; params=params)
    path = joinpath(results_dir(), "gov_economics.csv")
    CSV.write(path, df)
    println("  → $(path)")
    return path
end

# ═══════════════════════════════════════════════════════════════
# 7. COMPLIANCE / RELIABILITY
# ═══════════════════════════════════════════════════════════════

"""
Returns a DataFrame with one row per (model, R, Tw) from the sensitivity sweep.
Adds boolean compliance flags.
Thresholds follow ENTSO-E / Nordic operation handbook.
"""
function compliance_dataframe()
    df = sensitivity_dataframe()
    df[!, :fcr_d_compliant]  = df.settling_s .<= 30.0   # ENTSO-E: 30 s
    df[!, :fcr_n_compliant]  = df.settling_s .<= 60.0   # FCR-N: 60 s
    df[!, :overshoot_ok]     = df.overshoot_pct .<= 5.0  # <5% typical spec
    df[!, :overall_compliant] = df.fcr_d_compliant .& df.overshoot_ok
    return df
end

function write_compliance_csv()
    df = compliance_dataframe()
    path = joinpath(results_dir(), "gov_compliance.csv")
    CSV.write(path, df)
    println("  → $(path)")
    return path
end

# ═══════════════════════════════════════════════════════════════
# 8. MANIFEST
# ═══════════════════════════════════════════════════════════════

function write_manifest(paths; label="gov")
    d = results_dir()
    manifest_path = joinpath(d, "$(label)_manifest.csv")
    df = DataFrame(
        artefact   = [basename(p) for p in paths],
        full_path  = paths,
        produced_at = fill(string(now()), length(paths)),
    )
    CSV.write(manifest_path, df)
    println("  → $(manifest_path)  [manifest]")
    return manifest_path
end

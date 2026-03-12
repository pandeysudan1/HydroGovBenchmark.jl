## ============================================================
## Example 1: Step-Response Comparison & Eigenvalue Stability
## HydroGovBenchmark.jl
## ============================================================
## Objective:
##   Simulate all 5 governor models under a 0.01 pu speed-error
##   step. Compute scalar stability metrics (settling time, rise
##   time, overshoot, IAE, ISE) and approximate closed-loop
##   linearised eigenvalues from finite-difference Jacobian.
## ============================================================

using Pkg
Pkg.activate(joinpath(@__DIR__, ".."))
using HydroGovBenchmark
using LinearAlgebra, Printf

println("=" ^ 60)
println("Example 1: Step-Response Stability Analysis")
println("=" ^ 60)

params = default_parameters()
tspan  = (0.0, 60.0)

# ── 1. Simulate all models ────────────────────────────────────
results = simulate_all_models(; params, tspan)
summaries = [compute_metrics(r.time, r.input, r.output;
                             model=r.model, family=r.family)
             for r in results]

println("\n── Scalar Performance Metrics ──")
@printf("%-10s %-32s  %8s  %8s  %10s  %8s  %8s\n",
        "Model", "Family", "Rise[s]", "Stl[s]", "Overshoot%", "IAE", "ISE")
println("-" ^ 90)
for s in summaries
    rt  = ismissing(s.rise_time)     ? "  ---   " : @sprintf("%8.3f", s.rise_time)
    st  = ismissing(s.settling_time) ? "  ---   " : @sprintf("%8.3f", s.settling_time)
    ov  = ismissing(s.overshoot_percent) ? "   ---    " : @sprintf("%10.2f", s.overshoot_percent)
    @printf("%-10s %-32s  %s  %s  %s  %8.5f  %8.5f\n",
            s.model, s.family, rt, st, ov, s.iae, s.ise)
end

# ── 2. Finite-difference Jacobian at rest ─────────────────────
println("\n── Linearised Jacobian Eigenvalues (at t=0, e=0) ──")

function fd_jacobian(model_sym, p; eps_fd=1e-6)
    tag  = HydroGovBenchmark.model_tag(model_sym)
    u0   = HydroGovBenchmark.initial_state(tag, p)
    n    = length(u0)
    J    = zeros(n, n)
    f0   = zeros(n);  HydroGovBenchmark.model_dynamics!(tag, f0, u0, p, 0.0)
    for j in 1:n
        up   = copy(u0); up[j] += eps_fd
        fp   = zeros(n); HydroGovBenchmark.model_dynamics!(tag, fp, up, p, 0.0)
        J[:, j] = (fp .- f0) ./ eps_fd
    end
    return J
end

for sym in (:M1, :M2, :M3, :M4, :M5)
    J  = fd_jacobian(sym, params)
    ev = eigvals(J)
    max_re = maximum(real.(ev))
    @printf("  %-4s  max Re(λ) = %+.4f  |  eigenvalues: %s\n",
            sym, max_re,
            join([@sprintf("(%+.3f%+.3fi)", real(v), imag(v)) for v in ev], "  "))
end

# ── 3. Stability ranking table ────────────────────────────────
println("\n── Stability Ranking Summary ──")
rank_data = [(s.model, s.family,
              ismissing(s.settling_time) ? Inf : s.settling_time,
              s.iae) for s in summaries]
sort!(rank_data; by=x->x[3])

println("Rank  Model   Family                           Settling[s]   IAE")
for (i, (m, f, st, iae)) in enumerate(rank_data)
    @printf(" %d     %-6s  %-32s  %8.3f   %.5f\n", i, m, f,
            isinf(st) ? -1.0 : st, iae)
end

println("\nExample 1 complete.")

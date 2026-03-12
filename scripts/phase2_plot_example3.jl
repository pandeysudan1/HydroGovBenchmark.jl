## ============================================================
## phase2_plot_example3.jl
## HydroGovernors Example 3: Surge tank (M5) parameter sweep
## Plots: FCR revenue surface, NPV optimization, Pareto frontier
## ============================================================

using Printf, CSV, DataFrames, Plots, Statistics
using Dates

include(joinpath(@__DIR__, "plot_theme.jl"))

println("Loading Phase 1 data for Example 3 …")
data_dir = joinpath(@__DIR__, "..", "results", "data")
fig_dir = joinpath(@__DIR__, "..", "results", "figures")

# Load surge-tank sweep data
surge_df = CSV.read(joinpath(data_dir, "gov_surge_sweep.csv"), DataFrame)

Ts_vals = sort(unique(surge_df.Ts))
Tws_vals = sort(unique(surge_df.Tws))
Dt_vals = sort(unique(surge_df.Dt))

# Plot 1: Settling time surface (Ts vs Tws, at baseline Dt)
println("Generating: settling-time surface (M5 surge tank) …")
dt_baseline = Dt_vals[div(length(Dt_vals)+1, 2)]
dt_subset = filter(row -> row.Dt ≈ dt_baseline, surge_df)
stl_matrix = zeros(length(Tws_vals), length(Ts_vals))
for (i, Tws) in enumerate(Tws_vals), (j, Ts) in enumerate(Ts_vals)
    subset = filter(row -> row.Ts ≈ Ts && row.Tws ≈ Tws, dt_subset)
    stl_matrix[i, j] = isempty(subset) ? NaN : first(subset).settling_s
end

p1 = heatmap(Ts_vals, Tws_vals, stl_matrix,
    xlabel="Surge tank time constant Ts (s)",
    ylabel="Water pressure inertia Tws (s)",
    title="Example 3a: Settling Time Surface (M5, Dt=$(dt_baseline)s)",
    color=:thermal, size=(600, 450), dpi=150)
savefig(p1, joinpath(fig_dir, "gov_ex3_settling_surface.png"))
println("  → gov_ex3_settling_surface.png")

# Plot 2: Annual FCR revenue vs settling time
println("Generating: FCR revenue vs settling time …")
p2 = scatter(surge_df.settling_s, surge_df.annual_rev_eur,
    label="All combinations", markersize=5, alpha=0.6, color=get_color(1),
    xlabel="Settling time (s)", ylabel="Annual FCR revenue (EUR/yr)",
    title="Example 3b: FCR Revenue Potential (M5)",
    legend=false, size=(600, 400), dpi=150)
savefig(p2, joinpath(fig_dir, "gov_ex3_fcr_revenue.png"))
println("  → gov_ex3_fcr_revenue.png")

# Plot 3: 20-year NPV distribution
println("Generating: NPV distribution histogram …")
p3 = histogram(surge_df.npv_20yr_eur,
    xlabel="20-year NPV (EUR)", ylabel="Frequency",
    title="Example 3c: NPV Distribution (Ts × Tws × Dt)",
    legend=false, color=get_color(1), alpha=0.7,
    size=(600, 400), dpi=150, bins=15)
savefig(p3, joinpath(fig_dir, "gov_ex3_npv_distribution.png"))
println("  → gov_ex3_npv_distribution.png")

# Plot 4: NPV Pareto frontier approximation
println("Generating: NPV vs settling-time Pareto frontier …")
# Find approximate Pareto frontier (minimize settling time, maximize NPV)
idx_sorted = sortperm(surge_df.settling_s)
sorted_data = surge_df[idx_sorted, :]
pareto_idx = Int[]
pareto_npv = Float64[]
max_npv_ref = Ref(-Inf)
for i in eachindex(sorted_data.npv_20yr_eur)
    if sorted_data.npv_20yr_eur[i] >= max_npv_ref[]
        push!(pareto_idx, idx_sorted[i])
        push!(pareto_npv, sorted_data.npv_20yr_eur[i])
        max_npv_ref[] = sorted_data.npv_20yr_eur[i]
    end
end

p4 = scatter(surge_df.settling_s, surge_df.npv_20yr_eur,
    label="All combinations", markersize=4, alpha=0.5, color=get_color(3))
plot!(p4, surge_df.settling_s[pareto_idx], pareto_npv,
    label="Pareto frontier", linewidth=2.5, color=get_color(1),
    marker=:star5, markersize=7)
plot!(p4, xlabel="Settling time (s)", ylabel="20-year NPV (EUR)",
    title="Example 3d: Pareto Frontier Analysis",
    legend=:bottomright, size=(600, 400), dpi=150)
savefig(p4, joinpath(fig_dir, "gov_ex3_pareto_frontier.png"))
println("  → gov_ex3_pareto_frontier.png")

println("Phase 2 Example 3: 4 plots generated ✓")

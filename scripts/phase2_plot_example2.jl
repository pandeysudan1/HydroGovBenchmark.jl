## ============================================================
## phase2_plot_example2.jl
## HydroGovernors Example 2: Parameter sensitivity (R × Tw)
## Plots: settling-time heatmap, overshoot landscape, revenue-at-risk
## ============================================================

using Printf, CSV, DataFrames, Plots, Statistics
using Dates

include(joinpath(@__DIR__, "plot_theme.jl"))

println("Loading Phase 1 data for Example 2 …")
data_dir = joinpath(@__DIR__, "..", "results", "data")
fig_dir = joinpath(@__DIR__, "..", "results", "figures")

# Load sensitivity sweep
sens_df = CSV.read(joinpath(data_dir, "gov_sensitivity_sweep.csv"), DataFrame)

# Separate by model
models = unique(sens_df.model)
R_vals = sort(unique(sens_df.R))
Tw_vals = sort(unique(sens_df.Tw))

# Plot 1: Settling time heatmap for M1 (IEEE dashpot)
println("Generating: settling-time heatmap (M1) …")
m1_data = filter(row -> row.model == "M1", sens_df)
stl_matrix = zeros(length(Tw_vals), length(R_vals))
for (i, Tw) in enumerate(Tw_vals), (j, R) in enumerate(R_vals)
    subset = filter(row -> row.R == R && row.Tw == Tw, m1_data)
    stl_matrix[i, j] = isempty(subset) ? NaN : first(subset).settling_s
end

p1 = heatmap(R_vals, Tw_vals, stl_matrix,
    xlabel="Droop coefficient R (pu)",
    ylabel="Water inertia time constant Tw (s)",
    title="Example 2a: Settling Time (M1 IEEE Governor) [s]",
    color=:thermal, clim=(15, 35), size=(600, 450), dpi=150,
    xticks=R_vals, yticks=Tw_vals)
savefig(p1, joinpath(fig_dir, "gov_ex2_settling_heatmap_m1.png"))
println("  → gov_ex2_settling_heatmap_m1.png")

# Plot 2: Overshoot heatmap for M3 (PID electrohydraulic)
println("Generating: overshoot heatmap (M3) …")
m3_data = filter(row -> row.model == "M3", sens_df)
ov_matrix = zeros(length(Tw_vals), length(R_vals))
for (i, Tw) in enumerate(Tw_vals), (j, R) in enumerate(R_vals)
    subset = filter(row -> row.R == R && row.Tw == Tw, m3_data)
    ov_matrix[i, j] = isempty(subset) ? NaN : first(subset).overshoot_pct
end

p2 = heatmap(R_vals, Tw_vals, ov_matrix,
    xlabel="Droop coefficient R (pu)",
    ylabel="Water inertia time constant Tw (s)",
    title="Example 2b: Overshoot (M3 PID Electrohydraulic) [%]",
    color=:viridis, clim=(0, 15), size=(600, 450), dpi=150,
    xticks=R_vals, yticks=Tw_vals)
savefig(p2, joinpath(fig_dir, "gov_ex2_overshoot_heatmap_m3.png"))
println("  → gov_ex2_overshoot_heatmap_m3.png")

# Plot 3: Revenue-at-risk surface
println("Generating: revenue-at-risk landscape …")
rar_m1 = filter(row -> row.model == "M1", sens_df)
rar_vals = zeros(length(Tw_vals), length(R_vals))
for (i, Tw) in enumerate(Tw_vals), (j, R) in enumerate(R_vals)
    subset = filter(row -> row.R == R && row.Tw == Tw, rar_m1)
    rar_vals[i, j] = isempty(subset) ? NaN : first(subset).revenue_at_risk_eur_yr
end

p3 = heatmap(R_vals, Tw_vals, rar_vals,
    xlabel="Droop coefficient R (pu)",
    ylabel="Water inertia time constant Tw (s)",
    title="Example 2c: Revenue-at-Risk (M1) [EUR/yr]",
    color=:Reds, size=(600, 450), dpi=150,
    xticks=R_vals, yticks=Tw_vals)
savefig(p3, joinpath(fig_dir, "gov_ex2_revenue_at_risk.png"))
println("  → gov_ex2_revenue_at_risk.png")

# Plot 4: Tradeoff curve (settling vs revenue-at-risk)
println("Generating: performance tradeoff curve …")
m1_unique = combine(groupby(m1_data, [:R, :Tw]), :settling_s => first => :stl, 
                                                   :revenue_at_risk_eur_yr => first => :rar)
p4 = scatter(m1_unique.stl, m1_unique.rar, 
    label="Feasible points", markersize=5, color=get_color(1), alpha=0.7,
    xlabel="Settling time (s)", ylabel="Revenue-at-risk (EUR/yr)",
    title="Example 2d: Performance Tradeoff (M1)",
    size=(600, 400), legend=false, dpi=150)
savefig(p4, joinpath(fig_dir, "gov_ex2_tradeoff_curve.png"))
println("  → gov_ex2_tradeoff_curve.png")

println("Phase 2 Example 2: 4 plots generated ✓")

## ============================================================
## phase2_plot_example1.jl
## HydroGovernors Example 1: Step response + mode analysis
## Plots: step overlay, eigenvalue map, settling-time grid
## ============================================================

using Printf, CSV, DataFrames, Plots, Statistics, LinearAlgebra
using Dates

include(joinpath(@__DIR__, "plot_theme.jl"))

println("Loading Phase 1 data for Example 1 …")
data_dir = joinpath(@__DIR__, "..", "results", "data")
fig_dir = joinpath(@__DIR__, "..", "results", "figures")

# Load timeseries and modal data
ts_df = CSV.read(joinpath(data_dir, "gov_timeseries.csv"), DataFrame)
modal_df = CSV.read(joinpath(data_dir, "gov_modal_data.csv"), DataFrame)
kpi_df = CSV.read(joinpath(data_dir, "gov_kpi_table.csv"), DataFrame)

# Plot 1: Step response overlay (all 5 models)
println("Generating: step response overlay …")
p1 = plot(legend=true, grid=true, framestyle=:box, dpi=150)
models = unique(ts_df.model)
for (i, model) in enumerate(models)
    subset = filter(row -> row.model == model, ts_df)
    family = first(subset.family)
     plot!(p1, subset.time, subset.output,
            label=family, linewidth=2.5, linestyle=get_linestyle(i),
            color=get_color(i), dpi=150)
end
plot!(p1, xlabel="Time (s)", ylabel="Power Output (pu)",
     title="Example 1: Step Response Overlay (All Models K=0.01)",
     size=(640, 400), legend=:bottomright)
savefig(p1, joinpath(fig_dir, "gov_ex1_step_overlay.png"))
println("  → gov_ex1_step_overlay.png")

# Plot 2: Eigenvalue map (pole-zero equivalent)
println("Generating: eigenvalue map (modal analysis) …")
p2 = scatter([], [], legend=false, framestyle=:box, dpi=150)
for (i, model) in enumerate(models)
    subset = filter(row -> row.model == model, modal_df)
     scatter!(p2, subset.re, subset.im,
                label=model, markersize=6, markerstrokewidth=1.5,
                color=get_color(i), alpha=0.7, dpi=150)
end
# Stability boundary (vertical line at re=0)
plot!(p2, [0, 0], [-10, 10], label="Stability boundary", 
     linewidth=2, linestyle=:dash, color=:gray, alpha=0.5)
plot!(p2, xlabel="Real part σ (s⁻¹)", ylabel="Imaginary part ω (rad/s)",
     title="Example 1: Eigenvalue Map", size=(640, 400))
savefig(p2, joinpath(fig_dir, "gov_ex1_eigenvalue_map.png"))
println("  → gov_ex1_eigenvalue_map.png")

# Plot 3: Settling time summary (bar chart)
println("Generating: settling-time summary …")
p3 = bar(kpi_df.model, kpi_df.settling_time_s,
    xlabel="Governor Model", ylabel="Settling Time (s)",
    title="Example 1: Settling Time Summary (2% band)",
    legend=false, color=get_color.(1:length(kpi_df.model)),
    size=(640, 400), dpi=150)
savefig(p3, joinpath(fig_dir, "gov_ex1_settling_time.png"))
println("  → gov_ex1_settling_time.png")

println("Phase 2 Example 1: 3 plots generated ✓")

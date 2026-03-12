using Pkg
Pkg.activate(joinpath(@__DIR__, ".."))
using HydroGovBenchmark
using Plots

results = simulate_all_models()
outdir = joinpath(@__DIR__, "..", "results", "figures")
mkpath(outdir)

# Plot 1: absolute turbine power response.
p1 = plot(title = "Governor Model Step Responses", xlabel = "Time [s]", ylabel = "P_t [pu]", legend = :bottomright)
for r in results
	plot!(p1, r.time, r.output, lw = 2, label = String(r.model))
end
savefig(p1, joinpath(outdir, "gov_step_outputs.png"))

# Plot 2: normalized response to compare damping envelopes.
p2 = plot(title = "Normalized Response Envelopes", xlabel = "Time [s]", ylabel = "Normalized P_t", legend = :bottomright)
for r in results
	y = r.output
	y0 = first(y)
	ymax = maximum(abs.(y .- y0))
	yn = ymax > 0 ? (y .- y0) ./ ymax : y .- y0
	plot!(p2, r.time, yn, lw = 2, label = String(r.model))
end
savefig(p2, joinpath(outdir, "gov_normalized_outputs.png"))

println("Saved governor dynamic plots to: " * outdir)

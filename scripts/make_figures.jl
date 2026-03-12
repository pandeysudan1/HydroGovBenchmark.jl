using HydroGovBenchmark

results = simulate_all_models()

outdir = joinpath(@__DIR__, "..", "results", "figures")
mkpath(outdir)

input_path = joinpath(outdir, "benchmark_input.svg")
output_path = joinpath(outdir, "benchmark_outputs.svg")
normalized_path = joinpath(outdir, "benchmark_outputs_normalized.svg")
gate_path = joinpath(outdir, "benchmark_gate_trajectories.svg")

plot_input(first(results); savepath = input_path)
plot_outputs(results; savepath = output_path)
plot_normalized_outputs(results; savepath = normalized_path)
plot_gate_trajectories(results; savepath = gate_path)

println("Figure generation complete.")
println("Input figure: ", input_path)
println("Output figure: ", output_path)
println("Normalized output figure: ", normalized_path)
println("Gate trajectory figure: ", gate_path)

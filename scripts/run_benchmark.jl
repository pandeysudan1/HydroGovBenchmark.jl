using HydroGovBenchmark

results = simulate_all_models()
summaries = benchmark_table(results)
artifacts = save_benchmark_artifacts(results, summaries)

println("HydroGovBenchmark benchmark run complete.")
println("Models simulated: ", length(results))
println("Metrics CSV: ", artifacts["csv_path"])
println("Metrics Markdown: ", artifacts["markdown_path"])
println("Input figure: ", artifacts["input_plot_path"])
println("Output figure: ", artifacts["output_plot_path"])
println("Normalized output figure: ", artifacts["normalized_plot_path"])
println("Gate trajectory figure: ", artifacts["gate_plot_path"])

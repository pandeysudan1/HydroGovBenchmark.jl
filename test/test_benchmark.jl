@testset "Benchmark wrappers" begin
    results = simulate_all_models()
    @test length(results) == 5
    @test [r.model for r in results] == [:M1, :M2, :M3, :M4, :M5]
    summaries = benchmark_table(results)
    artifacts = save_benchmark_artifacts(results, summaries; outdir = mktempdir())
    @test haskey(artifacts, "csv_path")
    @test isfile(artifacts["csv_path"])
    @test haskey(artifacts, "markdown_path")
    @test isfile(artifacts["markdown_path"])
    @test haskey(artifacts, "output_plot_path")
    @test isfile(artifacts["output_plot_path"])
end

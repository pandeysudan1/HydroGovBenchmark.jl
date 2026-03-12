@testset "Metrics" begin
    time = collect(0.0:1.0:10.0)
    input = [t < 5 ? 0.0 : 0.01 for t in time]
    output = [t < 5 ? 0.0 : 1.0 - exp(-(t - 5)) for t in time]
    summary = compute_metrics(time, input, output; model = :M1, family = "test")

    @test summary.model == :M1
    @test summary.final > summary.initial
    @test summary.iae >= 0
    @test summary.ise >= 0

    summaries = benchmark_table([SimulationResult(:M1, "test", time, zeros(length(time), 1), output, output, input, Dict{String,Any}())])
    @test length(summaries) == 1
end

@testset "Model Simulations" begin
    params = default_parameters()
    for model in (:M1, :M2, :M3, :M4, :M5)
        result = simulate_model(model; params = params)
        @test length(result.time) > 10
        @test size(result.states, 1) == length(result.time)
        @test length(result.output) == length(result.time)
        @test length(result.gate) == length(result.time)
    end
end

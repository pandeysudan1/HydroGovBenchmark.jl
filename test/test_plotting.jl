@testset "Plotting" begin
    results = simulate_all_models()
    tempdir = mktempdir()

    input_path = joinpath(tempdir, "input.svg")
    output_path = joinpath(tempdir, "outputs.svg")
    normalized_path = joinpath(tempdir, "normalized.svg")
    gate_path = joinpath(tempdir, "gates.svg")

    input_svg = plot_input(first(results); savepath = input_path)
    output_svg = plot_outputs(results; savepath = output_path)
    normalized_svg = plot_normalized_outputs(results; savepath = normalized_path)
    gate_svg = plot_gate_trajectories(results; savepath = gate_path)

    @test startswith(input_svg, "<?xml")
    @test occursin("<svg", output_svg)
    @test occursin("Normalized Output Comparison", normalized_svg)
    @test occursin("Gate Trajectory Comparison", gate_svg)

    @test isfile(input_path)
    @test isfile(output_path)
    @test isfile(normalized_path)
    @test isfile(gate_path)
end

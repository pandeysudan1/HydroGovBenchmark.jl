function model_tag(model_symbol::Symbol)
    model_symbol in (:M1, :M2, :M3, :M4, :M5) || throw(ArgumentError("Unknown model symbol: $model_symbol"))
    return Val(model_symbol)
end

function simulate_model(model_symbol; params = default_parameters(), tspan = (0.0, 40.0))
    tag = model_tag(model_symbol)
    u0 = initial_state(tag, params)
    odefun!(du, u, p, t) = model_dynamics!(tag, du, u, p, t)
    prob = SciMLBase.ODEProblem(odefun!, u0, tspan, params)
    sol = solve(prob, Tsit5(); saveat = params.saveat)

    state_matrix = reduce(hcat, sol.u)'
    time = collect(sol.t)
    output = [model_output(tag, u, params) for u in sol.u]
    gate = [model_gate(tag, u) for u in sol.u]
    input = [step_input(t; tstep = params.tstep, amplitude = params.amplitude) for t in time]

    return SimulationResult(
        model_symbol,
        family_name(tag),
        time,
        state_matrix,
        output,
        gate,
        input,
        Dict(
            "state_names" => collect(string.(state_names(tag))),
            "tspan" => tspan,
        ),
    )
end

function simulate_all_models(; params = default_parameters(), tspan = (0.0, 40.0))
    return [simulate_model(model; params, tspan) for model in (:M1, :M2, :M3, :M4, :M5)]
end

function _format_value(x)
    if ismissing(x)
        return "missing"
    elseif x isa AbstractFloat
        return @sprintf("%.6f", x)
    else
        return string(x)
    end
end

function save_benchmark_artifacts(results, summaries; outdir = "results")
    mkpath(joinpath(outdir, "tables"))
    mkpath(joinpath(outdir, "figures"))
    csv_path = joinpath(outdir, "tables", "benchmark_metrics.csv")
    md_path = joinpath(outdir, "tables", "benchmark_metrics.md")
    input_plot_path = joinpath(outdir, "figures", "benchmark_input.svg")
    output_plot_path = joinpath(outdir, "figures", "benchmark_outputs.svg")
    normalized_plot_path = joinpath(outdir, "figures", "benchmark_outputs_normalized.svg")
    gate_plot_path = joinpath(outdir, "figures", "benchmark_gate_trajectories.svg")

    header = [
        "Model", "Family", "Output", "Initial", "Final", "Peak", "Min",
        "Net change", "Overshoot %", "Rise time [s]", "Settling time [s]",
        "Steady-state gain", "Initial slope", "IAE", "ISE",
    ]

    open(csv_path, "w") do io
        println(io, join(header, ","))
        for summary in summaries
            row = _summary_row(summary)
            values = [
                row.Model, row.Family, row.Output,
                _format_value(row.Initial), _format_value(row.Final),
                _format_value(row.Peak), _format_value(row.Min),
                _format_value(row.NetChange), _format_value(row.OvershootPercent),
                _format_value(row.RiseTime_s), _format_value(row.SettlingTime_s),
                _format_value(row.SteadyStateGain), _format_value(row.InitialSlope),
                _format_value(row.IAE), _format_value(row.ISE),
            ]
            println(io, join(values, ","))
        end
    end

    open(md_path, "w") do io
        println(io, "| " * join(header, " | ") * " |")
        println(io, "| " * join(fill("---", length(header)), " | ") * " |")
        for summary in summaries
            row = _summary_row(summary)
            values = [
                row.Model, row.Family, row.Output,
                _format_value(row.Initial), _format_value(row.Final),
                _format_value(row.Peak), _format_value(row.Min),
                _format_value(row.NetChange), _format_value(row.OvershootPercent),
                _format_value(row.RiseTime_s), _format_value(row.SettlingTime_s),
                _format_value(row.SteadyStateGain), _format_value(row.InitialSlope),
                _format_value(row.IAE), _format_value(row.ISE),
            ]
            println(io, "| " * join(values, " | ") * " |")
        end
    end

    plot_input(first(results); savepath = input_plot_path)
    plot_outputs(results; savepath = output_plot_path)
    plot_normalized_outputs(results; savepath = normalized_plot_path)
    plot_gate_trajectories(results; savepath = gate_plot_path)

    return Dict(
        "results_count" => length(results),
        "csv_path" => csv_path,
        "markdown_path" => md_path,
        "input_plot_path" => input_plot_path,
        "output_plot_path" => output_plot_path,
        "normalized_plot_path" => normalized_plot_path,
        "gate_plot_path" => gate_plot_path,
    )
end

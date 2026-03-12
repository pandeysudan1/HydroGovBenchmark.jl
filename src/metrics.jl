function _first_index_at_or_after(time, target)
    for (i, t) in pairs(time)
        if t >= target
            return i
        end
    end
    return lastindex(time)
end

function _rise_time(time, response, initial, final)
    delta = final - initial
    abs(delta) <= eps() && return missing

    y10 = initial + 0.1 * delta
    y90 = initial + 0.9 * delta
    t10 = nothing
    t90 = nothing

    for (t, y) in zip(time, response)
        if isnothing(t10) && ((delta >= 0 && y >= y10) || (delta < 0 && y <= y10))
            t10 = t
        end
        if isnothing(t90) && ((delta >= 0 && y >= y90) || (delta < 0 && y <= y90))
            t90 = t
        end
    end

    if isnothing(t10) || isnothing(t90)
        return missing
    end
    return t90 - t10
end

function _settling_time(time, response, final; tolerance = 0.02)
    band = tolerance * max(abs(final), 1e-9)
    settled_index = nothing

    for i in eachindex(response)
        if all(abs.(response[i:end] .- final) .<= band)
            settled_index = i
            break
        end
    end

    return isnothing(settled_index) ? missing : time[settled_index]
end

"""
    compute_metrics(time, input, output; model=:unknown, family="unknown", output_name="Pt")

Compute scalar benchmark metrics for a common step-input experiment.
"""
function compute_metrics(time, input, output; model = :unknown, family = "unknown", output_name = "Pt")
    length(time) == length(input) == length(output) || throw(ArgumentError("time, input, and output must have equal lengths"))

    step_index = findfirst(!iszero, input)
    step_index === nothing && throw(ArgumentError("input does not contain a nonzero step"))

    time_post = time[step_index:end]
    output_post = output[step_index:end]

    initial = output[step_index]
    final = output[end]
    peak = maximum(output_post)
    minimum_value = minimum(output_post)
    net_change = final - initial
    amplitude = input[end] - input[step_index - (step_index > 1 ? 1 : 0)]

    overshoot_percent =
        abs(net_change) <= 1e-12 ? missing :
        (peak - final) / abs(net_change) * 100.0

    rise_time = _rise_time(time_post, output_post, initial, final)
    settling_time = _settling_time(time_post, output_post, final)

    steady_state_gain = abs(amplitude) <= 1e-12 ? missing : net_change / amplitude

    if step_index < length(time)
        dt = time[step_index + 1] - time[step_index]
        initial_slope = dt <= 0 ? 0.0 : (output[step_index + 1] - output[step_index]) / dt
    else
        initial_slope = 0.0
    end

    error = abs.(output_post .- final)
    iae = sum(error[1:end-1] .* diff(time_post))
    ise = sum((error[1:end-1] .^ 2) .* diff(time_post))

    return MetricSummary(
        model,
        family,
        output_name,
        initial,
        final,
        peak,
        minimum_value,
        net_change,
        overshoot_percent,
        rise_time,
        settling_time,
        steady_state_gain,
        initial_slope,
        iae,
        ise,
    )
end

function _summary_row(summary::MetricSummary)
    return (
        Model = String(summary.model),
        Family = summary.family,
        Output = summary.output_name,
        Initial = summary.initial,
        Final = summary.final,
        Peak = summary.peak,
        Min = summary.minimum,
        NetChange = summary.net_change,
        OvershootPercent = summary.overshoot_percent,
        RiseTime_s = summary.rise_time,
        SettlingTime_s = summary.settling_time,
        SteadyStateGain = summary.steady_state_gain,
        InitialSlope = summary.initial_slope,
        IAE = summary.iae,
        ISE = summary.ise,
    )
end

"""
    benchmark_table(results)

Compute a vector of `MetricSummary` values, one per model result.
"""
function benchmark_table(results)
    return [compute_metrics(r.time, r.input, r.output; model = r.model, family = r.family) for r in results]
end

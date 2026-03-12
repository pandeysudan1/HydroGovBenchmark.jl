const _PLOT_COLORS = [
    "#0f4c81",
    "#d17b0f",
    "#2f855a",
    "#b83280",
    "#4c51bf",
    "#c05621",
]

function _svg_escape(text)
    escaped = replace(string(text), "&" => "&amp;")
    escaped = replace(escaped, "<" => "&lt;")
    escaped = replace(escaped, ">" => "&gt;")
    return replace(escaped, "\"" => "&quot;")
end

function _plot_bounds(series)
    xmin = Inf
    xmax = -Inf
    ymin = Inf
    ymax = -Inf

    for item in series
        for x in item.x
            xmin = min(xmin, x)
            xmax = max(xmax, x)
        end
        for y in item.y
            ymin = min(ymin, y)
            ymax = max(ymax, y)
        end
    end

    if !isfinite(xmin) || !isfinite(xmax) || !isfinite(ymin) || !isfinite(ymax)
        throw(ArgumentError("plot series must contain finite values"))
    end

    if xmax == xmin
        xmax += 1.0
        xmin -= 1.0
    end

    if ymax == ymin
        delta = max(abs(ymax) * 0.1, 1e-6)
        ymax += delta
        ymin -= delta
    else
        pad = 0.05 * (ymax - ymin)
        ymax += pad
        ymin -= pad
    end

    return xmin, xmax, ymin, ymax
end

function _tick_values(vmin, vmax; count = 5)
    return collect(range(vmin, vmax; length = count))
end

function _polyline_points(x, y, xmin, xmax, ymin, ymax, x0, y0, width, height)
    pts = String[]
    for (xi, yi) in zip(x, y)
        xp = x0 + (xi - xmin) / (xmax - xmin) * width
        yp = y0 + height - (yi - ymin) / (ymax - ymin) * height
        push!(pts, @sprintf("%.2f,%.2f", xp, yp))
    end
    return join(pts, " ")
end

function _write_svg(svg, savepath)
    open(savepath, "w") do io
        write(io, svg)
    end
    return savepath
end

function _line_plot_svg(series; title, xlabel, ylabel, width = 960, height = 540)
    isempty(series) && throw(ArgumentError("at least one series is required"))

    left = 90
    right = 210
    top = 60
    bottom = 70
    plot_width = width - left - right
    plot_height = height - top - bottom

    xmin, xmax, ymin, ymax = _plot_bounds(series)
    xticks = _tick_values(xmin, xmax)
    yticks = _tick_values(ymin, ymax)

    lines = String[]
    push!(lines, "<?xml version=\"1.0\" encoding=\"UTF-8\"?>")
    push!(lines, @sprintf("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"%d\" height=\"%d\" viewBox=\"0 0 %d %d\">", width, height, width, height))
    push!(lines, "<rect width=\"100%\" height=\"100%\" fill=\"#fffdf8\"/>")
    push!(lines, @sprintf("<text x=\"%d\" y=\"35\" font-family=\"Arial\" font-size=\"24\" font-weight=\"700\" fill=\"#1a202c\">%s</text>", left, _svg_escape(title)))

    for tick in xticks
        x = left + (tick - xmin) / (xmax - xmin) * plot_width
        push!(lines, @sprintf("<line x1=\"%.2f\" y1=\"%d\" x2=\"%.2f\" y2=\"%d\" stroke=\"#e2e8f0\" stroke-width=\"1\"/>", x, top, x, top + plot_height))
        push!(lines, @sprintf("<text x=\"%.2f\" y=\"%d\" text-anchor=\"middle\" font-family=\"Arial\" font-size=\"12\" fill=\"#4a5568\">%.2f</text>", x, top + plot_height + 24, tick))
    end

    for tick in yticks
        y = top + plot_height - (tick - ymin) / (ymax - ymin) * plot_height
        push!(lines, @sprintf("<line x1=\"%d\" y1=\"%.2f\" x2=\"%d\" y2=\"%.2f\" stroke=\"#e2e8f0\" stroke-width=\"1\"/>", left, y, left + plot_width, y))
        push!(lines, @sprintf("<text x=\"%d\" y=\"%.2f\" text-anchor=\"end\" dominant-baseline=\"middle\" font-family=\"Arial\" font-size=\"12\" fill=\"#4a5568\">%.3f</text>", left - 12, y, tick))
    end

    push!(lines, @sprintf("<rect x=\"%d\" y=\"%d\" width=\"%d\" height=\"%d\" fill=\"none\" stroke=\"#2d3748\" stroke-width=\"1.5\"/>", left, top, plot_width, plot_height))
    push!(lines, @sprintf("<text x=\"%d\" y=\"%d\" text-anchor=\"middle\" font-family=\"Arial\" font-size=\"15\" fill=\"#1a202c\">%s</text>", left + plot_width ÷ 2, height - 20, _svg_escape(xlabel)))
    push!(lines, @sprintf("<text x=\"25\" y=\"%d\" text-anchor=\"middle\" font-family=\"Arial\" font-size=\"15\" fill=\"#1a202c\" transform=\"rotate(-90 25 %d)\">%s</text>", top + plot_height ÷ 2, top + plot_height ÷ 2, _svg_escape(ylabel)))

    legend_x = left + plot_width + 24
    legend_y = top + 10

    for (idx, item) in enumerate(series)
        color = item.color
        points = _polyline_points(item.x, item.y, xmin, xmax, ymin, ymax, left, top, plot_width, plot_height)
        push!(lines, @sprintf("<polyline fill=\"none\" stroke=\"%s\" stroke-width=\"2.5\" points=\"%s\"/>", color, points))
        ly = legend_y + 26 * (idx - 1)
        push!(lines, @sprintf("<line x1=\"%d\" y1=\"%d\" x2=\"%d\" y2=\"%d\" stroke=\"%s\" stroke-width=\"3\"/>", legend_x, ly, legend_x + 24, ly, color))
        push!(lines, @sprintf("<text x=\"%d\" y=\"%d\" font-family=\"Arial\" font-size=\"13\" dominant-baseline=\"middle\" fill=\"#1a202c\">%s</text>", legend_x + 32, ly, _svg_escape(item.label)))
    end

    push!(lines, "</svg>")
    return join(lines, "\n")
end

function _simulation_input_series(result)
    return (
        x = result.time,
        y = result.input,
        label = "Step input",
        color = "#0f4c81",
    )
end

function _normalize_output(result)
    initial = first(result.output)
    final = last(result.output)
    delta = final - initial
    if abs(delta) <= 1e-9
        return fill(0.0, length(result.output))
    end
    return [(y - initial) / delta for y in result.output]
end

function plot_input(input_result; savepath = nothing)
    if input_result isa SimulationResult
        series = [_simulation_input_series(input_result)]
    elseif input_result isa NamedTuple && (:time in keys(input_result)) && (:input in keys(input_result))
        series = [(x = input_result.time, y = input_result.input, label = "Step input", color = "#0f4c81")]
    else
        throw(ArgumentError("plot_input expects a SimulationResult or a named tuple with :time and :input"))
    end

    svg = _line_plot_svg(series; title = "Common Step Input", xlabel = "Time [s]", ylabel = "Speed error")
    isnothing(savepath) || _write_svg(svg, savepath)
    return svg
end

function plot_outputs(results; savepath = nothing)
    series = [
        (x = r.time, y = r.output, label = string(r.model, " ", r.family), color = _PLOT_COLORS[mod1(i, length(_PLOT_COLORS))])
        for (i, r) in enumerate(results)
    ]
    svg = _line_plot_svg(series; title = "Governor Output Comparison", xlabel = "Time [s]", ylabel = "Output")
    isnothing(savepath) || _write_svg(svg, savepath)
    return svg
end

function plot_normalized_outputs(results; savepath = nothing)
    series = [
        (x = r.time, y = _normalize_output(r), label = string(r.model, " ", r.family), color = _PLOT_COLORS[mod1(i, length(_PLOT_COLORS))])
        for (i, r) in enumerate(results)
    ]
    svg = _line_plot_svg(series; title = "Normalized Output Comparison", xlabel = "Time [s]", ylabel = "Normalized output")
    isnothing(savepath) || _write_svg(svg, savepath)
    return svg
end

function plot_gate_trajectories(results; savepath = nothing)
    series = [
        (x = r.time, y = r.gate, label = string(r.model, " ", r.family), color = _PLOT_COLORS[mod1(i, length(_PLOT_COLORS))])
        for (i, r) in enumerate(results)
    ]
    svg = _line_plot_svg(series; title = "Gate Trajectory Comparison", xlabel = "Time [s]", ylabel = "Gate position")
    isnothing(savepath) || _write_svg(svg, savepath)
    return svg
end

## ============================================================
## plot_theme.jl
## Shared plotting theme for benchmark reports
## Defines consistent fonts, colors, line styles, sizes
## ============================================================

using Plots

# Color palette: IEEE/ISO technical standard
const PALETTE = Dict(
    :primary        => RGB(0.1, 0.4, 0.7),      # Dark blue
    :secondary      => RGB(0.9, 0.5, 0.1),      # Orange
    :tertiary       => RGB(0.2, 0.7, 0.2),      # Green
    :quaternary     => RGB(0.8, 0.2, 0.2),      # Red
    :accent5        => RGB(0.6, 0.1, 0.6),      # Purple
    :neutral_dark   => RGB(0.2, 0.2, 0.2),      # Near-black
    :neutral_light  => RGB(0.8, 0.8, 0.8),      # Light gray
)

# Line styles for overlay comparisons
const LINE_STYLES = [
    :solid,         # First model/controller
    :dash,          # Second
    :dashdot,       # Third
    :dot,           # Fourth
]

const LINE_WIDTHS = [2.5, 2.2, 2.0, 1.8]
const MARKER_SIZES = [5.0, 4.5, 4.0, 3.5]

# Font sizes (pt)
const FONT_SIZE_TITLE = 13
const FONT_SIZE_AXIS = 11
const FONT_SIZE_LEGEND = 9
const FONT_SIZE_TICK = 10

# Figure dimensions (px → mm for LaTeX)
const FIGURE_WIDTH_MM = 160    # 92% textwidth ≈ 160mm
const FIGURE_HEIGHT_MM = 100

# Return a common theme for all plots
function theme_benchmark()
    return Plots.theme_dark(
        palette=:Set1_4,
        size=(Int(FIGURE_WIDTH_MM * 3.78), Int(FIGURE_HEIGHT_MM * 3.78)),  # 96 DPI
        margin=5Plots.mm,
        legend=:bottomright,
        grid=true,
        gridlinewidth=0.5,
        gridopacity=0.3,
        framewidth=1.5,
        tickfontsize=FONT_SIZE_TICK,
        guidefontsize=FONT_SIZE_AXIS,
        legendfontsize=FONT_SIZE_LEGEND,
        labelfontsize=FONT_SIZE_TITLE,
        background_color=RGB(0.95, 0.95, 0.95),
        plot_background_color=:white,
    )
end

# Color selector for model/controller index
function get_color(idx::Int)
    colors = [PALETTE[:primary], PALETTE[:secondary], PALETTE[:tertiary],
              PALETTE[:quaternary], PALETTE[:accent5]]
    return colors[mod1(idx, length(colors))]
end

# Line style selector
function get_linestyle(idx::Int)
    return LINE_STYLES[mod1(idx, length(LINE_STYLES))]
end

# Shorthand plot defaults
function plot_defaults()
    return (
        linewidth=2.5,
        legend=true,
        grid=true,
        framestyle=:box,
        dpi=150,
    )
end

export PALETTE, get_color, get_linestyle, theme_benchmark, plot_defaults,
       FONT_SIZE_TITLE, FONT_SIZE_AXIS, FONT_SIZE_LEGEND, FONT_SIZE_TICK,
       LINE_STYLES, LINE_WIDTHS, MARKER_SIZES, FIGURE_WIDTH_MM, FIGURE_HEIGHT_MM

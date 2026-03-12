"""
    BenchmarkParams

Shared benchmark parameter set used across all governor models where meaningful.
"""
Base.@kwdef struct BenchmarkParams
    R::Float64 = 0.05
    Ktr::Float64 = 0.6
    Tr::Float64 = 4.0
    Tg::Float64 = 0.25
    Tw::Float64 = 1.8
    Kq::Float64 = 1.0
    alpha::Float64 = 0.12
    Kp::Float64 = 3.0
    Ki::Float64 = 0.7
    Kd::Float64 = 0.25
    Td::Float64 = 0.5
    GRmin::Float64 = -0.12
    GRmax::Float64 = 0.12
    Ktdc::Float64 = 6.0
    Ttdc::Float64 = 3.0
    Twp::Float64 = 1.0
    Ts::Float64 = 3.5
    Tws::Float64 = 2.2
    Dt::Float64 = 0.35
    Kpt::Float64 = 1.0
    tstep::Float64 = 5.0
    amplitude::Float64 = 0.01
    saveat::Float64 = 0.025
end

"""
    SimulationResult

Container for a single model simulation on the common benchmark grid.
"""
struct SimulationResult
    model::Symbol
    family::String
    time::Vector{Float64}
    states::Matrix{Float64}
    output::Vector{Float64}
    gate::Vector{Float64}
    input::Vector{Float64}
    metadata::Dict{String,Any}
end

"""
    MetricSummary

Scalar summary statistics computed from the common step experiment.
"""
struct MetricSummary
    model::Symbol
    family::String
    output_name::String
    initial::Float64
    final::Float64
    peak::Float64
    minimum::Float64
    net_change::Float64
    overshoot_percent::Union{Float64,Missing}
    rise_time::Union{Float64,Missing}
    settling_time::Union{Float64,Missing}
    steady_state_gain::Union{Float64,Missing}
    initial_slope::Float64
    iae::Float64
    ise::Float64
end

default_parameters() = BenchmarkParams()

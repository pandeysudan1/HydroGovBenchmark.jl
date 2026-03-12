family_name(::Val{:M3}) = "PID electro-hydraulic governor"
state_names(::Val{:M3}) = (:xi, :xd, :yg, :q)
initial_state(::Val{:M3}, ::BenchmarkParams) = [0.0, 0.0, 0.0, 0.0]

function model_dynamics!(::Val{:M3}, du, u, params::BenchmarkParams, t)
    e = step_input(t; tstep = params.tstep, amplitude = params.amplitude)
    xi, xd, yg, q = u
    du[1] = e
    du[2] = (e - xd) / params.Td
    upid = params.Kp * e + params.Ki * xi + params.Kd * (e - xd) / params.Td
    du[3] = clamp(upid - yg, params.GRmin, params.GRmax) / params.Tg
    du[4] = (yg - q) / params.Tw
    return nothing
end

model_output(::Val{:M3}, u, ::BenchmarkParams) = u[4]
model_gate(::Val{:M3}, u) = u[3]

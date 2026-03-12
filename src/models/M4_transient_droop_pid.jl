family_name(::Val{:M4}) = "Transient droop compensated PID"
state_names(::Val{:M4}) = (:xi, :xd, :xtdc, :yg, :q)
initial_state(::Val{:M4}, ::BenchmarkParams) = [0.0, 0.0, 0.0, 0.0, 0.0]

function model_dynamics!(::Val{:M4}, du, u, params::BenchmarkParams, t)
    e = step_input(t; tstep = params.tstep, amplitude = params.amplitude)
    xi, xd, xtdc, yg, q = u
    du[1] = e
    du[2] = (e - xd) / params.Td
    du[3] = (abs(e) - xtdc) / params.Ttdc
    upid = params.Kp * e + params.Ki * xi + params.Kd * (e - xd) / params.Td
    reff = params.R + params.Ktdc * xtdc
    ugov = upid - e / max(reff, eps())
    du[4] = clamp(ugov - yg, params.GRmin, params.GRmax) / params.Tg
    du[5] = (yg - q) / params.Tw
    return nothing
end

model_output(::Val{:M4}, u, ::BenchmarkParams) = u[5]
model_gate(::Val{:M4}, u) = u[4]

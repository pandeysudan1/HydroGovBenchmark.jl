family_name(::Val{:M5}) = "Surge-tank extended governor"
state_names(::Val{:M5}) = (:xi, :xd, :yg, :qp, :zs, :qt)
initial_state(::Val{:M5}, ::BenchmarkParams) = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

function model_dynamics!(::Val{:M5}, du, u, params::BenchmarkParams, t)
    e = step_input(t; tstep = params.tstep, amplitude = params.amplitude)
    xi, xd, yg, qp, zs, qt = u
    du[1] = e
    du[2] = (e - xd) / params.Td
    upid = params.Kp * e + params.Ki * xi + params.Kd * (e - xd) / params.Td
    du[3] = clamp(upid - yg, params.GRmin, params.GRmax) / params.Tg
    du[4] = (yg - qp) / params.Twp
    du[5] = (qp - qt) / params.Ts
    du[6] = (zs - params.Dt * qt) / params.Tws
    return nothing
end

model_output(::Val{:M5}, u, params::BenchmarkParams) = params.Kpt * u[6] * (1 + 0.15 * u[3])
model_gate(::Val{:M5}, u) = u[3]

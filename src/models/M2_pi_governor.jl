family_name(::Val{:M2}) = "PI governor"
state_names(::Val{:M2}) = (:xi, :yg, :q)
initial_state(::Val{:M2}, ::BenchmarkParams) = [0.0, 0.0, 0.0]

function model_dynamics!(::Val{:M2}, du, u, params::BenchmarkParams, t)
    e = step_input(t; tstep = params.tstep, amplitude = params.amplitude)
    xi, yg, q = u
    du[1] = e
    du[2] = (params.Kp * e + params.Ki * xi - yg) / params.Tg
    du[3] = (yg - q) / params.Tw
    return nothing
end

model_output(::Val{:M2}, u, ::BenchmarkParams) = u[3]
model_gate(::Val{:M2}, u) = u[2]

family_name(::Val{:M1}) = "IEEE dashpot governor"
state_names(::Val{:M1}) = (:xw, :yg, :q)
initial_state(::Val{:M1}, ::BenchmarkParams) = [0.0, 0.0, 0.0]

function model_dynamics!(::Val{:M1}, du, u, params::BenchmarkParams, t)
    e = step_input(t; tstep = params.tstep, amplitude = params.amplitude)
    xw, yg, q = u
    du[1] = (e - xw) / params.Tr
    uc = (xw + params.Ktr * e) / params.R
    du[2] = (uc - yg) / params.Tg
    du[3] = (yg - q) / params.Tw
    return nothing
end

model_output(::Val{:M1}, u, params::BenchmarkParams) = params.Kq * u[3] * (1 - params.alpha * u[3])
model_gate(::Val{:M1}, u) = u[2]

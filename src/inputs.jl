"""
    step_input(t; tstep=5.0, amplitude=0.01)

Common speed-error benchmark input.
"""
function step_input(t; tstep::Float64 = 5.0, amplitude::Float64 = 0.01)
    return t < tstep ? 0.0 : amplitude
end

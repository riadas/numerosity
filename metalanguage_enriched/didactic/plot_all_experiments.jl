all_languages_bool = false

# (1) base evolution plot (UB vs. U)
include("plot_base_result.jl")

# (2) parameter sensitivity of base evolution plot, i.e. post-three CP-knower (parameters varied: memory cost, discovery cost) (UB vs. U)
include("plot_param_effects.jl")

# (3) intervention effects: how additional low/high-number counting/individual-word training affects timing of CP induction (UB vs. U)
include("plot_intervention_effects.jl")

# (4) intervention effects parameter sensitivity: effect of size of intervention (UB vs. U)
include("plot_intervention_effects_parameter_sensitivity.jl")

# (5) parameter sensitivity of post-CP mapper/unit stages: UB vs. U
include("plot_param_effects_multiple_CP_stages.jl")

# (6) infinity discovery added to base evolution plot (UB vs. U)
include("plot_infinity_discovery.jl")

# (7) parameter sensitivity of post-productive-syntax infinity discovery (UB vs. U)
include("plot_infinity_discovery_parameter_sensitivity.jl")
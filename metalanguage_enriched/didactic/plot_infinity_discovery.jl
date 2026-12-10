model_file_name = "plot_stage6_updated_task_dist.jl"
infinity_languages_bool = true
compute_base = true
define_langs = true
include(model_file_name)
compute_base = false
define_langs = false
# PARAMS

transition_prob_identity_base = 0.975
transition_prob_identity_rate = 0.004 # 0.0003
transition_prob_base = 20.0 # 2
utility_base = 20.0

time_step_unit = 0.1 # 0.0005 # 0.00005 
num_time_steps = 1000

gamma_c = 1.2 # 1.0 # 1.2
cost_c = 0.5 # 0.015 # 0.008

# rate at which CP induction `@relate` discovery cost from 3+ knower stage linearly decreases with time
relate_factor_coefficient = 0.43 # below option can also be experimented with! (new)
# relate_factor_coefficient = sqrt(utility_base / transition_prob_base) * 0.26 # 0.39

(individual_dist_plot, 
grouped_dist_plot, 
accuracy_plot, 
memory_cost_plot, 
computation_cost_plot, 
line_plot, 
maxs,
max_utility_plot, 
dist_plot, 
max_lot_plot,
max_lots,
CP_arrival_time,
one_arrival_time,
two_arrival_time) = run_test("english", false, true, param_effects_memory_mod = Dict(["CP" => 0.0, "CP_extra" => 0.0, "infinity" => 0.0]), param_effects_distance_mod = Dict(["CP" => 0.0, "CP_extra" => 1.0, "infinity" => 1.0]), override_recompute=false, infinity_task_intervention=true)

# plot(line_plot, max_utility_plot, dist_plot, max_lot_plot, layout=(4, 1), size=(1000, 2000), legend=false, linewidth=3)
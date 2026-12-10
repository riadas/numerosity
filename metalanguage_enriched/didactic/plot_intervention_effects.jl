# compute baseline CP arrival time
# model_file_name = "plot_stage3.jl"
# model_file_name = "plot_stage4_morphology.jl"
# model_file_name = "plot_stage5_extra_hypotheses.jl"
model_file_name = "plot_stage6_updated_task_dist.jl"
# global repeat_suffix = "_repeat2"

include(model_file_name)
test_name = "english"
println("INTERVENTION REPEAT 0")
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
baseline_CP_arrival_time,
one_arrival_time,
two_arrival_time) = run_test(test_name, false, param_effects_memory_mod = Dict(["CP" => 2.0, "CP_extra" => 0.0, "infinity" => 0.0]), override_recompute=true)

# compute CP arrival time given interventions at the three-knower stage
intervention_arrival_times = []

# compute baseline utility-only model CP arrival time
ts = findall(x -> x in ["CP knower", "CP mapper", "CP unit knower"], maxs)
utility_arrival_time_base = ts != [] ? ts[1] : -1

utility_model_arrival_times = []

intervention_params = [
    (true, false),
    (false, false),
    (true, true),
    (false, true),
]
labels = [
    "low number\nwords", 
    "high number\nwords", 
    "low number\ncounts", 
    "high number\ncounts"
]

counting_task_proportions = []
relate_factor_reaches_one = []
all_relate_factors = []
push!(relate_factor_reaches_one, findall(x -> x == 1.0, relate_factors) != [] ? findall(x -> x == 1.0, relate_factors)[1] : relate_factors[end])
push!(all_relate_factors, relate_factors)
for i in 1:length(intervention_params)
    println("INTERVENTION REPEAT $(i)")
    @show i
    include(model_file_name)
    ip = intervention_params[i]
    low_param, count_param = ip
    (individual_dist_plot, 
    grouped_dist_plot, 
    accuracy_plot, 
    memory_cost_plot, 
    computation_cost_plot, 
    line_plot, 
    maxs, # compute utility-only CP arrival time
    max_utility_plot, 
    dist_plot, 
    max_lot_plot,
    max_lots,
    arrival_time, # new CP arrival time
    one_arrival_time,
    two_arrival_time) = run_test(test_name, false, true, low_param, count_param, param_effects_memory_mod = Dict(["CP" => 2.0, "CP_extra" => 0.0, "infinity" => 0.0]), override_recompute=true, intervention_scale=3.0)

    ts = findall(x -> x in ["CP knower", "CP mapper", "CP unit knower"], maxs)
    utility_only_arrival_time = ts != [] ? ts[1] : -1
    push!(utility_model_arrival_times, utility_only_arrival_time)

    println("""$(replace(labels[i], "\n" => " ")): $(arrival_time)""")
    push!(intervention_arrival_times, arrival_time)
    push!(counting_task_proportions, counting_task_proportion)
    push!(relate_factor_reaches_one, findall(x -> x == 1.0, relate_factors) != [] ? findall(x -> x == 1.0, relate_factors)[1] : -1)
    push!(all_relate_factors, relate_factors)
end

println(labels)
println(intervention_arrival_times)
println(counting_task_proportions)
@show intervention_arrival_times
# intervention plot
# x = (1 .- intervention_arrival_times ./ baseline_CP_arrival_time) * 100
x = (baseline_CP_arrival_time .- intervention_arrival_times) * 24 / baseline_CP_arrival_time
# x = (1 .- [1053, 949, 944, 949] ./ 1106) * 100
p1 = bar(labels, x, legend=false, xtickfontsize=12, xlabel="Intervention Type", ylabel="% Reduction", ytickfontsize=12, yguidefontsize=18, xguidefontsize=18, title="Reduction in CP-Knower Acquisition Time\nvs. Intervention Type", titlefontsize=21, annotationfontsize=1, ylims=(0.0, 4.0), size=(1000, 1000));
annotate!(labels, x, map(a -> "$(round(a, digits=2)) months", x), :bottom);

@show utility_model_arrival_times
# intervention plot
# x = (1 .- utility_model_arrival_times ./ utility_arrival_time_base) * 100
x = (utility_arrival_time_base .- utility_model_arrival_times) * 24 / baseline_CP_arrival_time
# x = (1 .- [1053, 949, 944, 949] ./ 1106) * 100
p2 = bar(labels, x, legend=false, xtickfontsize=12, xlabel="Intervention Type", ylabel="% Reduction", ytickfontsize=12, yguidefontsize=18, xguidefontsize=18, title="Reduction in CP-Knower Acquisition Time\nvs. Intervention Type", titlefontsize=21, annotationfontsize=1, ylims=(0.0, 4.0), size=(1000, 1000));
annotate!(labels, x, map(a -> "$(round(a, digits=2)) months", x), :bottom);



plot(p1, p2, layout=(1, 2), size=(2000, 1000), ylims=(0, 5))
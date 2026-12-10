model_file_name = "plot_stage6_updated_task_dist.jl"
include(model_file_name)

function check_phase_order(phase_list, first_phase_prefixes, second_phase_prefixes, missing_index; first_full_match=false, second_full_match=false)
    indices = []
    all_prefixes = [first_phase_prefixes, second_phase_prefixes]
    full_match_bools = [first_full_match, second_full_match]
    for i in 1:2
        prefixes = all_prefixes[i]
        full_match_bool = full_match_bools[i]

        phase_indices = findall(x -> foldl(|, map(y -> full_match_bool ? (y == x) : occursin(y, x), prefixes), init=false), phase_list)
        phase_index = phase_indices == [] ? missing_index : phase_indices[1]
        push!(indices, phase_index)
    end

    @show indices
    (indices[1] < indices[2] ? 1.0 : 0.0, indices)
end

results = []

non_plot_results = []

# distance_modifiers = [1, 1/2, 1/3, 1/4, 1/5, 1/6, 1/7, 1/8, 1/9, 1/10] # collect(0:1:8)
distance_modifiers = [1]
modifiers = collect(-1.0:0.02:0.0) # collect(-1.0:0.02:0.0)

for distance_modifier_index in 1:length(distance_modifiers)
    @show distance_modifier_index 
    distance_modifier = distance_modifiers[distance_modifier_index]
    @show distance_modifier 
    
    utility_results = []
    MAP_results = []

    all_utility_indices = []
    all_full_indices = []

    for modifier_index in 1:length(modifiers)
        @show modifier_index 
        modifier = modifiers[modifier_index]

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
        two_arrival_time) = run_test("english", false, param_effects_distance_mod = Dict(["CP" => 0.0, "CP_extra" => distance_modifier, "infinity" => 1.0]), param_effects_memory_mod = Dict(["CP" => 0.0, "CP_extra" => modifier, "infinity" => 0.0]), override_recompute=true) # 8.630423783253967

        # utility order check
        utility_correct_order, _ = check_phase_order(maxs, ["CP knower", "CP mapper", "CP unit knower"], ["E"], length(max_lots) + 1, first_full_match=true)
        MAP_correct_order, _ = check_phase_order(max_lots, ["CP knower", "CP mapper", "CP unit knower"], ["E"], length(max_lots) + 1, first_full_match=true)

        push!(utility_results, utility_correct_order)
        push!(MAP_results, MAP_correct_order)

        _, utility_indices = check_phase_order(maxs, ["CP knower", "CP mapper", "CP unit knower"], ["E", "mapper", "unit"], length(max_lots) + 1, first_full_match=true)
        _, full_indices = check_phase_order(max_lots, ["CP knower", "CP mapper", "CP unit knower"], ["E", "mapper", "unit"], length(max_lots) + 1, first_full_match=true)

        push!(all_utility_indices, utility_indices)
        push!(all_full_indices, full_indices)
    end

    utility_valid_plot = bar(ones(length(modifiers)), color = map(i -> [:red, :green][Int(i) + 1], utility_results), xrotation=305, size=(600, 100), legend=false, xlabel="LoT Stage", ylims=(0.0, 1.0), linecolor=:match, bar_width=1)
    MAP_valid_plot = bar(ones(length(modifiers)), color = map(i -> [:red, :green][Int(i) + 1], MAP_results), xrotation=305, size=(600, 100), legend=false, xlabel="LoT Stage", ylims=(0.0, 1.0), linecolor=:match, bar_width=1)

    push!(results, (distance_modifier, utility_valid_plot, MAP_valid_plot))
    push!(non_plot_results, (utility_results, MAP_results, all_utility_indices, all_full_indices))

    # plot(utility_valid_plot, MAP_valid_plot, layout=(2,1), size=(1000, 200))
end

utility_plot = results[1][2]
plots = [utility_plot, map(r -> r[end], results)...]

plot(plots..., layout=(length(plots), 1), size=(1000, 120 * length(plots)), xlabel="", bar_width=1)

plot(map(p -> bar(p, bar_width=1, linecolor=:match), plots)..., layout=(length(plots), 1), size=(500, 50 * length(plots)), xlabel="", xticks=false, yticks=false)

# plot evolution of phase arrival times 
utility_syntax_arrival_times = map(r -> map(x -> x[1], r[3]), non_plot_results)
utility_infinity_arrival_times = map(r -> map(x -> x[2], r[3]), non_plot_results)

full_syntax_arrival_times = map(r -> map(x -> x[1], r[4]), non_plot_results)
full_infinity_arrival_times = map(r -> map(x -> x[2], r[4]), non_plot_results)

p1s = []
p2s = []
for i in 1:length(distance_modifiers) 
    p1 = plot(modifiers, utility_syntax_arrival_times[i], color="mediumpurple1", label="U model: init CP arrival", linestyle=:dash, xlabel="Memory Cost Modifier (%)", ylabel="Arrival Time", title="U vs. UB: Productive Number Syntax & Infinity Understanding Acquisition Time\nvs. Infinity Memory Cost", xguidefontsize=8, yguidefontsize=8, titlefontsize=9, legend=:left)
    plot!(modifiers, utility_infinity_arrival_times[i], color="purple4", label="U model: CP mapper/unit arrival", linestyle=:dash)
    plot!(modifiers, full_syntax_arrival_times[i], color="mediumpurple1", label="UB model: init CP arrival")
    plot!(modifiers, full_infinity_arrival_times[i], color="purple4", label="UB model: CP mapper/unit arrival")

    p2 = plot(modifiers, full_infinity_arrival_times[i] .- full_syntax_arrival_times[i], color="blue", label="UB model: init-CP-relative mapper/unit arrival")
    plot!(modifiers, utility_infinity_arrival_times[i] .- utility_syntax_arrival_times[i], color="blue", linestyle=:dash, label="U model: init-CP-relative mapper/unit arrival")
    plot!(modifiers, zeros(length(modifiers)), color="black")

    push!(p1s, p1)
    push!(p2s, p2)
end


# plot(p1s[1], p2s[1], layout=(2, 1), size=(750, 750))

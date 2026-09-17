model_file_name = "plot_stage6_updated_task_dist.jl"
include(model_file_name)

(individual_dist_plot, 
grouped_dist_plot, 
accuracy_plot, 
memory_cost_plot, 
computation_cost_plot, 
english_line_plot, 
english_maxs,
english_max_utility_plot, 
dist_plot, 
max_lot_plot,
max_lots,
CP_arrival_time,
one_arrival_time,
two_arrival_time) = run_test("english", false)

english_plots = [individual_dist_plot, dist_plot, max_lot_plot]
english_arrival_times = [one_arrival_time, two_arrival_time, CP_arrival_time]

include(model_file_name)
(individual_dist_plot, 
grouped_dist_plot, 
accuracy_plot, 
memory_cost_plot, 
computation_cost_plot, 
slovenian_line_plot, 
slovenian_maxs,
slovenian_max_utility_plot, 
dist_plot, 
max_lot_plot,
max_lots,
CP_arrival_time,
one_arrival_time,
two_arrival_time) = run_test("slovenian", false)

slovenian_plots = [individual_dist_plot, dist_plot, max_lot_plot]
slovenian_arrival_times = [one_arrival_time, two_arrival_time, CP_arrival_time]

include(model_file_name)
(individual_dist_plot, 
grouped_dist_plot, 
accuracy_plot, 
memory_cost_plot, 
computation_cost_plot, 
chinese_line_plot, 
chinese_maxs,
chinese_max_utility_plot, 
dist_plot, 
max_lot_plot,
max_lots,
CP_arrival_time,
one_arrival_time,
two_arrival_time) = run_test("chinese", false)

chinese_plots = [individual_dist_plot, dist_plot, max_lot_plot]
chinese_arrival_times = [one_arrival_time, two_arrival_time, CP_arrival_time]

cross_linguistic_plot = plot_cross_linguistic_diversity_results(english_plots, english_arrival_times, chinese_plots, chinese_arrival_times, slovenian_plots, slovenian_arrival_times)

cross_linguistic_plot

plot(cross_linguistic_plot[1], cross_linguistic_plot[2], layout=(2, 1))

# i = 1
# langs = ["english", "slovenian", "chinese"]
# for maxs in [english_maxs, slovenian_maxs, chinese_maxs]
#     CP_arrival_time = "CP knower" in maxs ? findall(x -> x == "CP knower", maxs)[1] : -1
#     one_arrival_time = (intersect(["one knower", "one knower singular no dual"], maxs) != []) ? findall(x -> x == "one knower" || x == "one knower singular no dual", maxs)[1] : -1
#     two_arrival_time = "two knower" in maxs ? findall(x -> x == "two knower", maxs)[1] : -1

#     println("one, two, CP")
#     println(langs[i])
#     println("$(one_arrival_time), $(two_arrival_time), $(CP_arrival_time)")
    
#     i += 1
# end 
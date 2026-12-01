

orig_lang_name_to_tup_id = [
    "L00" => [],
    "L0" => [],
    "L1" => [1],
    "L2" => [1,2],
    "L3" => [1,2,3],
    "L4" => [1,2,3,4],
    "LX1" => [5],
    "LX2" => [5,5],
    "LX3" => [5,5,5],
    "L0E1" => [],
    "L0E2" => [],
    "L1E1" => [1],
    "L1E2" => [1],
    "L2E1" => [1,2],
    "L2E2" => [1,2],
    "L3E1" => [1,2,3],
    "L3E2" => [1,2,3],
    "L4E1" => [1,2,3,4],
    "L4E2" => [1,2,3,4]
]

function compute_tup_ids_for_init_languages(tup_size)
    orig_lang_name_to_tup_id_dict = Dict(orig_lang_name_to_tup_id)
    if tup_size == 5 
        unknown_val = 6
        max_len = 4
    else
        unknown_val = tup_size + 1
        max_len = tup_size
        for k in ["LX1", "LX2", "LX3"]
            delete!(orig_lang_name_to_tup_id_dict, k)
        end
    end

    final_dict = Dict()
    for (k, v) in orig_lang_name_to_tup_id_dict
        curr_len = length(v)
        final_dict[Tuple([v..., [unknown_val for i in 1:(max_len - curr_len)]...])] = k
    end

    final_dict
end

discovery_paths = [
    [1, 2, 3, "U"] => ["E", "3A"],
    [1, 2, 3, 4] => ["E", "4A"],
    [1, 2, 3, "A"] => ["E", "3A"],
    ["A", 2, 3, 4] => ["E"],

    [1, 2, "U", "U"] => ["2A"],
    [1, 2, "A", "U"] => ["2A"],
    [1, 2, "A", "A"] => ["2A"],
    [1, "A", "U", "U"] => ["1A"],
    [1, "A", "A", "U"] => ["1A"],
    [1, "A", "A", "U"] => ["1A"],

    ["A", "A", "U", "U"] => ["A"],
    ["A", "A", "A", "U"] => ["A"],
    ["A", "A", "A", "U"] => ["A"],
]

relational_LoT_ids = Dict([
    "E" => "L5",
    "A" => "LX0.5",
    "1A" => "LX1.5", 
    "2A" => "LX2.5", 
    "3A" => "LX3.5", 
    "4A" => "LX4.5" 
])

function compute_analogy_discovery_transitions(tup_size)
    tup_id_to_original_lang_dict = compute_tup_ids_for_init_languages(tup_size)
    
    discovery_paths_concrete = []
    if tup_size == 5 
        unknown_val = 6
        approx_val = 5
        for p in discovery_paths 
            push!(discovery_paths_concrete, Tuple(map(x -> x == "U" ? unknown_val : ((x == "A") ? approx_val : x), p[1])) => map(x -> relational_LoT_ids[x], p[2]))
        end
    else
        unknown_val = tup_size + 1

        discovery_paths_intermediate = filter(p -> !("A" in p[1]), discovery_paths)
        for p in discovery_paths_intermediate
            push!(discovery_paths_concrete, Tuple(map(x -> x == "U" ? unknown_val : x, p[1])) => map(x -> relational_LoT_ids[x], p[2]))
        end
    end

    init_lang_name_to_final_lang_names = Dict()
    for p in discovery_paths_concrete 
        tup = p[1]
        if tup in keys(tup_id_to_original_lang_dict)
            init_lang_name_to_final_lang_names[tup_id_to_original_lang_dict[tup]] = p[2]
        else
            i = findall(x -> x == tup, tups)[1]
            init_lang_name_to_final_lang_names["LXP$(i)"] = p[2]
        end
    end

    init_lang_name_to_final_lang_names
end

# compute_analogy_discovery_transitions(tup_size)
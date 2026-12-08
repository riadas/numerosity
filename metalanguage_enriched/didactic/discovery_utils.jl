

orig_lang_name_to_tup_id = [
    "L00" => [],
    "L0" => [],
    "L1" => [1],
    "L2" => [1,2],
    "L3" => [1,2,3],
    "L4" => [1,2,3,4],
    "LX1" => ["A"],
    "LX2" => ["A", "A"],
    "LX3" => ["A", "A", "A"],
    "L0E1" => [],
    "L0E2" => [],
    "L1E1" => [1],
    "L1E2" => [1],
    "L2E1" => [1,2],
    "L2E2" => [1,2],
    "L3E1" => [1,2,3],
    "L3E2" => [1,2,3],
    "L4E1" => [1,2,3,4],
    "L4E2" => [1,2,3,4],
]

function compute_tup_ids_for_init_languages(tup_size)
    orig_lang_name_to_tup_id_dict = Dict(orig_lang_name_to_tup_id)
    if tup_size == 5 
        unknown_val = 6
        max_len = 4
    else
        unknown_val = tup_size + 1
        max_len = tup_size
    end

    final_dict = Dict()
    for (k, v) in orig_lang_name_to_tup_id_dict
        curr_len = length(v)
        new_k = Tuple([map(x -> tup_size == 5 && x == "A" ? 5 : x, v)..., [unknown_val for i in 1:(max_len - curr_len)]...])
        if new_k in keys(final_dict)
            push!(final_dict[new_k], k) 
        else
            final_dict[new_k] = [k]
        end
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
    "2A" => "L2.5", 
    "3A" => "L3.5", 
    "4A" => "LX4.5" 
])

function compute_analogy_discovery_transitions(tup_size)
    tup_id_to_original_lang_dict = compute_tup_ids_for_init_languages(tup_size)
    discovery_paths_concrete = []

    if tup_size < 5 
        discovery_paths_ = filter(p -> !("A" in p[1]) || (p[1] in [["A", "U", "U", "U"], ["A", "A", "U", "U"], ["A", "A", "A", "U"]]), discovery_paths)

        if tup_size == 3 
            discovery_paths_ = filter(p -> p[1][end] != 4, discovery_paths_)
            discovery_paths_ = map(p -> p[1][1:end-1] => p[2],  discovery_paths_)
        end
    else
        discovery_paths_ = discovery_paths
    end

    if tup_size == 5 
        unknown_val = 6
        approx_val = 5
        for p in discovery_paths_
            push!(discovery_paths_concrete, Tuple(map(x -> x == "U" ? unknown_val : ((x == "A") ? approx_val : x), p[1])) => map(x -> relational_LoT_ids[x], p[2]))
        end
    else
        unknown_val = tup_size + 1

        for p in discovery_paths_
            push!(discovery_paths_concrete, Tuple(map(x -> x == "U" ? unknown_val : x, p[1])) => map(x -> relational_LoT_ids[x], p[2]))
        end
    end

    init_lang_name_to_final_lang_names = Dict()
    for p in discovery_paths_concrete 
        tup = p[1]
        if tup in keys(tup_id_to_original_lang_dict)
            l = tup_id_to_original_lang_dict[tup]
            for x in l 
                if !(x in keys(init_lang_name_to_final_lang_names))
                    init_lang_name_to_final_lang_names[x] = p[2]
                else
                    push!(init_lang_name_to_final_lang_names[x], p[2]...)
                end
                unique!(init_lang_name_to_final_lang_names[x])
            end
        else
            @show tup
            i = findall(x -> x == tup, tups)[1]
            l = "LXP$(i)"
            if !(l in keys(init_lang_name_to_final_lang_names))
                init_lang_name_to_final_lang_names["LXP$(i)"] = p[2]
            else
                push!(init_lang_name_to_final_lang_names[l], p[2]...)
            end
            unique!(init_lang_name_to_final_lang_names[l])
        end
    end

    if tup_size == 3 
        init_lang_name_to_final_lang_names["L4"] = ["LX4.5", "L5"]
        init_lang_name_to_final_lang_names["L4E1"] = ["LX4.5", "L5"]
        init_lang_name_to_final_lang_names["L4E2"] = ["LX4.5", "L5"]
    end

    # handle E1, E2 
    init_lang_name_to_final_lang_names_ = Dict()
    for k in keys(init_lang_name_to_final_lang_names)
        v = init_lang_name_to_final_lang_names[k]
        if occursin("E1", k)
            new_v = map(x -> x == "L5" ? "L6" : "$(x)E1", v)
        elseif occursin("E2", k) 
            new_v = map(x -> x == "L5" ? "L7" : "$(x)E2", v)
        else
            new_v = v
        end
        init_lang_name_to_final_lang_names_[k] = new_v
    end

    init_lang_name_to_final_lang_names_
end

compute_analogy_discovery_transitions(tup_size)
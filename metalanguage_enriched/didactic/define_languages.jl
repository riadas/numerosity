include("../run_inference.jl")

global tup_size = 5 # 4 # 3

function generate_languages(;all_languages=false, infinity_languages=false)
    language_names = map(x -> "L$(x)", 0:7)
    language_names = [language_names[1:3]..., "L2.5", "L3", "L3.5", language_names[5:end]...]

    language_names_pretty = [
        "L0_non_knower",
        "L1_one_knower",
        "L2_two_knower",
        "L2.5_two_knower_approx",
        "L3_three_knower",
        "L3.5_three_knower_approx",
        "L4_four_knower",
        "L5_CP_knower",
        "L6_CP_mapper",
        "L7_CP_unit_knower",
    ]

    # take initial specs from old run_inference.jl implementation
    global L0_spec = specs[3] # non-knower
    global L1_spec = specs[4] # one-knower
    global L2_spec = specs[5] # two-knower
    global L3_spec = specs[6] # three-knower

    # two-knower approx
    global L25_spec = deepcopy(L2_spec)
    L25_spec["approx"] = true

    # three-knower approx
    global L35_spec = deepcopy(L3_spec)
    L35_spec["approx"] = true

    # four-knower
    global L4_spec = deepcopy(L3_spec)
    L4_spec["four_definition"] = "set.value == 4"

    # CP-unit-knower
    global L7_spec = specs[end]
    L7_spec["parallel_individuation_limit"] = 4
    L7_spec["ANS_reconciled"] = true
    L7_spec["unit_add"] = "unit_add_final"

    # CP-mapper
    global L6_spec = deepcopy(L7_spec)
    L6_spec["ANS_reconciled"] = true
    L6_spec["unit_add"] = "unit_add_base"

    # CP-knower
    global L5_spec = deepcopy(L6_spec)
    L5_spec["ANS_reconciled"] = false
    L5_spec["unit_add"] = "unit_add_base"

    language_name_to_spec = Dict(map(i -> "L$(i)" => eval(Meta.parse("L$(i)_spec")), 0:7))
    language_name_to_spec["L2.5"] = L25_spec
    language_name_to_spec["L3.5"] = L35_spec

    # fully ANS-based specs
    LX1_spec = deepcopy(L1_spec)
    LX1_spec["one_definition"] = "set.value in [1, 2]"
    # LX1_spec["two_definition"] = "set.value != 1"

    LX2_spec = deepcopy(L2_spec)
    LX2_spec["one_definition"] = "set.value in [1, 2]"
    LX2_spec["two_definition"] = "set.value in [2, 3]"
    # LX2_spec["three_definition"] = "!(set.value in [1, 2])"


    LX3_spec = deepcopy(L3_spec)
    LX3_spec["one_definition"] = "set.value in [1, 2]"
    LX3_spec["two_definition"] = "set.value in [2, 3]"
    LX3_spec["three_definition"] = "set.value in [2, 3, 4]"
    # LX3_spec["four_definition"] = "!(set.value in [1, 2, 3])"

    LX4_spec = deepcopy(L1_spec)
    LX4_spec["one_definition"] = "set.value in [1, 2]"
    LX4_spec["approx"] = true

    LX5_spec = deepcopy(L1_spec)
    LX5_spec["one_definition"] = "set.value == 1"
    LX5_spec["approx"] = true

    LX6_spec = deepcopy(L1_spec)
    LX6_spec["one_definition"] = "set.value == 1"
    LX6_spec["two_definition"] = "set.value == 2"
    LX6_spec["three_definition"] = "set.value == 3"
    LX6_spec["four_definition"] = "set.value == 4"
    LX6_spec["approx"] = true

    language_name_to_spec["LX1"] = LX1_spec
    language_name_to_spec["LX2"] = LX2_spec
    language_name_to_spec["LX3"] = LX3_spec
    language_name_to_spec["LX0.5"] = LX4_spec
    language_name_to_spec["LX1.5"] = LX5_spec
    language_name_to_spec["LX4.5"] = LX6_spec



    language_names = [language_names..., "LX1", "LX2", "LX3", "LX0.5", "LX1.5", "LX4.5"]
    language_names_pretty = [language_names_pretty..., "LX1_ans_1", "LX2_ans_2", "LX3_ans_3", "LX0.5_ans_relate", "LX1.5_ans_relate", "LX4.5_ans_relate"]

    # extra LoTs, pre additional parameter sensitivity experiments
    extra_language_names = []
    for language_name in ["L0", "L1", "L2", "L3", "L4", "L2.5", "L3.5", "LX4.5"]
        spec = language_name_to_spec[language_name]

        # two variants: 1st is mapper only 
        new_spec1 = deepcopy(spec)
        new_spec1["ANS_reconciled"] = true
        new_spec1["unit_add"] = "unit_add_base"
        new_language_name1 = "$(language_name)E1"

        # two variants: 2nd is mapper + unit knower
        new_spec2 = deepcopy(spec)
        new_spec2["ANS_reconciled"] = true
        new_spec2["unit_add"] = "unit_add_final"
        new_language_name2 = "$(language_name)E2"        

        # add new specs
        language_name_to_spec[new_language_name1] = new_spec1
        language_name_to_spec[new_language_name2] = new_spec2
    
        # add to language name lists
        new_language_names = [new_language_name1, new_language_name2]
        new_language_names_pretty = ["$(new_language_name1)_CP_mapper_$(new_language_name1[1:4])", "$(new_language_name2)_CP_unit_knower_$(new_language_name2[1:4])"]
        
        push!(language_names, new_language_names...)
        push!(language_names_pretty, new_language_names_pretty...)
    end

    # extra infinity understanding languages 
    if infinity_languages 
        CP_language_names = ["L5", "L6", "L7"]
        syntax_and_infinity_value_pairs = [(false, true), (true, false), (true, true)]
        for language_name in CP_language_names 
            spec = language_name_to_spec[language_name]

            for p in syntax_and_infinity_value_pairs 
                new_spec = deepcopy(spec)
                new_spec["generative_syntax"] = p[1]
                new_spec["infinity_understanding"] = p[2]

                S_num = p[1] ? 2 : 1 
                I_num = p[2] ? 2 : 1
                new_language_name = "$(language_name)S$(S_num)I$(I_num)"
                new_language_name_pretty = "$(new_language_name)_$(new_language_name)_number_syntax_$(p[1])_infinity_$(p[2])"
            
                language_name_to_spec[new_language_name] = new_spec
                push!(language_names, new_language_name)
                push!(language_names_pretty, new_language_name_pretty)
            end
        end
    end

    tups = []
    if all_languages 
        # alternative PI-based specs
        alt_pi_language_names = []
        alt_pi_language_names_pretty = []
        alt_pi_language_specs = []

        if tup_size == 5
            max_tup_index = 4
            max_tup_value = 6
        else
            max_tup_index = tup_size
            max_tup_value = tup_size + 1
        end

        tups = collect(Iterators.product(map(x -> collect(1:max_tup_value), 1:max_tup_index)...))
        excluded_tups = map(s -> Tuple([collect(1:s-1)..., (zeros(Int, max_tup_index + 1 - s) .+ max_tup_value)...]), 1:(max_tup_index + 1))
        
        if tup_size == 5 
            excluded_tups = [excluded_tups..., [(5, 6, 6, 6), (5, 5, 6, 6), (5, 5, 5, 6)]...]
        end
        
        tups = filter(t -> !(t in excluded_tups), tups)

        for i in 1:length(tups)
            tup = tups[i]
            spec = deepcopy(L0_spec) 
            undefined_subset_indices = findall(x -> x == max_tup_value, tup)
            defined_subset_indices = findall(x -> x != max_tup_value, tup)
            undefined_definition_list = "[$(join(map(x -> nums_to_number_words[x], defined_subset_indices), ", "))]"
            undefined_definition = "not(map(x -> Base.invokelatest(x, set), $(undefined_definition_list)))"

            ans_vals = [[1, 2], [2, 3], [2, 3, 4], [3, 4, 5]] # ans1, ans2, ans3, ans4

            for n in defined_subset_indices
                if tup_size == 5 && tup[n] == 5 
                    spec["$(nums_to_number_words[n])_definition"] = "set.value in $(ans_vals[n])"
                else
                    spec["$(nums_to_number_words[n])_definition"] = "set.value == $(tup[n])"
                end
            end

            for n in [undefined_subset_indices..., collect((max_tup_index + 1):10)...]
                spec["$(nums_to_number_words[n])_definition"] = undefined_definition
            end
            base_name = "LXP$(i)"
            push!(alt_pi_language_names, base_name)
            push!(alt_pi_language_names_pretty, "$(base_name)_$(join(tup))")
            language_name_to_spec[base_name] = spec
        end

        push!(language_names, alt_pi_language_names...)
        push!(language_names_pretty, alt_pi_language_names_pretty...)
    end

    (language_names, language_names_pretty, language_name_to_spec, tups)    
end

# language_names, language_names_pretty, language_name_to_spec, tups = generate_languages(all_languages=true)
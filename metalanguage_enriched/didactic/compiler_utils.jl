function size(x::Expr, infinite_scale=1.0)
    s = 1
    for arg in x.args 
        s += size(arg, infinite_scale)
    end
    s
end

function size(x::Symbol, infinite_scale=1.0)
    x == :infinity ? (infinite_scale) : 1
end

function size(x::Union{Int, String, Bool, Nothing}, infinite_scale=1.0)
    1
end

function size(x::QuoteNode, infinite_scale=1.0)
    size(x.value, infinite_scale)
end

function size(x::LineNumberNode, infinite_scale=1.0)
    0
end

function compute_size(lang_str; infinite_scale=1.0)
    num_macros = count("@macro", lang_str)
    lang_str = replace(lang_str, "@macro" => "@macro begin")
    
    expr_str = """quote 
        $((lang_str))    
    end
    """

    expr = eval(Meta.parse(expr_str))
    size(expr, infinite_scale) - num_macros
end

function compute_size_of_file(file_path; infinite_scale=1.0)
    global text = ""
    open(file_path, "r") do f 
        global text = read(f, String)
    end

    compute_size(text, infinite_scale=infinite_scale)
end

function normalize(l)
    l = l .- minimum(l)
    l = l ./ maximum(l)
    l
end

function compute_memory_costs_compressed(language_name_to_type_system, alternate_generalizations; infinite_scale=10.0, normalized=true, param_effects_memory_mod=0.0)
    sizes = []
    L1_size = 0
    L5_size = 0
    L6_size = 0
    L7_size = 0
    for language_name in language_names
        s = compute_size(language_name_to_type_system[language_name][2], infinite_scale=infinite_scale * (param_effects_memory_mod isa Dict ? (1 + param_effects_memory_mod["infinity"]) : 1))
        push!(sizes, s)
        
        if language_name == "L1"
            L1_size = s
        elseif language_name == "L5"
            L5_size = s
        elseif language_name == "L6"
            L6_size = s
        elseif language_name == "L7"
            L7_size = s
        end
    end 

    # handle memory param effects: base CP and CP extra
    generalized_LoTs = vcat(collect(values(alternate_generalizations))...)
    updated_sizes = []
    for i in 1:length(language_names)
        language_name = language_names[i] 
        spec = language_name_to_spec[language_name]

        old_s = sizes[i]

        # base CP memory mod
        temp_removal = 0

        if spec["ANS_reconciled"] != default_spec["ANS_reconciled"]
            temp_removal += L6_size - L5_size
        end

        if spec["unit_add"] != default_spec["unit_add"]
            temp_removal += L7_size - L6_size
        end

        if spec["infinity_understanding"] 
            temp_removal += infinite_scale + 2
        end

        temp_removal += L1_size

        if language_name in [generalized_LoTs..., "L6", "L7"]
            new_s = (old_s - temp_removal) * (1 + (param_effects_memory_mod isa Dict ? param_effects_memory_mod["CP"] : 0.0)) + temp_removal
        else 
            new_s = old_s
        end

        # CP extra memory_mod
        scaled_component = 0
        if spec["ANS_reconciled"] != default_spec["ANS_reconciled"]
            scaled_component += L6_size - L5_size
        end

        if spec["unit_add"] != default_spec["unit_add"]
            scaled_component += L7_size - L6_size
        end

        if (spec["ANS_reconciled"] != default_spec["ANS_reconciled"]) || (spec["unit_add"] != default_spec["unit_add"])
            new_s = (new_s - scaled_component) + (1 + (param_effects_memory_mod isa Dict ? param_effects_memory_mod["CP_extra"] : 0.0)) * scaled_component
        end
        
        push!(updated_sizes, new_s)
    end

    if normalized 
        normalize(updated_sizes)
    else
        updated_sizes
    end

end
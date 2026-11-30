function size(x::Expr, infinite_scale=1.0)
    s = 1
    for arg in x.args 
        s += size(arg, infinite_scale)
    end
    s
end

function size(x::Symbol, infinite_scale=1.0)
    x == :infinite ? (infinite_scale isa Dict ? infinite_scale["default"] : infinite_scale) : 1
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

function compute_memory_costs_compressed(language_name_to_type_system; infinite_scale=1.0, normalized=true, param_effects_memory_mod=0.0)
    sizes = []
    for language_name in language_names[2:end]
        s = compute_size(language_name_to_type_system[language_name][2], infinite_scale=infinite_scale)
        push!(sizes, s)
        # TODO: add param_effects modifications (incl. proper infinite scale handling)
    end 

    if normalized 
        normalize(sizes)
    else
        sizes
    end
end
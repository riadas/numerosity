include("../../../base/base_semantics.jl")

global parallel_individuation_limit = 3

function singular(set::Exact)::Bool
    set.value == 1
end




function one(set::Union{Exact, Blur})::Bool
    set.value == 1
end

function two(set::Union{Exact, Blur})::Bool
    Base.invokelatest(eval(Meta.parse(nums_to_number_words[number_words_to_nums[string(StackTraces.stacktrace()[1].func)] - 1])), remove(set, Exact(1)))
end

function three(set::Union{Exact, Blur})::Bool
    Base.invokelatest(eval(Meta.parse(nums_to_number_words[number_words_to_nums[string(StackTraces.stacktrace()[1].func)] - 1])), remove(set, Exact(1)))
end

function four(set::Union{Exact, Blur})::Bool
    Base.invokelatest(eval(Meta.parse(nums_to_number_words[number_words_to_nums[string(StackTraces.stacktrace()[1].func)] - 1])), remove(set, Exact(1)))
end

function five(set::Exact)::Bool
    Base.invokelatest(eval(Meta.parse(nums_to_number_words[number_words_to_nums[string(StackTraces.stacktrace()[1].func)] - 1])), remove(set, Exact(1)))
end

function six(set::Exact)::Bool
    Base.invokelatest(eval(Meta.parse(nums_to_number_words[number_words_to_nums[string(StackTraces.stacktrace()[1].func)] - 1])), remove(set, Exact(1)))
end

function seven(set::Exact)::Bool
    Base.invokelatest(eval(Meta.parse(nums_to_number_words[number_words_to_nums[string(StackTraces.stacktrace()[1].func)] - 1])), remove(set, Exact(1)))
end

function eight(set::Exact)::Bool
    Base.invokelatest(eval(Meta.parse(nums_to_number_words[number_words_to_nums[string(StackTraces.stacktrace()[1].func)] - 1])), remove(set, Exact(1)))
end

function nine(set::Exact)::Bool
    Base.invokelatest(eval(Meta.parse(nums_to_number_words[number_words_to_nums[string(StackTraces.stacktrace()[1].func)] - 1])), remove(set, Exact(1)))
end

function ten(set::Exact)::Bool
    Base.invokelatest(eval(Meta.parse(nums_to_number_words[number_words_to_nums[string(StackTraces.stacktrace()[1].func)] - 1])), remove(set, Exact(1)))
end

# ANS
function five(set::Blur)::Bool
    sample(noise(set)) == number_words_to_nums[string(StackTraces.stacktrace()[1].func)]
end

function six(set::Blur)::Bool
    sample(noise(set)) == number_words_to_nums[string(StackTraces.stacktrace()[1].func)]
end

function seven(set::Blur)::Bool
    sample(noise(set)) == number_words_to_nums[string(StackTraces.stacktrace()[1].func)]
end

function eight(set::Blur)::Bool
    sample(noise(set)) == number_words_to_nums[string(StackTraces.stacktrace()[1].func)]
end

function nine(set::Blur)::Bool
    sample(noise(set)) == number_words_to_nums[string(StackTraces.stacktrace()[1].func)]
end

function ten(set::Blur)::Bool
    sample(noise(set)) == number_words_to_nums[string(StackTraces.stacktrace()[1].func)]
end

function list_syntax_next(word::String)::String 
    label(add(meaning(word), Exact(1)))
end

function represent_unknown(set::NumberRep, label::Union{String, CountRep})::NumberRep
    Exact(set.value)
end

function unit_add(set::NumberRep, prob=false)
    if !prob 
        nums_to_number_words(set.value + 1)
    else
        1.0
    end
end


function give_n(n::String, prob=false)
    f = eval(Meta.parse(n)) # definition of the number n
    matches = []
    for i in 1:max_num 
        set = Exact(i)
        if Base.invokelatest(f, set) 
            push!(matches, set)
        end
    end

    if matches != []
        prob ? 1/length(matches) : sample(matches)
    else
        prob ? 1/max_num : sample(map(i -> Exact(i), 1:max_num))
    end
end


function next_word(word::String)::String
    parts = split(word, " ")
    if length(parts) == 1 
        if parts[1] in number_words && word != number_words[end] 
            i = findall(x -> x == word, number_words)[1]
            number_words[i + 1]
        elseif parts[1] in decades
            "$(parts[1]) one"
        elseif parts[1] == "nineteen"
            "twenty"
        else
            ""
        end
    elseif parts[2] == "nine"
        if parts[1] != "ninety"
            i = findall(x -> x == parts[1], decades)[1]
            "$(decades[i + 1])"
        else
            "one hundred"
        end
    elseif parts[2] != "hundred"
        i = findall(x -> x == parts[2], number_words_small)[1]
        "$(parts[1]) $(number_words_small[i + 1])"
    else
        ""
    end
end


infinity_understanding = true


function how_many(set::NumberRep, prob=false)
    if set isa Exact 
        matches = []
        for word in keys(number_words_to_nums)
            f = eval(Meta.parse(word))
            if Base.invokelatest(f, set)
                push!(matches, word)
            end
        end 

        if matches != []
            actual_word = nums_to_number_words[set.value]
            if actual_word in matches 
                prob ? no_guess_prob * 1/length(matches) : sample(matches)
            else
                (1 - no_guess_prob) * 1/10
            end
        else
            prob ? 1/max_num : sample(collect(keys(number_words_to_nums)))
        end
    else
        # TODO: refactor below
        probs = Dict([
            5 => (1)
            6 => (1/3)
            7 => (1/5)
            8 => (1/6)
            9 => (1/6)
            10 => (1/6)
        ])

        prob ? probs[set.value] : noise(set)
    end
end

Base.isless(x::Exact, y::Blur) = x.value < y.value
Base.isless(x::Blur, y::Exact) = x.value < y.value

Base.isequal(x::Exact, y::Blur) = x.value == y.value
Base.isequal(x::Blur, y::Exact) = x.value == y.value

Base.isgreater(x::Exact, y::Blur) = x.value > y.value
Base.isgreater(x::Blur, y::Exact) = x.value > y.value

Base.isless(x::NumberWord, y::NumberWord) = x.value < y.value
Base.isgreater(x::NumberWord, y::NumberWord) = x.value > y.value

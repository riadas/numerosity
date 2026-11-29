include("../../../base/base_semantics.jl")

global parallel_individuation_limit = 4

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
        sample([nums_to_number_words[set.value + 1], nums_to_number_words[set.value + 2]])
    else
        number_word1 = nums_to_number_words[set.value]
        number_word2 = nums_to_number_words[set.value + 1]
        for i in 1:5 
            _ = Base.invokelatest(eval(Meta.parse(number_word1)), Exact(i))
            _ = Base.invokelatest(eval(Meta.parse(number_word2)), Exact(i))
        end
        0.5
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
    if word in number_words_small && word != number_words_small[end] 
        i = findall(x -> x == word, number_words_small)[1]
        number_words_small[i + 1]
    else
        ""
    end
end


infinity_understanding = false


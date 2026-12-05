
module Day05

import ..Util: undigits

function parse_file(fname::String)
    data = split(readchomp(joinpath(@__DIR__, fname)), r"[ \[\]]"; keepempty = false)
end

function f_append(s::AbstractString)
    n = parse(Int, s)
    return x -> 10x + n
end

function f_multiplication(s::AbstractString)
    n = parse(Int, @view s[2:end])
    return x -> x * n
end

function f_division(s::AbstractString)
    n = parse(Int, @view s[2:end])
    return x -> div(x, n)
end

function f_replacement(s::AbstractString)
    a, b = parse.(Int, split(s, "->"))
    return x -> map(d -> d == a ? b : d, digits(x)) |> undigits
end

function f_oct()
    return x -> parse(Int, string(x, base = 8))
end

function f_bksp()
    return x -> div(x, 10)
end

function make_buttons(v)
    map(v) do s
        if s[1] == '*'
            f_multiplication(s)
        elseif s[1] == '/'
            f_division(s)
        elseif s[1] == 'o'
            f_oct()
        elseif s[1] == 'b'
            f_bksp()
        elseif contains(s, "->")
            f_replacement(s)
        else
            f_append(s)
        end
    end
end

function d05_p1(fname::String = "input")
    buttons = make_buttons(parse_file(fname))
    numbers = Set{Int}([0])
    next_numbers = Set{Int}()
    result = copy(numbers)

    for _ = 1:3
        empty!(next_numbers)
        for n in numbers
            union!(next_numbers, mapreduce(f -> f(n), vcat, buttons))
        end

        union!(result, next_numbers)
        numbers, next_numbers = next_numbers, numbers
    end

    sum(result)
end

function d05_p2(fname::String = "input")
    buttons = make_buttons(parse_file(fname))
    numbers = Set{Int}([0])
    next_numbers = Set{Int}()

    while true
        empty!(next_numbers)
        for n in numbers
            union!(
                next_numbers,
                mapreduce(vcat, buttons) do f
                    (x = f(n)) > 9999 ? n : x
                end
            )
        end

        numbers == next_numbers && break
        numbers, next_numbers = next_numbers, numbers
    end

    sum(numbers)
end

end #module

using .Day05: d05_p1, d05_p2
export d05_p1, d05_p2

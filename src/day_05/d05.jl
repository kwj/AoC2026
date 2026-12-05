
module Day05

#=
Note: This program assumes that numbers in placeholders of [A->B] are less than 10.
=#

import ..Util: undigits

struct ControlPanel
    limiter::Bool
    addn::Vector{Int}
    mult::Vector{Int}
    divn::Vector{Int}
    rplmt::Vector{Tuple{Int, Int}}
    oct::Bool
    bksp::Bool
end

function parse_file(fname::String)
    split(readchomp(joinpath(@__DIR__, fname)), r"[ \[\]]"; keepempty = false)
end

function make_panel(buttons, limiter)
    a = Vector{Int}()
    m = Vector{Int}()
    d = Vector{Int}()
    r = Vector{Tuple{Int, Int}}()
    oct = false
    bksp = false

    for b in buttons
        if b[1] == '*'
            push!(m, parse(Int, @view b[2:end]))
        elseif b[1] == '/'
            push!(d, parse(Int, @view b[2:end]))
        elseif b[1] == 'o'
            oct = true
        elseif b[1] == 'b'
            bksp = true
        elseif contains(b, "->")
            push!(r, Tuple(parse.(Int, split(b, "->"))))
        else
            push!(a, parse(Int, b))
        end
    end

    ControlPanel(limiter, a, m, d, r, oct, bksp)
end

(p::ControlPanel)(n::Int) = p([n])

function (p::ControlPanel)(ns::Vector{Int})
    result = Vector{Int}()
    limit = 9_999

    for n in ns
        # Addition
        for x in p.addn
            tmp = 10n + x
            if p.limiter && tmp > limit
                tmp = n
            end
            push!(result, tmp)
        end

        # Multiplication
        for x in p.mult
            tmp = n * x
            if p.limiter && tmp > limit
                tmp = n
            end
            push!(result, tmp)
        end

        # Division
        for x in p.divn
            push!(result, div(n, x))
        end

        # Replacement
        for (a, b) in p.rplmt
            push!(result, map(d -> d == a ? b : d, digits(n)) |> undigits)
        end

        # Octal
        if p.oct
            tmp = parse(Int, string(n, base = 8))
            if p.limiter && tmp > limit
                tmp = n
            end
            push!(result, tmp)
        end

        # Backspace
        if p.bksp
            push!(result, div(n, 10))
        end
    end

    result
end

function d05_p1(fname::String = "input")
    panel = make_panel(parse_file(fname), false)

    numbers = Vector{Int}([0])
    next_numbers = Vector{Int}()
    result = Set{Int}([0])

    for _ = 1:3
        empty!(next_numbers)
        next_numbers = unique!(panel(numbers))

        union!(result, next_numbers)
        numbers, next_numbers = next_numbers, numbers
    end

    sum(result)
end

function d05_p2(fname::String = "input")
    panel = make_panel(parse_file(fname), true)

    numbers = Vector{Int}([0])
    next_numbers = Vector{Int}()

    while true
        empty!(next_numbers)
        next_numbers = unique!(panel(numbers))

        numbers == next_numbers && break
        numbers, next_numbers = next_numbers, numbers
    end

    sum(numbers)
end

end #module

using .Day05: d05_p1, d05_p2
export d05_p1, d05_p2

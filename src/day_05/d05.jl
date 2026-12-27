
module Day05

#=
Note: This program assumes that a number in placeholders of [A->B] is less than 10.
=#

struct ControlPanel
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

function make_panel(buttons)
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
            x, y = Tuple(parse.(Int, split(b, "->")))
            @assert 0 <= x < 10 && 0 <= y < 10 "The values must be 0 or greater and less than 10."
            push!(r, (x, y))
        else
            push!(a, parse(Int, b))
        end
    end

    ControlPanel(a, m, d, r, oct, bksp)
end

function (p::ControlPanel)(ns::Vector{Int})
    result = Vector{Int}()
    sizehint!(
        result,
        length(ns) * (
            length(p.addn) +
            length(p.mult) +
            length(p.divn) +
            length(p.rplmt) +
            (p.oct ? 1 : 0) +
            (p.bksp ? 1 : 0)
        )
    )

    for n in ns
        # Addition
        for x in p.addn
            push!(result, prevpow(10, x) * 10n + x)
        end

        # Multiplication
        for x in p.mult
            push!(result, n * x)
        end

        # Division
        for x in p.divn
            push!(result, div(n, x))
        end

        # Replacement
        for (a, b) in p.rplmt
            push!(result, rplmt(n, a, b))
        end

        # Octal
        if p.oct
            push!(result, oct(n))
        end

        # Backspace
        if p.bksp
            push!(result, div(n, 10))
        end
    end

    result
end

function (p::ControlPanel)(curr_tbl::Vector{Int}, next_tbl::Vector{Int})
    @assert length(curr_tbl) == length(next_tbl) "Both tables must be of the same size."
    limit = 9_999

    for n in curr_tbl
        isnegative(n) && continue

        # Addition
        for x in p.addn
            tmp = prevpow(10, x) * 10n + x
            if tmp > limit
                tmp = n
            end
            next_tbl[tmp + 1] = tmp
        end

        # Multiplication
        for x in p.mult
            tmp = n * x
            if tmp > limit
                tmp = n
            end
            next_tbl[tmp + 1] = tmp
        end

        # Division
        for x in p.divn
            tmp = div(n, x)
            next_tbl[tmp + 1] = tmp
        end

        # Replacement
        for (a, b) in p.rplmt
            tmp = rplmt(n, a, b)
            next_tbl[tmp + 1] = tmp
        end

        # Octal
        if p.oct
            tmp = oct(n)
            if tmp > limit
                tmp = n
            end
            next_tbl[tmp + 1] = tmp
        end

        # Backspace
        if p.bksp
            tmp = div(n, 10)
            next_tbl[tmp + 1] = tmp
        end
    end
end

# Avoid memory consumption instead of `evalpoly(10, replace!(digits(n), src => dst))`
function rplmt(n::Int, src::Int, dst::Int)
    x = 0

    if n > 0
        d = prevpow(10, n)
        while d > 0
            q, n = divrem(n, d)
            q = (q == src) ? dst : q
            x = 10x + q
            d = div(d, 10)
        end
    elseif iszero(src)
        x = dst
    end

    x
end

# Avoid memory consumption instead of `parse(Int, string(n, base = 8))`
function oct(n::Int)
    x = 0

    if n > 0
        d = prevpow(8, n)
        while d > 0
            q, n = divrem(n, d)
            x = 10x + q
            d = div(d, 8)
        end
    end

    x
end

function d05_p1(fname::String = "input")
    panel_op = make_panel(parse_file(fname))

    numbers = Vector{Int}([0])
    result = Set{Int}([0])

    for _ = 1:3
        numbers = unique(panel_op(numbers))
        union!(result, numbers)
    end

    sum(result)
end

function d05_p2(fname::String = "input")
    panel_op = make_panel(parse_file(fname))

    # Table specifications
    #
    # size: 10_000 (for numbers 0 ... 9999)
    # element: -1 (numbers not appeared)
    #          x ≥ 0 (number `x` is already appeared)
    #
    # for example, the initial state (where only 0 has appeared):
    #   [0, -1, -1, ..., -1]
    tbl_size = 10_000
    curr_tbl = fill(-1, tbl_size)
    curr_tbl[1] = 0
    result_tbl = copy(curr_tbl)
    next_tbl = fill(-1, tbl_size)

    while true
        fill!(next_tbl, -1)

        # [Warn] The 2nd argument is updated after calling panel_op(arg1, arg2).
        panel_op(curr_tbl, next_tbl)

        # Remain only new appeared numbers to the next round.
        next_flag = false
        for (idx, v) in enumerate(next_tbl)
            isnegative(v) && continue
            if isnegative(result_tbl[idx])
                result_tbl[idx] = v
                next_flag = true
            else
                next_tbl[idx] = -1
            end
        end
        # After a round, if no new numbers appear, exit this loop.
        !next_flag && break

        curr_tbl, next_tbl = next_tbl, curr_tbl
    end

    sum(result_tbl) + count(isnegative, result_tbl)
end

end #module

using .Day05: d05_p1, d05_p2
export d05_p1, d05_p2

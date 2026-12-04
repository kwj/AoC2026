
module Day04

function parse_file(fname::String)
    collect.(readlines(joinpath(@__DIR__, fname)))
end

function find_min_period(v::Vector{Char})
    max_idx = lastindex(v)
    chars = Vector{Char}() # At most one element

    # k: period
    # i: start index of period `k`
    for k = 1:max_idx
        for i = 1:k
            empty!(chars)
            for pos = i:k:max_idx
                v[pos] == '?' && continue
                if isempty(chars)
                    push!(chars, v[pos])
                else
                    chars[begin] != v[pos] && @goto next_period
                end
            end
        end

        return k

        @label next_period
    end

    error("Unreachable")
end

d04_p1(fname::String = "input") = sum(find_min_period, parse_file(fname))
d04_p2(fname::String = "input") = reduce(vcat, parse_file(fname)) |> find_min_period

end #module

using .Day04: d04_p1, d04_p2
export d04_p1, d04_p2

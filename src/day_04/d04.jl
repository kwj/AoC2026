
module Day04

function parse_file(fname::String)
    collect.(readlines(joinpath(@__DIR__, fname)))
end

function find_min_period(v::Vector{Char})
    k_init = length(delete!(Set(v), '?'))
    iszero(k_init) && return 1

    len = length(v)
    for k = k_init:len
        all(s -> length(Set(('?', v[s:k:end]...))) <= 2, 1:len) && return k
    end

    error("Unreachable")
end

d04_p1(fname::String = "input") = sum(find_min_period, parse_file(fname))
d04_p2(fname::String = "input") = reduce(vcat, parse_file(fname)) |> find_min_period

end #module

using .Day04: d04_p1, d04_p2
export d04_p1, d04_p2

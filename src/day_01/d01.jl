
module Day01

function parse_file(fname::String)
    cmap = Dict{Int, Int}()
    for n in readlines(joinpath(@__DIR__, fname)) .|> (s -> parse(Int, s))
        cmap[n] = get(cmap, n, 0) + 1
    end

    sort(collect(cmap), by = last) .|> first
end

d01_p1(fname::String = "input") = reduce(*, @view parse_file(fname)[end - 2:end])
d01_p2(fname::String = "input") = reduce(*, @view parse_file(fname)[begin:begin + 2])

end #module

using .Day01: d01_p1, d01_p2
export d01_p1, d01_p2

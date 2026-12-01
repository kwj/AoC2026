
module Day01

# Return a list of container IDs, sorted in ascending order based on the number of
# items within each container.
function parse_file(fname::String)
    cmap = Dict{Int, Int}()
    for id in Iterators.map(s -> parse(Int, s), eachline(joinpath(@__DIR__, fname)))
        cmap[id] = get(cmap, id, 0) + 1
    end

    sort(collect(cmap), by = last) .|> first
end

d01_p1(fname::String = "input") = reduce(*, @view parse_file(fname)[end - 2:end])
d01_p2(fname::String = "input") = reduce(*, @view parse_file(fname)[begin:begin + 2])

end #module

using .Day01: d01_p1, d01_p2
export d01_p1, d01_p2

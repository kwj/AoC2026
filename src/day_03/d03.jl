
module Day03

const CIdx = CartesianIndex

function parse_file(fname::String)
    # 0: ground, 1: tree
    map(ch -> ch == '#' ? 1 : 0, stack(collect.(readlines(joinpath(@__DIR__, fname))), dims = 1))
end

function count_square(tree_map::Matrix{Int}, pair_iter)
    count(pair_iter) do (p1, p2)
        delta = CIdx(p2[2] - p1[2], p1[1] - p2[1])
        p3, p4 = p1 + delta, p2 + delta
        checkbounds(Bool, tree_map, [p3, p4]) && !iszero(tree_map[p3]) && !iszero(tree_map[p4])
    end
end

function d03_p1(fname::String = "input")
    tree_map = parse_file(fname)

    acc = 0
    for (idx, line) in enumerate(eachrow(@view tree_map[1:end - 1, :]))
        lst = CIdx.(idx, findall(!iszero, line))
        length(lst) > 1 || continue

        pair_gen = (
            (lst[x], lst[y])
            for x in 1:lastindex(lst) - 1
            for y in (x + 1):lastindex(lst)
        )
        acc += count_square(tree_map, pair_gen)
    end

    acc
end

function d03_p2(fname::String = "input")
    tree_map = parse_file(fname)
    all_trees = sort!(findall(!iszero, tree_map), by = x -> (x[1], x[2]))
    @assert length(all_trees) >= 4 "At least 4 trees are required."

    pair_gen = (
        (all_trees[x], all_trees[y])
        for x in 1:lastindex(all_trees) - 1
        for y in (x + 1):lastindex(all_trees)
    )
    count_square(tree_map, Iterators.filter(((p1, p2),) -> p1[2] < p2[2], pair_gen))
end

end #module

using .Day03: d03_p1, d03_p2
export d03_p1, d03_p2

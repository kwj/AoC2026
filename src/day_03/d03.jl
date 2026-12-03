
module Day03

import Combinatorics: combinations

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
        acc += count_square(tree_map, combinations(CIdx.(idx, findall(!iszero, line)), 2))
    end

    acc
end

function d03_p2(fname::String = "input")
    tree_map = parse_file(fname)
    all_trees = findall(!iszero, tree_map)

    acc = 0
    for p1 in all_trees
        p2s = filter(p2 -> p2[1] >= p1[1] && p2[2] > p1[2], all_trees)
        if !isempty(p2s)
            acc += count_square(tree_map, Iterators.map(p2 -> (p1, p2), p2s))
        end
    end

    acc
end

end #module

using .Day03: d03_p1, d03_p2
export d03_p1, d03_p2


module Day03

function parse_file(fname::String)
    # true: tree, false: ground
    map(ch -> ch == '#', stack(collect.(readlines(joinpath(@__DIR__, fname))), dims = 1))
end

function count_square(tree_map::Matrix{Bool}, pair_iter)
    count(pair_iter) do (p1, p2)
        delta = CartesianIndex(p2[2] - p1[2], p1[1] - p2[1])
        p3, p4 = p1 + delta, p2 + delta
        checkbounds(Bool, tree_map, [p3, p4]) && tree_map[p3] && tree_map[p4]
    end
end

function d03_p1(fname::String = "input")
    tree_map = parse_file(fname)

    # Cartesian indices in row-major order
    trees = sort!(findall(tree_map), by = x -> (x[1], x[2]))
    @assert length(trees) >= 4 "At least 4 trees are required."

    # [(start index, end index), ...]: trees in the same row are grouped
    segments = Iterators.accumulate(
        ((_, j), x) -> (j + 1, x),
        push!(findall(diff(map(x -> x[1], trees)) .!= 0), lastindex(trees));
        init = (0, 0)
    )

    acc = 0
    for (i, j) in segments
        # Skip if the starting point is in the bottom row.
        trees[i][1] == size(trees, 1) && break

        # Make combinations of the starting and end point of a side.
        pair_gen = (
            (trees[x], trees[y])
            for x in i:(j - 1)
            for y in (x + 1):j
        )
        acc += count_square(tree_map, pair_gen)
    end

    acc
end

function d03_p2(fname::String = "input")
    tree_map = parse_file(fname)

    # Cartesian indices in row-major order
    #
    # As a result, the subsequent elements are positioned either at the same level as a preceding
    # element or below it. In other words, it is the order of the X-coordinates.
    #
    #  O ---------> Y-axis
    #  |
    #  |
    #  v
    # X-axis
    trees = sort!(findall(tree_map), by = x -> (x[1], x[2]))
    @assert length(trees) >= 4 "At least 4 trees are required."

    # Make combinations of the starting and end point of an edge.
    pair_gen = (
        (trees[x], trees[y])
        for x in firstindex(trees):lastindex(trees) - 1
        if trees[x][1] < size(trees, 1) # Skip if the starting point is in the bottom row.
        for y in (x + 1):lastindex(trees)
        if trees[x][2] < trees[y][2] # Only when the end point is relatively to the right.
    )
    count_square(tree_map, pair_gen)
end

end #module

using .Day03: d03_p1, d03_p2
export d03_p1, d03_p2

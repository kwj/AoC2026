
module Day10

using DataStructures: Deque, PriorityQueue

const CIdx = CartesianIndex
const DIRS = (CIdx(-1, 0), CIdx(0, 1), CIdx(1, 0), CIdx(0, -1))

function parse_file(fname::String)
    regions = map.(collect, split.(split(readchomp(joinpath(@__DIR__, fname)), "\n\n"), "\n"))
    result = Vector{Tuple{Vector{CIdx{2}}, Vector{CIdx{2}}, Set{CIdx{2}}}}()

    for region_data in regions
        region = stack(region_data, dims = 1)
        robots = Vector{CIdx{2}}()
        shelters = Vector{CIdx{2}}()
        squares = Set{CIdx{2}}()

        for (idx, ch) in pairs(region)
            ch != '#' && push!(squares, idx)
            ch == '@' && push!(robots, idx)
            ch == 'S' && push!(shelters, idx)
        end

        push!(result, (robots, shelters, squares))
    end

    result
end

function neighbors(pos::CIdx{2}, path::Set{CIdx{2}})
    filter(∈(path), pos .+ DIRS)
end

function d10_p1(fname::String = "input")
    # heuristic function
    manhattan(x::CIdx{N}, y::CIdx{N}) where {N} = sum(abs, Tuple(x - y))

    regions = parse_file(fname)

    prod(regions) do (starting_points, shelters, squares)
        sum(zip(starting_points, shelters)) do (robot, goal)
            # A* algorithm w/o path ceconstruction history
            pq = PriorityQueue{Tuple{CIdx{2}, Int}, Int}()
            push!(pq, (robot, 0) => manhattan(robot, goal))
            scores = Dict{CIdx{2}, Int}(robot => 0)

            while !isempty(pq)
                (r, steps), _ = popfirst!(pq)
                r == goal && return steps
                steps > get(scores, r, typemax(Int)) && continue

                steps += 1
                for next_r in neighbors(r, squares)
                    if steps < get(scores, next_r, typemax(Int))
                        scores[next_r] = steps
                        push!(pq, (next_r, steps) => steps + manhattan(next_r, goal))
                    end
                end
            end

            error("unreachable")
        end
    end
end

function make_heuristic_map(shelters::Vector{CIdx{2}}, squares::Set{CIdx{2}})
    q = Deque{Tuple{CIdx, Int}}()
    foreach(pos -> push!(q, (pos, 0)), shelters)
    h_map = Dict{CIdx{2}, Int}(q)

    while !isempty(q)
        pos, dist = popfirst!(q)
        dist += 1
        for next_pos in neighbors(pos, squares)
            haskey(h_map, next_pos) && continue
            push!(h_map, next_pos => dist)
            push!(q, (next_pos, dist))
        end
    end

    h_map
end

function make_neighbours_map(squares::Set{CIdx{2}})
    n_map = Dict{CIdx{2}, Vector{CIdx{2}}}()

    foreach(squares) do pos
        n_map[pos] = collect(map(x -> x ∈ squares ? x : pos, pos .+ DIRS))
    end

    n_map
end

function d10_p2(fname::String = "input")
    # heuristic function
    h(ps, m) = map(p -> m[p], ps) |> maximum

    regions = parse_file(fname)

    prod(regions) do (starting_points, shelters, squares)
        h_map = make_heuristic_map(shelters, squares)
        n_map = make_neighbours_map(squares)

        robots = Tuple(starting_points)
        goals = Tuple(shelters)
        R = typeof(robots)
        @assert typeof(goals) == R "Internal error."

        pq = PriorityQueue{Tuple{R, Int}, Int}()
        push!(pq, (robots, 0) => h(robots, h_map))
        scores = Dict{R, Int}(robots => 0)

        while !isempty(pq)
            (robots, steps), _ = popfirst!(pq)
            robots == goals && return steps
            steps > get(scores, robots, typemax(Int)) && continue

            steps += 1
            for next_rs in zip(map(p -> Tuple(n_map[p]), robots)...)
                steps > get(scores, next_rs, typemax(Int)) && continue
                scores[next_rs] = steps

                h_dist = steps + h(next_rs, h_map)
                if !haskey(pq, (next_rs, steps))
                    push!(pq, (next_rs, steps) => h_dist)
                end
            end
        end

        error("unreachable")
    end

end

end #module

using .Day10: d10_p1, d10_p2
export d10_p1, d10_p2

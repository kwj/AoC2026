
module Day10

using DataStructures: Deque
using ..BucketQueue: BucketQueue

# UP, RIGHT, DOWN, LEFT
const CIdx = CartesianIndex
const DIRS = CIdx.(((-1, 0), (0, 1), (1, 0), (0, -1)))

struct MazeInfo
    id::Int
    start::Int
    shelter::Int
    nbrs::Matrix{Int}
    cidx_map::Vector{CIdx{2}}
end

struct RegionInfo
    n::Int
    width::Int
    height::Int
    base::Int
    mazes::Vector{MazeInfo}
end

function parse_file(fname::String)
    regions = collect.(split.(split(readchomp(joinpath(@__DIR__, fname)), "\n\n"), "\n"))
    result = Vector{RegionInfo}()

    for region in regions
        push!(result, parse_region(region))
    end

    result
end

function parse_region(lines::Vector{SubString{String}})
    robots_locs = findall(==('@'), lines[2])
    width = div(length(lines[1]), length(robots_locs)) - 1
    height = length(lines) - 2

    matrix = stack(lines, dims = 1)
    maze_lst = Vector{MazeInfo}()
    max_b = typemin(Int)

    for (maze_id, col_start) in enumerate(robots_locs)
        maze_view = view(matrix, 2:(height + 1), col_start:(col_start + width - 1))
        tiles = findall(!=('#'), maze_view)
        relations = Dict{CIdx{2}, Int}()
        foreach(((l_idx, c_idx),) -> relations[c_idx] = l_idx , enumerate(tiles))

        nbrs = zeros(Int, length(DIRS), length(relations))
        max_b = max(max_b, length(relations))
        robot, shelter = 0, 0

        for (c_idx, l_idx) in relations
            maze_view[c_idx] == '@' && (robot = l_idx)
            maze_view[c_idx] == 'S' && (shelter = l_idx)

            for (i, d) in pairs(DIRS)
                nbr_c_idx = c_idx + d
                if checkbounds(Bool, maze_view, nbr_c_idx) && maze_view[nbr_c_idx] != '#'
                    nbrs[i, l_idx] = relations[nbr_c_idx]
                end
            end
        end
        push!(maze_lst, MazeInfo(maze_id, robot, shelter, nbrs, tiles))
    end

    RegionInfo(length(maze_lst), width, height, max_b + 1, maze_lst)
end

function d10_p1(fname::String = "input")
    # heuristic function: manhattan distance
    function h(x::Int, y::Int, cidx_map::Vector{CIdx{2}})
        sum(abs, Tuple(cidx_map[x] - cidx_map[y]))
    end

    prod(parse_file(fname)) do region
        sum(region.mazes) do maze
            # A* algorithm w/o path reconstruction history
            #
            # Note: I haven’t verified this, but a simple BFS algorithm might be more suitable here.
            bq = BucketQueue{Tuple{Int, Int}}((region.width + region.height) * 2)

            # start from the shelter, however, there is no particular meaning to this choice.
            push!(bq, (maze.shelter, 0) => h(maze.start, maze.shelter, maze.cidx_map))
            goal = maze.start
            seen = Dict{Int, Int}()

            while !isempty(bq)
                (pos, steps), _ = pop!(bq)
                pos == goal && return steps
                steps += 1

                for nbr in @view maze.nbrs[:, pos] # UP/RIGHT/DOWN/LEFT
                    iszero(nbr) && continue
                    if steps < get(seen, nbr, typemax(Int))
                        push!(bq, (nbr, steps) => steps + h(nbr, goal, maze.cidx_map))
                        seen[nbr] = steps
                    end
                end
            end

            error("unreachable")
        end
    end
end

function make_dist(region::RegionInfo)
    dist = Vector{Vector{Int}}()

    for maze in region.mazes
        # Make a distance table by BFS.
        q = Deque{Tuple{Int, Int}}()
        push!(q, (maze.shelter, 0))
        tbl = fill(-1, length(maze.cidx_map))
        tbl[maze.shelter] = 0

        while !isempty(q)
            pos, steps = popfirst!(q)
            steps += 1

            for next_pos in @view maze.nbrs[:, pos] # UP/RIGHT/DOWN/LEFT
                iszero(next_pos) && continue
                !isnegative(tbl[next_pos]) && continue

                tbl[next_pos] = steps
                push!(q, (next_pos, steps))
            end
        end

        push!(dist, tbl)
    end

    dist
end

function next_positions!(
    nbrs::Vector{Int},
    pos::Int,
    buf::Vector{Int},
    region::RegionInfo,
    dist:: Vector{Vector{Int}}
)
    for d = 1:4 # UP/RIGHT/DOWN/LEFT
        digits!(buf, pos, base = region.base)
        for i in eachindex(buf)
            buf[i] = iszero(region.mazes[i].nbrs[d, buf[i]]) ? buf[i] : region.mazes[i].nbrs[d, buf[i]]
        end

        # heuristic value: maximum path length to the goals
        weight = 0
        for (i, next_pos) in enumerate(buf)
            weight = max(weight, dist[i][next_pos])
        end

        nbrs[2d - 1] = evalpoly(region.base, buf) # next position
        nbrs[2d] = weight
    end

    nbrs
end

function d10_p2(fname::String = "input")
    # A working buffer for storing the state after moving
    # in the up, right, down, and left directions.
    #
    # [next pos, heuristic weight, next pos, heuristic weight, ...] UP/RIGHT/DOWN/LEFT
    nbrs = zeros(Int, 2 * 4)

    prod(parse_file(fname)) do region
        # Check for overflow to determine if the feature of packed position can be used.
        #   packing: evalpoly()
        #   unpacking: digits!()
        _ = Base.checked_pow(region.base, region.n)

        # A* algorithm w/o path reconstruction history

        # A working buffer for storing stores positions of each robot
        buf = zeros(Int, region.n)

        foreach(((i, m),) -> buf[i] = m.start, enumerate(region.mazes))
        robots = evalpoly(region.base, buf)
        foreach(((i, m),) -> buf[i] = m.shelter, enumerate(region.mazes))
        goal = evalpoly(region.base, buf)

        # exact shortest-path distances from shelters
        dist = make_dist(region)

        # Set the initial size of the bucket queue is 1.5 times the maximum value of
        # exact shortest-path distances from each shelter to the robot's starting
        # point. This multiplier is just an estimate and carries no special significance.
        max_path_distance = typemin(Int)
        for (i, maze) in pairs(region.mazes)
            max_path_distance = max(max_path_distance, dist[i][maze.start])
        end
        bq = BucketQueue{Tuple{Int, Int}}(floor(Int, max_path_distance * 1.5))
        push!(bq, (robots, 0) => 0)

        scores = Dict{Int, Int}(robots => max_path_distance)

        while !isempty(bq)
            (robots, steps), _ = pop!(bq)
            robots == goal && return steps
            steps += 1

            # Set next positions and their heuristic weight into nbrs[].
            next_positions!(nbrs, robots, buf, region, dist)
            for (next_pos, weight) in zip((@view nbrs[1:2:end]), (@view nbrs[2:2:end]))
                if steps < get(scores, next_pos, typemax(Int))
                    scores[next_pos] = steps
                    push!(bq, (next_pos, steps) => steps + weight)
                end
            end
        end

        error("unreachable")
    end
end

end #module

using .Day10: d10_p1, d10_p2
export d10_p1, d10_p2

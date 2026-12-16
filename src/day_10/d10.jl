
module Day10

#=

Using the region below as an example, I will describe the data structure to be used.

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

There are three mazes within the region. Assume that each maze is the same size,
the initial position of robot is at the top-left (1, 1) and the shelter postion
is at the bottom-right (5, 5).

  @..#.  height: 5, width: 5
  .###.  total cells: 5 * 5 = 25
  .....  cartesian index: (1, 1)...(5, 5)
  ####.  linear index: 1 ... 25
  ....S

In the Part 2, all robots move in coordination, so their position data, linear index,
will be packed together and handled as a single variable.

  base: total cells + 1 = 26

  initial robots position:
    1 + 1 * 26 + 1 * 26^2 = 703

  shelters position
    25 + 25 * 26 + 25 * 26^2 = 17575

The evalpoly() function are used for packing. Unpacking can be performed using digits(),
but since this allocates a buffer each time; therefore, I'll define a custom function instead.

[Before]
julia> @time d10_p2()
  2.752518 seconds (16.37 M allocations: 1.515 GiB, 11.90% gc time)
951962700

[Phase 1]
julia> @time d10_p2()
  0.817038 seconds (20.89 M allocations: 846.570 MiB, 14.00% gc time)
951962700

=#

using DataStructures: Deque, PriorityQueue

const CIdx = CartesianIndex
const DIRS = map(CIdx, ((-1, 0), (0, 1), (1, 0), (0, -1)))

struct MazeInfo
    id::Int
    width::Int
    height::Int
    b::Int
    nbrs::Matrix{Int}
end

function parse_file(fname::String)
    regions = collect.(split.(split(readchomp(joinpath(@__DIR__, fname)), "\n\n"), "\n"))
    result = Vector{Vector{MazeInfo}}()

    for region in regions
        push!(result, parse_region(region))
    end

    result
end

function parse_region(lines::Vector{SubString{String}})
    robots = findall(==('@'), lines[2])
    width = div(length(lines[1]), length(robots)) - 1
    height = length(lines) - 2

    matrix = stack(lines, dims = 1)
    region_info = Vector{MazeInfo}(undef, length(robots))

    for (maze_id, col_start) in pairs(robots)
        maze = view(matrix, 2:(height + 1), col_start:(col_start + width - 1))
        nbrs = zeros(Int, length(DIRS), width * height)
        for (c_idx, ch) in pairs(maze)
            ch == '#' && continue

            l_idx = LinearIndices(maze)[c_idx]
            for (i, d) in pairs(DIRS)
                nbr_c_idx = c_idx + d
                if checkbounds(Bool, maze, nbr_c_idx) && maze[nbr_c_idx] != '#'
                   nbrs[i, l_idx] = LinearIndices(maze)[nbr_c_idx]
                end
            end
        end

        region_info[maze_id] = MazeInfo(maze_id, width, height, width * height + 1, nbrs)
    end

    region_info
end

function d10_p1(fname::String = "input")
    # heuristic function: manhattan distance
    function h(width::Int, height::Int, x::Int, y::Int)
        abs(cld(x, height) - cld(y, height)) + abs(mod1(x, width) - mod1(y, width))
    end

    prod(parse_file(fname)) do region
        sum(region) do maze
            # A* algorithm w/o path reconstruction history
            pq = PriorityQueue{Tuple{Int, Int}, Int}() # (pos, steps) => priority
            push!(pq, (maze.width * maze.height, 0) => 0) # start from the shelter
            seen = Dict{Int, Int}()

            while !isempty(pq)
                (pos, steps), _ = popfirst!(pq)
                pos == 1 && return steps # goal: the initial position of robot
                steps += 1

                for d = 1:4 # UP/RIGHT/DOWN/LEFT
                    nbr = maze.nbrs[d, pos]
                    iszero(nbr) && continue
                    if steps < get(seen, nbr, typemax(Int))
                        push!(pq, (nbr, steps) => steps + h(maze.width, maze.height, pos, nbr))
                        seen[nbr] = steps
                    end
                end
            end

            error("unreachable")
        end
    end
end

function get_previous_pos(maze::MazeInfo, pos::Int, d::Int)
    prev_pos = Vector{Int}()
    rev_d = mod1(d + 2, 4)

    # There is empty space in the opposite direction of movement.
    # In other words, a robot moved here from the space next.
    if !iszero(maze.nbrs[rev_d, pos])
        push!(prev_pos, maze.nbrs[rev_d, pos])
    end

    # Thre is no space in the direction of movement. In other words,
    # it couldn't move in response to the movement command and remained
    # in the same position as before.
    if iszero(maze.nbrs[d, pos])
        push!(prev_pos, pos)
    end

    prev_pos
end

pair_id(x::Int, y::Int) = x + y^2 # paring function (x < y)

function make_pairwise_dist(region::Vector{MazeInfo})
    width = region[1].width
    height = region[1].height
    goal = width * height
    dist = Dict{Int, Matrix{Int}}()

    for i = 1:(length(region) - 1)
        for j = (i + 1):length(region)
            # Find all distances between all pairs and the goal by BFS.
            q = Deque{Tuple{Int, Int}}()
            push!(q, (goal, goal))
            tbl = fill(-1, goal, goal) # -1: not reached
            tbl[goal, goal] = 0

            while !isempty(q)
                r1, r2 = popfirst!(q)
                steps = tbl[r1, r2]

                steps += 1
                for d = 1:4 # UP/RIGHT/DOWN/LEFT
                    for prev_r1 in get_previous_pos(region[i], r1, d)
                        for prev_r2 in get_previous_pos(region[j], r2, d)
                            !isnegative(tbl[prev_r1, prev_r2]) && continue

                            tbl[prev_r1, prev_r2] = steps
                            push!(q, (prev_r1, prev_r2))
                        end
                    end
                end
            end

            dist[pair_id(i, j)] = tbl
        end
    end

    dist
end

function prev_positions!(
    pos::Int,
    buf::Vector{Int},
    nbrs::Vector{Int},
    region::Vector{MazeInfo},
    dist:: Dict{Int, Matrix{Int}}
)
    b = region[1].b
    for d = 1:4 # UP/RIGHT/DOWN/LEFT
        digits!(buf, pos, base = b)
        for i in eachindex(buf)
            buf[i] = iszero(region[i].nbrs[d, buf[i]]) ? buf[i] : region[i].nbrs[d, buf[i]]
        end

        weight = 0
        for i = 1:(length(buf) - 1)
            for j = (i + 1):length(buf)
                weight = max(dist[pair_id(i, j)][buf[i], buf[j]], weight)
            end
        end
        nbrs[2d - 1] = evalpoly(b, buf) # next position
        nbrs[2d] = weight
    end

    nbrs
end

function d10_p2(fname::String = "input")
    regions = parse_file(fname)

    prod(regions) do region
        b = region[1].b
        n_mazes = length(region)
        dist = make_pairwise_dist(region)
        buf = fill(b - 1, n_mazes)
        nbrs = zeros(Int, 2 * 4) # [pos, weight, pos, weight, ...] for UP/RIGHT/DOWN/LEFT
        goal = evalpoly(b, buf)
        fill!(buf, 1)
        robots = evalpoly(b, buf)

        pq = PriorityQueue{Tuple{Int, Int}, Int}() # (pos, steps) => priority
        push!(pq, (robots, 0) => 0)
        scores = Dict{Int, Int}(robots => 0)

        while !isempty(pq)
            (robots, steps), _ = popfirst!(pq)
            robots == goal && return steps
            steps += 1

            #println(digits(robots, base = b), ", ", steps)
            nbrs = prev_positions!(robots, buf, nbrs, region, dist)
            for (next_pos, weight) in zip((@view nbrs[1:2:end]), (@view nbrs[2:2:end]))
                #println("$next_pos, $weight")
                if steps < get(scores, next_pos, typemax(Int))
                    scores[next_pos] = steps

                    pq[(next_pos, steps)] = steps + weight
                end
            end
        end

        error("unreachable")
    end
end

end #module

using .Day10: d10_p1, d10_p2
export d10_p1, d10_p2

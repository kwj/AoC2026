
module Day02

const WAYPOINTS = "roygbv"
const N_WYPTS = length(WAYPOINTS)

# red(1), orange(2), yellow(3), green(4), blue(5), violet(6)
const C_TBL = Dict{Char, Int}((c, idx) for (idx, c) in enumerate(WAYPOINTS))

# row: current waypoint
# col: next waypoint
const DISTANCE = stack([circshift(collect(1:N_WYPTS), i) for i in 1:N_WYPTS], dims = 1)

parse_file(fname::String) = readchomp(joinpath(@__DIR__, fname))

function total_distance(instrs)
    # (1, 0) = (initial position [red], initial cumulative distance)
    foldl(instrs; init = (1, 0)) do (curr_wypt, acc), instr
        next_wypt = C_TBL[instr]
        next_wypt, acc + DISTANCE[curr_wypt, next_wypt]
    end |> last
end

function d02_p1(fname::String = "input")
    parse_file(fname) |> total_distance
end

# Order of checking colors in part 2
# red -> violet -> blue -> green -> yellow -> orange
const PRIORITY_TBL = Dict{Char, Int}((c, idx) for (idx, c) in enumerate("rvbgyo"))
get_priority = Base.Fix1(getindex, PRIORITY_TBL)

function d02_p2(fname::String = "input")
    sort!(collect(parse_file(fname)); by = get_priority) |> total_distance
end

end #module

using .Day02: d02_p1, d02_p2
export d02_p1, d02_p2

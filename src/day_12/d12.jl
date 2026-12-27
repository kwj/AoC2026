
module Day12

# Up, Right, Down and Left
const CIdx = CartesianIndex
const U = CIdx(-1, 0)
const R = CIdx(0, 1)
const D = CIdx(1, 0)
const L = CIdx(0, -1)

# key: entrance
# value: exit => distance
const ConnDict = Dict{CIdx{2}, Dict{CIdx{2}, Int}}

function parse_file(fname::String)
    recursive_rooms = Dict{Char, Matrix{Char}}()
    mundane_conns = Dict{Char, ConnDict}()
    empty_space = Dict{Char, ConnDict}(
        '.' => ConnDict(
            U => Dict(R => 1, D => 1, L => 1),
            R => Dict(U => 1, D => 1, L => 1),
            D => Dict(U => 1, R => 1, L => 1),
            L => Dict(U => 1, R => 1, D => 1),
        )
    )

    for room in split.(split(readchomp(joinpath(@__DIR__, fname)), "\n\n\n"), "\n\n")
        id = room[1][7]
        recursive_rooms[id] = stack(collect.(split(room[2], "\n")), dims = 1)
        mundane_conns[id] = eval_room(stack(collect.(split(room[3], "\n")), dims = 1), empty_space)
    end

    recursive_rooms, mundane_conns
end

function get_entrances(room::Matrix{T}) where {T}
    cx, cy = size(room)
    @assert cx == cy && isodd(cx) "Invalid room size."

    # directions, entrances and exits (positions of one step outside entrances)
    ((U, R, D, L),
     (CIdx(1, cld(cy, 2)), CIdx(cld(cx, 2), cy), CIdx(cx, cld(cy, 2)), CIdx(cld(cx, 2), 1)),
     (CIdx(0, cld(cy, 2)), CIdx(cld(cx, 2), cy + 1), CIdx(cx + 1, cld(cy, 2)), CIdx(cld(cx, 2), 0)),
    )
end

rev_dir(d::CIdx{2}) = (-1) * d

function eval_room(room::Matrix{Char}, conn_tbl::Dict{Char, ConnDict})
    # Exact distance table
    #   key: (position, dir from)
    #   val: cumulative exact distance to reach the room
    #
    # As shown below, a key must be a pair consisting of "a position" and
    # "a dirction from the previous position" because it is possible to pass
    # over the same room twice,
    #
    #   tt
    #   t2  ^
    #       |
    #     ##O## ##.##
    #     ##OO# ##..#
    #  -->OO#OO<OO#..
    #     #OO## #OO##
    #     ##O## ##O##
    #       v     ^
    #     ##O## ##O##
    #     ##OO# #OO##
    #     ..#OO>OO#..
    #     #..## ##..#
    #     ##.## ##.##
    #
    dist = Dict{NTuple{2, CIdx{2}}, Int}()

    DIRS, entrances, exits = get_entrances(room)
    tbl = ConnDict()
    foreach(d -> tbl[d] = Dict(), DIRS)

    # Start from the center of each side.
    for (ent_pos, ent_from) in zip(entrances, DIRS)
        empty!(dist)
        q = Vector{Tuple{CIdx{2}, CIdx{2}, Int}}()
        push!(q, (ent_pos, ent_from, 0))

        while !isempty(q)
            pos, from, steps = popfirst!(q)

            # This room, indicated by `pos`, has already been visited from the direction `from`.
            haskey(dist, (pos, from)) && continue

            dist[(pos, from)] = steps
            if !checkbounds(Bool, room, pos)
                # If a path exits a room at any point other than the center of a side,
                # terminate the process abnormally.
                pos ∉ exits && error("There is an unexpected exit! : $(pos + from)")

                # Ignore when returned to the entrance (though, is such a case even possible?)
                pos + from == ent_pos && continue

                tbl[ent_from][rev_dir(from)] = steps
            else
                for (to, distance) in conn_tbl[room[pos]][from]
                    next_pos = pos + to
                    if checkbounds(Bool, room, next_pos) && room[next_pos] == '#'
                        continue
                    end

                    push!(q, (next_pos, rev_dir(to), steps + distance))
                end
            end
        end
    end

    tbl
end

function d12_p1(fname::String = "input"; recursion_count::Int = 8)
    recursive_rooms, conn_info = parse_file(fname)
    next_conn_info = empty(conn_info)

    for _ = 1:(1 + recursion_count) # "+1" means an expansion from the mundane rooms.
        for (id, room) in recursive_rooms
            next_conn_info[id] = eval_room(room, conn_info)
        end

        conn_info, next_conn_info = next_conn_info, conn_info
        empty!(next_conn_info)
    end

    conn_info['T'][L][R] - 1 # "-1" means excepting the starting point
end

end #module

using .Day12: d12_p1
export d12_p1

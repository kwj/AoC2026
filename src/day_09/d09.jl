
module Day09

import DataStructures: PriorityQueue
import ..UnionFind: DisjointSet, group_size, is_same, unite!

const CIdx = CartesianIndex
const CI_U = CIdx(-1, 0)
const CI_R = CIdx(0, 1)
const CI_D = CIdx(1, 0)
const CI_L = CIdx(0, -1)

const Dir = UInt8
const U = Dir(0b0001)
const R = Dir(0b0010)
const D = Dir(0b0100)
const L = Dir(0b1000)
const OPEN_FLAG = Dir(0b10000)

const Tile = UInt8
const BLOCK_TILE = Tile(0)
const TILE_DATA::Vector{Tuple{Char, Tile, Int}} = [
    ('#', BLOCK_TILE, 0),
    ('|', Tile(U|D), 2),
    ('-', Tile(R|L), 3),
    ('F', Tile(R|D), 5),
    ('7', Tile(L|D), 7),
    ('L', Tile(U|R), 11),
    ('J', Tile(U|L), 13),
    ('.', Tile(U|R|D|L), 0),
]

is_opentile(x::Tile) = count_ones(x) > 2
is_fixedtile(x::Tile) = count_ones(x) == 2

clear_dir(tile::Tile, dir::Dir) = tile & xor(dir, 0b1111)

const TILE_TBL = Dict{Char, Tile}(ch => tile for (ch, tile, _) in TILE_DATA)
const CHAR_TBL = Dict{Tile, Char}(tile => ch for (ch, tile, _) in TILE_DATA)
const COST_TBL = Dict{Tile, Int}(tile => cost for (_, tile, cost) in TILE_DATA)

function parse_file(fname::String)
    map(ch -> TILE_TBL[ch], stack(collect.(readlines(joinpath(@__DIR__, fname))), dims = 1))
end

function rev_dir(x::Union{Dir, Tile})
    function rotl4(x::Union{Dir, Tile}, n::Int)
        n &= 0b11
        x &= 0x0f
        ((x << n) | (x >> (4 - n))) & 0x0f
    end

    rotl4(x, 2)
end

# in_dir
#       D |
#       +-v-+
#   R --> ? <-- L
#       +-^-+
#         | U

function check_dir(tile::Tile, in_dir::Dir)
    out_dir = rev_dir(in_dir)
    if iszero(tile & out_dir)
        Dir(0)
    else
        is_opentile(tile) ? (in_dir | OPEN_FLAG) : in_dir
    end
end

function check_nbrs(grid::Matrix{Tile}, pos::CIdx{2})
    dirs = Vector{Dir}()

    for (to_dir, ci_delta) in ((U, CI_U), (R, CI_R), (D, CI_D), (L, CI_L))
        nbr_pos = pos + ci_delta
        if checkbounds(Bool, grid, nbr_pos)
            nbr_tile = grid[nbr_pos]
        else
            nbr_tile = BLOCK_TILE
        end

        push!(dirs, check_dir(nbr_tile, to_dir))
    end

    dirs
end

function try_fix(grid::Matrix{Tile}, pos::CIdx{2})
    dirs = check_nbrs(grid, pos)

    cand_dirs = filter(!iszero, dirs)
    if length(cand_dirs) == 2
        grid[pos] = foldl(|, dirs) & 0b1111
        return true
    else
        conn_dirs = filter(dir -> iszero(dir & OPEN_FLAG), cand_dirs)
        if length(conn_dirs) == 2
            grid[pos] = foldl(|, conn_dirs)
            return true
        end
    end

    false
end

function partially_repair!(grid::Matrix{Tile})
    pq = PriorityQueue{CIdx{2}, Int}()
    curr_queue = findall(is_opentile, grid)
    next_queue = Vector{CIdx{2}}()

    while true
        empty!(next_queue)
        empty!(pq)
        foreach(curr_queue) do pos
            push!(pq, pos => count(dir -> !iszero(dir & OPEN_FLAG), check_nbrs(grid, pos)))
        end

        while !isempty(pq)
            pos, _ = popfirst!(pq)
            try_fix(grid, pos) && continue

            push!(next_queue, pos)
        end

        curr_queue, next_queue = next_queue, curr_queue
        sort!(curr_queue) == sort!(next_queue) && break
    end

    grid
end

function fully_repair!(grid::Matrix{Tile}, djs::DisjointSet)
    pq = PriorityQueue{CIdx{2}, Int}()
    curr_queue = findall(is_opentile, grid)
    next_queue = Vector{CIdx{2}}()

    while !isempty(curr_queue)
        empty!(next_queue)
        empty!(pq)
        foreach(curr_queue) do pos
            push!(pq, pos => count(dir -> !iszero(dir & OPEN_FLAG), check_nbrs(grid, pos)))
        end

        while !isempty(pq)
            pos, _ = popfirst!(pq)
            if try_fix(grid, pos)
                for (out_dir, ci_delta) in ((U, CI_U), (R, CI_R), (D, CI_D), (L, CI_L))
                    if !iszero(grid[pos] & out_dir)
                        unite!(djs, LinearIndices(grid)[pos], LinearIndices(grid)[pos + ci_delta])
                    else
                        if checkbounds(Bool, grid, pos + ci_delta)
                            grid[pos + ci_delta] = clear_dir(grid[pos + ci_delta], rev_dir(out_dir))
                        end
                    end
                end

                continue
            else
                dirs = check_nbrs(grid, pos)

                if group_size(djs, LinearIndices(grid)[pos]) > 1
                    for (out_dir, ci_delta) in zip(dirs, (CI_U, CI_R, CI_D, CI_L))
                        iszero(out_dir & OPEN_FLAG) && continue
                        if is_same(djs, LinearIndices(grid)[pos], LinearIndices(grid)[pos + ci_delta])
                            grid[pos] = clear_dir(grid[pos], out_dir)
                            grid[pos + ci_delta] = clear_dir(grid[pos + ci_delta], rev_dir(out_dir))
                        end
                    end
                end

                push!(next_queue, pos)
            end
        end

        curr_queue, next_queue = next_queue, curr_queue
    end

    grid
end

function print_times(grid::Matrix{Tile})
    acc = 0
    for (c_idx, tile) in pairs(IndexCartesian(), grid)
        cost = get(COST_TBL, tile, 0)
        iszero(cost) && continue

        v_dist, h_dist = Tuple(c_idx - CIdx(1, 1))
        acc += cost * (1 + v_dist + 1_000 * h_dist)
    end

    acc
end

function d09_p1(fname::String = "input")
    parse_file(fname) |> partially_repair! |> print_times
end

function conn_tiles(grid::Matrix{Tile}, pos::CIdx{2})
    tile = grid[pos]
    @assert is_fixedtile(tile) "This tile is not determined yet."

    result = Vector{CIdx{2}}()
    for (dir, ci_delta) in ((U, CI_U), (R, CI_R), (D, CI_D), (L, CI_L))
        if !iszero(tile & dir)
            push!(result, pos + ci_delta)
        end
    end

    result
end

function d09_p2(fname::String = "input")
    grid = parse_file(fname) |> partially_repair!

    djs = DisjointSet(length(grid))
    for (pos, tile) in pairs(grid)
        if is_fixedtile(tile)
            for adj in conn_tiles(grid, pos)
                unite!(djs, LinearIndices(grid)[pos], LinearIndices(grid)[adj])
            end
        else
            for (dir, to) in zip((U, R, D, L), check_nbrs(grid, pos))
                !iszero(to) && continue
                tile = clear_dir(tile, dir)
            end
            grid[pos] = tile
        end
    end

    fully_repair!(grid, djs) |> print_times
end

end #module

using .Day09: d09_p1, d09_p2
export d09_p1, d09_p2

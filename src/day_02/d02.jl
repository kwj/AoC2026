
module Day02

const WAYPOINTS = "roygbv"
const N_WYPTS = length(WAYPOINTS)
const DIST_TBL = stack([circshift(collect(1:N_WYPTS), i) for i in 1:N_WYPTS], dims = 1)

function parse_file(fname::String)
    conv = Dict{Char, Int}((c, idx) for (idx, c) in enumerate(WAYPOINTS))

    (conv[c] for c in readchomp(joinpath(@__DIR__, fname)))
end

function d02_p1(fname::String = "input")
    # (1, 0) = (initial position [red], initial cumulative distance)
    foldl(parse_file(fname); init = (1, 0)) do (curr_wypt, acc), next_wypt
        next_wypt, acc + DIST_TBL[curr_wypt, next_wypt]
    end |> last
end

function d02_p2(fname::String = "input")
    cmap = Dict{Int, Int}()
    for instr in parse_file(fname)
        cmap[instr] = get(cmap, instr, 0) + 1
    end

    acc = 0
    curr_wypt = 1 # red

    # Order of checking
    # red(1) -> violet(6) -> blue(5) -> green(4) -> yellow(3) -> orange(2)
    for next_wypt in [1, N_WYPTS:-1:2...]
        !haskey(cmap, next_wypt) && continue

        acc += DIST_TBL[curr_wypt, next_wypt]
        if cmap[next_wypt] > 1
            acc += (cmap[next_wypt] - 1) * N_WYPTS
        end

        curr_wypt = next_wypt
    end

    acc
end

end #module

using .Day02: d02_p1, d02_p2
export d02_p1, d02_p2

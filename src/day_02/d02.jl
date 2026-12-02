
module Day02

const INSTRS = "roygbv"
const N_INSTRS = length(INSTRS)
const DIST_TBL = stack([circshift(collect(1:N_INSTRS), i) for i in 1:N_INSTRS], dims = 1)

function parse_file(fname::String)
    conv = Dict{Char, Int}((c, idx) for (idx, c) in enumerate(INSTRS))

    [conv[c] for c in readchomp(joinpath(@__DIR__, fname))]
end

function d02_p1(fname::String = "input")
    # (1, 0) = (initial position [red], initial cumulative distance)
    foldl(parse_file(fname); init = (1, 0)) do (curr_wypt, acc), next_wypt
        (next_wypt, acc + DIST_TBL[curr_wypt, next_wypt])
    end |> last
end

function select_instruction(curr_wypt, instr_set)
    argmax(last, collect(enumerate(DIST_TBL[curr_wypt, :]))[collect(instr_set)]) |> first
end

function d02_p2(fname::String = "input")
    instr_set = Set{Int}()
    cmap = Dict{Int, Int}()
    for instr in parse_file(fname)
        if instr ∉ instr_set
            push!(instr_set, instr)
        end
        cmap[instr] = get(cmap, instr, 0) + 1
    end

    acc = 0
    curr_wypt = 1 # red
    while !isempty(instr_set)
        instr = select_instruction(curr_wypt, instr_set)
        acc += DIST_TBL[curr_wypt, instr] + (cmap[instr] > 0 ? cmap[instr] - 1 : 0) * N_INSTRS

        delete!(instr_set, instr)
        curr_wypt = instr
    end

    acc
end

end #module

using .Day02: d02_p1, d02_p2
export d02_p1, d02_p2

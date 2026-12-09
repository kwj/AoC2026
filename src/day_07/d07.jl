
module Day07

import OrderedCollections: LittleDict

const EPS = 1.0e-9
const CoeeficientType = ComplexF64
const ZERO = CoeeficientType(0)

function read_coord(s::AbstractString)
    complex((parse.(Float64, split(s, ","))...)...)
end

function parse_file(fname::String)
    eqs = Vector{LittleDict{Symbol, Float64}}()
    rhs = Vector{ComplexF64}()

    for line in readlines(joinpath(@__DIR__, fname))
        words = split(line, " ")
        if length(words) == 4
            # at: A is at 10606,13707
            push!(eqs, LittleDict(Symbol(words[1]) => 1))
            push!(rhs, read_coord(words[4]))
        elseif length(words) == 5
            # from: B is +17,-161 from A
            #   B = (+17,-161) + A
            #   B - A = (+17,-161)
            push!(eqs, LittleDict((Symbol(words[1]), Symbol(words[5])), (1, -1)))
            push!(rhs, read_coord(words[3]))
        else
            # between: D is between E and B
            #   D = (E + B) * 0.5
            #   2D - E - B = 0
            push!(eqs, LittleDict((Symbol(words[1]), Symbol(words[4]), Symbol(words[6])), (2, -1, -1)))
            push!(rhs, complex(0.0))
        end
    end

    eqs, rhs
end

function gauss_jordan_elimination_dict(
    equations::Vector{<:LittleDict{T, <:Number}},
    rhs::Vector{<:Number}
) where T
    @assert(
        length(equations) == length(rhs),
        "The number of expressions on the LHS doesn't match the number of values on the RHS."
    )

    function set_val!(dict, k, val)
        if abs(val) < EPS
            delete!(dict, k)
        else
            dict[k] = val
        end
    end

    A = [LittleDict(k => CoeeficientType(v) for (k, v) in eq) for eq in equations]
    b = CoeeficientType.(rhs)

    key_indices = Dict{keytype(eltype(A)), Int}()
    for x in eachindex(A)
        (key, factor) = first(A[x])
        for s in keys(A[x])
            A[x][s] /= factor
        end
        b[x] /= factor

        for y in eachindex(A)
            y == x && continue
            !haskey(A[y], key) && continue

            f = A[y][key]
            for (k, v) in A[x]
                set_val!(A[y], k, get(A[y], k, ZERO) - f * v)
            end
            b[y] -= f * b[x]
        end

       key_indices[key] = x
    end

    key_indices, A, b
end

function d07(fname::String, key::String)
    eqs, rhs = parse_file(fname)
    key_indices, _A, b = gauss_jordan_elimination_dict(eqs, rhs)

    trunc.(Int, reim(b[key_indices[Symbol(key)]]))
end

d07_p1(fname::String = "input"; target::String = "SHOVEL") = d07(fname, target)
d07_p2(fname::String = "input"; target::String = "X") = d07(fname, target)

end #module

using .Day07: d07_p1, d07_p2
export d07_p1, d07_p2


module Day04

function parse_file(fname::String)
    codeunits.(readlines(joinpath(@__DIR__, fname)))
end

function find_min_period(v::DenseArray{UInt8})
    QUESTION_MARK = UInt8('?')
    max_idx = lastindex(v)

    # k: period
    # i: start index of period `k`
    for k = 1:max_idx
        for i = 1:k
            prev = QUESTION_MARK
            for idx = i:k:max_idx
                x = v[idx]
                if x == QUESTION_MARK || x == prev
                    continue
                elseif prev == QUESTION_MARK
                    prev = x
                else
                    @goto next_period
                end
            end
        end

        return k

        @label next_period
    end

    error("Unreachable")
end

d04_p1(fname::String = "input") = sum(find_min_period, parse_file(fname))
d04_p2(fname::String = "input") = reduce(vcat, parse_file(fname)) |> find_min_period

end #module

using .Day04: d04_p1, d04_p2
export d04_p1, d04_p2

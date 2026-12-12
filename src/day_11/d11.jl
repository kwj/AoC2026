
module Day11

using Base: Fix1, Fix2

function parse_file(fname::String)
   split.(readlines(joinpath(@__DIR__, fname)), " ")
end

# I decided to have a bit of fun with it lol
function make_ops_p1(data::Vector{Vector{SubString{String}}})
    always_true = Returns(true)
    result = Vector{Function}()

    for words in data
        if length(words) > 5
            pred = Fix2(getfield(Main, Symbol(words[8])), parse(Int, words[9]))
        else
            pred = always_true
        end

        if words[3] == "acc"
            op = Fix2(getfield(Main, Symbol(words[4])), parse(Int, words[5]))
        else
            op = Fix1(getfield(Main, Symbol(words[4])), parse(Int, words[3]))
        end

        f = let pred = pred, op = op
                x -> pred(x) ? op(x) : x
        end

        push!(result, f)
    end

    result
end

function d11_p1(fname::String = "input"; x::Int = 2026)
    data = parse_file(fname)

    for op in make_ops_p1(data)
        x = op(x)
    end

    x
end

function sort_and_shrink(xs::Vector{Int}, ys::Vector{Int})
    data = zip(Iterators.flatten((xs, ys)), Iterators.cycle((-1, 1))) |> collect |> sort
    tpls = Vector{Tuple{Int, Int}}()
    start = 0
    cnt = 0
    merging = false

    for (n, c) in data
        cnt += c
        if merging == false
            if !isempty(tpls) && tpls[end][2] + 1 == n
                start, _ = pop!(tpls)
            else
                start = n
            end
            merging = true
        elseif iszero(cnt)
            push!(tpls, (start, n))
            merging = false
        end
    end

    collect(Iterators.flatten(tpls))
end

function d11_p2(fname::String = "input")
    data = parse_file(fname)
    curr_rngs = [2026, 2026]

    for words in reverse(data)
        if words[3] == "acc"
            # acc + N
            next_rngs = map(x -> x - parse(Int, words[5]), curr_rngs)
        else
            # N - acc
            next_rngs = map(x -> parse(Int, words[3]) - x, @view curr_rngs[end:-1:begin])
        end

        if length(words) == 5
            curr_rngs = next_rngs
            continue
        end

        # The following part handles the "if" clause.

        thr = parse(Int, words[9])

        if words[8] == "<"
            thr -= 1
            curr_rngs, next_rngs = next_rngs, curr_rngs
        end

        idx = searchsortedlast(curr_rngs, thr)
        curr_rngs = curr_rngs[1:idx]
        isodd(idx) && push!(curr_rngs, thr)

        idx = searchsortedfirst(next_rngs, thr + 1)
        next_rngs = isodd(idx) ? next_rngs[idx:end] : vcat(thr + 1, @view next_rngs[idx:end])

        curr_rngs = sort_and_shrink(curr_rngs, next_rngs)
    end

    sum(zip((@view curr_rngs[1:2:end - 1]), (@view curr_rngs[2:2:end]))) do (a, b)
        b - a + 1
    end
end

end #module

using .Day11: d11_p1, d11_p2
export d11_p1, d11_p2

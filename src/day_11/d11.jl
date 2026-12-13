
module Day11

using Base: Fix1, Fix2

function parse_file(fname::String)
   split.(readlines(joinpath(@__DIR__, fname)), " ")
end

# I decided to have a bit of fun with the part 1 lol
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
    post_rngs = [2026, 2026] # [start-1, stop-1, start-2, stop-2, ...]

    for words in reverse(data)
        if words[3] == "acc"
            # acc + N
            pre_rngs = map(x -> x - parse(Int, words[5]), post_rngs)
        else
            # N - acc
            #
            # This subtraction flip the relationship between a larger value and a smaller value.
            # So, reverse slice, [end:-1:begin], is needed to keep in order.
            pre_rngs = map(x -> parse(Int, words[3]) - x, @view post_rngs[end:-1:begin])
        end

        if length(words) == 5
            post_rngs = pre_rngs
            continue
        end

        # The following part handles the "if" clause.

        # Cheap tricks for later conditional processing
        thr = parse(Int, words[9])
        if words[8] == "<"
            thr -= 1
            post_rngs, pre_rngs = pre_rngs, post_rngs
        end

        # Cases:
        #  1a) ... if acc > N
        #   Find the ranges that were not converted. Thus, X ≤ N, where X ∈ post.
        #  1b) ... if acc < N
        #   Find the ranges that were converted. Thus, X ≤ N - 1, where X ∈　pre.
        idx = searchsortedlast(post_rngs, thr)
        post_rngs = post_rngs[1:idx]
        isodd(idx) && push!(post_rngs, thr)

        # Cases:
        #  2a) ... if acc > N
        #   Find the ranges that were converted. Thus, X ≥ N + 1, where X ∈ pre.
        #  2b) ... if acc < N
        #   Find the ranges that were not converted. Thus, X ≥ N, where X ∈　post.
        idx = searchsortedfirst(pre_rngs, thr + 1)
        pre_rngs = isodd(idx) ? pre_rngs[idx:end] : vcat(thr + 1, @view pre_rngs[idx:end])

        # Sort ranges because searchsortedfirst/searchsortedlast can be only used for sorted data.
        #
        # I didn't verify whether the processing results in any overlaps,
        # but I remove them, just to be safe.
        post_rngs = sort_and_shrink(post_rngs, pre_rngs)
    end

    @assert iseven(length(post_rngs)) "Internal error."
    sum(zip((@view post_rngs[1:2:end - 1]), (@view post_rngs[2:2:end]))) do (a, b)
        b - a + 1
    end
end

end #module

using .Day11: d11_p1, d11_p2
export d11_p1, d11_p2

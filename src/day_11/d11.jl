
module Day11

#=
Reducing memory usage for the part 2 resulted in code that is hard to read.
For a version where the original intent is clearer, please refer to commit 969df88.

[Before (commit 969df88)]
julia> @time d11_p2()
  0.185291 seconds (2.98 k allocations: 116.833 MiB, 24.02% gc time)

[After]
julia> @time d11_p2()
  0.004611 seconds (919 allocations: 18.657 MiB, 24.78% gc time)

I feel like there might be a simpler algorithm, but I can’t think of one right now.
=#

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

# Note that the first argument `xs` will be modified.
function merge_and_shrink!(xs::Vector{Int}, ys::Vector{Int})
    # merge two sorted vectors
    px = length(xs)
    py = length(ys)
    resize!(xs, px + py)

    ptr = px + py - 1
    px -= 1
    py -= 1

    while px >= 1 && py >= 1
        if xs[px] > ys[py]
            xs[ptr + 1] = xs[px + 1]
            xs[ptr] = xs[px]
            px -= 2
            ptr -= 2
        else
            xs[ptr + 1] = ys[py + 1]
            xs[ptr] = ys[py]
            py -= 2
            ptr -= 2
        end
    end

    while py >= 1
        xs[ptr + 1] = ys[py + 1]
        xs[ptr] = ys[py]
        py -= 2
        ptr -= 2
    end

    length(xs) == 2 && return

    # shrink
    p1 = 1 # a range info that is under updating
    p2 = 3 # a range info being checked for potential mergingsource
    merging_flag = false
    while p2 < length(xs)
        if xs[p1 + 1] + 1 >= xs[p2]
            # In the case of a merge is needed.
            #
            # To reduce the subsequent processing, the end position of
            # a range info is updated each time.
            #
            #        |<--- merge -... . .
            #   .... [aₖ bₖ₊₁][aₖ₊₁ bₖ₊₁][aₖ₊₂ bₖ₊₂][   ][   ]....
            #         p1  ^          |
            #             +--(copy)--+
            #           (move) p2 ------> p2
            #
            xs[p1 + 1] = xs[p2 + 1]
            p2 += 2
            merging_flag = true
        else
            # Not under merging, or a merge must be termintated here.
            p1 += 2
            if merging_flag
                # Range infos to be merged are determined, so make the next starting range info.
                #
                #        |<---------- merge ---------->| p2 -> p2 (move)
                #   .... [aₖ bₖ₊₂][aₖ₊₁ bₖ₊₁][aₖ₊₂ bₖ₊₂][   ][   ]....
                #             ^        ^             |    |
                #             +---(already copied)---+    | copy the next starting range info
                #  (move) p1 ---> p1   |                  |
                #                      +----(overwrite)---+
                xs[p1] = xs[p2]
                xs[p1 + 1] = xs[p2 + 1]
                merging_flag = false
            elseif p1 != p2
                # If at least one merge already occurred, make the appropriate
                # next starting range info.
                #                                      p2 -> p2 (move)
                #   .... [aₖ bₖ][aₖ₊₁ bₖ₊₁][aₖ₊₂ bₖ₊₂][   ][   ]....
                #      (move)        ^                  |
                #         p1 -> p1   |                  | copy the next starting range info
                #                    +----(overwrite)---+
                xs[p1] = xs[p2]
                xs[p1 + 1] = xs[p2 + 1]
            else
                # If a merge has not yet occurred, only move p1 and p2 without updating.
                #                p2 ----> p2 (move)
                #   .... [aₖ bₖ][aₖ₊₁ bₖ₊₁][aₖ₊₂ bₖ₊₂][   ][   ]....
                #      (move)
                #         p1 --> p1
            end
            p2 += 2
        end
    end

    resize!(xs, p1 + 1)
end

function d11_p2(fname::String = "input")
    data = parse_file(fname)

    # vector of range infos
    #   [start-1, stop-1, start-2, stop-2, ...]
    post_rngs = [2026, 2026]
    pre_rngs = Vector{eltype(post_rngs)}(undef, length(post_rngs))

    for words in reverse(data)
        resize!(pre_rngs, length(post_rngs))
        if words[4] == "+"
            # post = pre + N
            #   --> pre = post - N
            N = parse(Int, words[5])
            for (idx, x) in enumerate(post_rngs)
                pre_rngs[idx] = x - N
            end
        else
            # post = N - pre
            #   --> pre = N - post
            #
            # This subtraction flip the relationship between a larger value and a smaller value.
            # So, reverse slice, [end:-1:begin], is needed to keep in order.
            N = parse(Int, words[3])
            for (idx, x) in enumerate(@view post_rngs[end:-1:begin])
                pre_rngs[idx] = N - x
            end
        end

        if length(words) == 5
            post_rngs, pre_rngs = pre_rngs, post_rngs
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
        #post_rngs = post_rngs[1:idx]
        resize!(post_rngs, idx)
        isodd(idx) && push!(post_rngs, thr)

        # Cases:
        #  2a) ... if acc > N
        #   Find the ranges that were converted. Thus, X ≥ N + 1, where X ∈ pre.
        #  2b) ... if acc < N
        #   Find the ranges that were not converted. Thus, X ≥ N, where X ∈　post.
        idx = searchsortedfirst(pre_rngs, thr + 1)
        if idx > 1
            if idx == 2
                pre_rngs[1] = thr + 1
            else
                deleteat!(pre_rngs, 1:(idx - 2))
                if isodd(idx)
                    deleteat!(pre_rngs, 1)
                else
                    pre_rngs[1] = thr + 1
                end
            end
        end

        # Sort ranges because searchsortedfirst/searchsortedlast can be only used for sorted data.
        #
        # I didn't verify whether the processing results in any overlaps,
        # but I remove them, just to be safe.
        merge_and_shrink!(post_rngs, pre_rngs)
    end

    @assert iseven(length(post_rngs)) "Internal error."
    sum(zip((@view post_rngs[1:2:end - 1]), (@view post_rngs[2:2:end]))) do (a, b)
        b - a + 1
    end
end

end #module

using .Day11: d11_p1, d11_p2
export d11_p1, d11_p2

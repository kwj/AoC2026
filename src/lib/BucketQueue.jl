
module BucketQueue

const FACTOR = 1.5

struct BucketQueue{T}
    buckets::Vector{Union{Missing, Vector{T}}}
    min_priority::Base.RefValue{Int}
    cnt::Base.RefValue{Int}

    function BucketQueue{T}(max_priority::Int) where {T}
        buckets = Array{Union{Missing, Vector{T}}}(missing, max_priority)
        new{T}(buckets, Ref(typemax(Int)), Ref(0))
    end
end

Base.isempty(bq::BucketQueue) = bq.cnt[] == 0

function Base.push!(bq::BucketQueue{T}, item::T, priority::Int) where {T}
    priority += 1
    if priority > length(bq.buckets)
        old_size = length(bq.buckets)
        resize!(bq.buckets, floor(Int, priority * FACTOR))
        for idx = (old_size + 1):lastindex(bq.buckets)
            bq.buckets[idx] = missing
        end
    end

    if ismissing(bq.buckets[priority])
        bq.buckets[priority] = T[]
    end
    push!(bq.buckets[priority], item)
    bq.cnt[] += 1
    if priority < bq.min_priority[]
        bq.min_priority[] = priority
    end

    bq
end

Base.push!(bq::BucketQueue, (k, v)::Pair{T, Int}) where {T} = push!(bq, k, v)

function Base.pop!(bq::BucketQueue{T}) where {T}
    isempty(bq) && throw(BoundsError("Queue is empty."))

    p = bq.min_priority[]
    while ismissing(bq.buckets[p]) || isempty(bq.buckets[p])
        p += 1
    end
    bq.min_priority[] = p
    bq.cnt[] -= 1

    # Using LIFO (last in, first out) because there are likely to be many
    # items with the same priority.
    (pop!(bq.buckets[p]), p - 1)
end

end #module

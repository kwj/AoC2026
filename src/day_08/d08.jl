
module Day08

#=
                                                     pos
                          1  2   3          K         v
  [seed(length:seed_len)][.][..][...] .... [..........X............E]
                                                                   ^
                                  The position of the last element of the `k`-th block is:
                                          E = seed_len + 1 + 2 + 3 + ... + k
                                            = seed_len + k(k + 1)/2

  Q: Where did this `X` come from?
  A: A block of length `k` starting from the k-th element from the beginning.

  Q: Where was X's previous position?
  A: prev_pos = k + (E - pos).

  Q: What is the termination condition?
  A: prev_pos is in the seed string.

  Q: How can block `K` (length: `k`) that contains `X` whoose position is `pos`, be identified?
  A: (k - 1)k/2 < pos - seed_len <= k(k + 1)/2
       assume that T = pos - seed_len
         k = Ceil[ (sqrt(8T + 1) - 1)/2 ]
=#

function parse_file(fname::String)
    lines = split.(readlines(joinpath(@__DIR__, fname)), " ")
    seed = lines[1][2]
    pos = parse(Int, lines[2][end])
    len = parse(Int, lines[3][end])

    seed, pos, len
end

function find_char(seed::AbstractString, pos::Int)
    seed_len = length(seed)

    while pos > seed_len
        k = ceil(Int, (sqrt(8 * (pos - seed_len) + 1) - 1) / 2)
        E = seed_len + div(k * (k + 1), 2)
        pos = k + (E - pos)
    end

    seed[pos]
end

function d08(fname::String; offset::Int = 0)
    seed, start_pos, len = parse_file(fname)
    start_pos += offset

    join(find_char(seed, pos) for pos = start_pos:(start_pos + len - 1))
end

d08_p1(fname::String = "input") = d08(fname; offset = 0)
d08_p2(fname::String = "input") = d08(fname; offset = 100_000_000_000_000)

end #module

using .Day08: d08_p1, d08_p2
export d08_p1, d08_p2

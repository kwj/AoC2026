
module Day08

#=
  triangular number block #: 1  2   3          K                            K+1
    [seed (length:seed_len)][.][..][...] .... [..........X.... . . . ....*][....... . .
     ^           block size: 1  2   3          k         ^               ^  k+1
     |                                                   |               |
     1                                                  pos              E
            The position of the last element of the K-th block is:
               E = seed_len + 1 + 2 + 3 + ... + k
                 = seed_len + k(k + 1)/2

  Q: Where did a character `X` (position: `pos`) within the K-th triangular number
     block come from?
  A: It came from the seed string or a chunk that starts with the k-th element
     from the beginning. The length of this chunk is `k`. Note that the chunk
     is distinct from blocks by triangular number.

  Q: Where was X's previous absolute position?
  A: prev_pos = k + (E - pos), where `E` is the absolute position of the last element
     in the K-th triangular number block. Note that the method for determining `E` is
     as described at the beginning figure.

  Q: Thus, it needs to know `k`. Given `X`s position (`pos`) and the seed string,
     how can the block `K` (length: `k`) that contains `X`, be identified?
  A: The following inequalities must be satisfied.
         (k - 1)k/2 < pos - seed_len <= k(k + 1)/2

     Let x = pos - seed_len.
             (k - 1)k/2 < x <= k(k + 1)/2
              (k - 1)k < 2x <= k(k + 1)
         k² - 2k + 1/4 < 2x + 1/4 <= k² + 2k + 1/4
           (k - 1/2)² < (8x + 1)/4 <= (k + 1/2)²
            k - 1/2 < sqrt(8x + 1)/2 <= k + 1/2

     Isolate k.
            sqrt(8x + 1) - 1         sqrt(8x + 1) + 1
            ----------------  <= k < ----------------
                   2                        2

     k is an integer lying in a half-open interval of length 1.
     Therefore, k = Ceil[ (sqrt(8x + 1) - 1)/2 ].

  Q: Okay, since showing the above, I've gotten that this problem can be solved
     using iteration—but what, then, should the termination condition be?
  A: Of course, we stop the process when prev_pos becomes to point to a
     character in the seed string, prev_pos <= seed_len in Julia.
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

    # For the algorithm used in the code below, refer to the comment at the begining.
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

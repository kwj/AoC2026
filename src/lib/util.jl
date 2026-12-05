
module Util

export undigits, undigits_r

undigits(lst::AbstractVector{T}; base::Integer = 10) where {T<:Integer} = undigits(T, lst; base = base)

function undigits(T::Type{<:Integer}, lst::AbstractVector{U}; base::Integer = 10) where {U<:Integer}
    foldr((x, acc) -> acc * base + x, lst; init = zero(T))
end

undigits_r(lst::AbstractVector{T}; base::Integer = 10) where {T<:Integer} = undigits_r(T, lst; base = base)

function undigits_r(T::Type{<:Integer}, lst::AbstractVector{U}; base::Integer = 10) where {U<:Integer}
    foldl((acc, x) -> acc * base + x, lst; init = zero(T))
end

end #module


module Day06

const CIdx = CartesianIndex

function parse_file(fname::String)
    grid = Dict{Int, Set{Int}}()
    data = split.(readlines(joinpath(@__DIR__, fname)), r"[-,]", keepempty = false)

    foreach(map.(s -> parse(Int, s), data)) do v
        key = v[1]
        union!(get!(grid, key, Set{Int}()), @view v[2:end])

        for x in @view v[2:end]
            push!(get!(grid, x, Set{Int}()), key)
        end
    end

    grid
end

function d06_p1(fname::String = "input")
    adj_dict = parse_file(fname)
    visited = Set{Int}()

    # Peeling the grid starting from the outside.
    while length(adj_dict) > 4
        outer = filter(((_, v),) -> length(v) <= 3, adj_dict)
        union!(visited, keys(outer))

        for light in keys(outer)
            for adj in adj_dict[light]
                adj ∈ visited && continue
                setdiff!(adj_dict[adj], light)
            end
            delete!(adj_dict, light)
        end
    end

    @assert length(adj_dict) == 1 "In this problem, there must be exactly one light in the center of the grid."
    keys(adj_dict) |> first
end

function d06_p2(
    fname::String = "input";
    target::Int = 2026,
    align_points::Vector{CIdx{2}} = CIdx.([(47, 30), (29, 59), (56, 35)])
)
    adj_dict = parse_file(fname)

    # Let the first corner found be the tentative origin.
    origin = something(findfirst(v -> length(v) == 2 , adj_dict))

    # coords: A dictionary mapping light IDs to Cartesian indices
    coords = Dict{Int, CIdx{2}}()
    coords[origin] = CIdx(1, 1)

    # Determine the lights along the X-axis (row) and Y-axis (column) directions,
    # starting from the tentative origin.
    for (delta, seed) in zip(CIdx.([(1, 0), (0, 1)]), adj_dict[origin])
        curr = seed
        idx = coords[origin] + delta
        coords[curr] = idx

        while length(adj_dict[curr]) == 3
            next = first(
                n for n in adj_dict[curr]
                if !haskey(coords, n) && length(adj_dict[n]) < 4
            )
            idx += delta
            coords[next] = idx
            curr = next
        end
    end

    # Create a matrix for the grid of light IDs.
    mat = zeros(Int, Tuple(maximum(values(coords))))
    for (light_id, c_idx) in coords
        mat[c_idx] = light_id
    end

    # Determine the placement of the remaining lights in column-major order.
    #
    # Example:
    #   Only (x, y) isn't determiend. The other lights—those to the left of or
    #   above (x, y)—have already been determined.
    #           ...       |     ...      |      ...
    #      (x - 1, y - 1) | (x - 1, y)   |      ...
    #          (x, y - 1) | (x, y)
    #
    #   So, (x, y) = ∩(neighbours[(x, y - 1)], neighbours[(x - 1, y)])
    #
    for x = 2:lastindex(mat, 1)
        for y = 2:lastindex(mat, 2)
            light_id = first(
                x for x in intersect(adj_dict[mat[x, y - 1]], adj_dict[mat[x - 1, y]])
                if !haskey(coords, x)
            )
            idx = CIdx(x, y)
            coords[light_id] = idx
            mat[idx] = light_id
        end
    end

    # Get the candidate coordinates of the alignment lights (ID: 1, 2, 3) and the target light.
    #
    # Since the current origin is provisional, there are a total of 8 possible patterns resulting
    # from a combination of a 90-degree rotation and reflection.
    vs = Vector{Vector{CIdx{2}}}()
    for j = 0:3
        A = rotl90(mat, j)
        push!(vs, [something(findfirst(==(k), A)) for k = (1, 2, 3, target)])
        push!(vs, [something(findfirst(==(k), A')) for k = (1, 2, 3, target)])
    end

    # Determine the correct orientation of the grid, and get the relative
    # coordinates of the alignment lights.
    light_1, light_2, light_3 = align_points
    delta_12 = light_2 - light_1
    delta_13 = light_3 - light_1
    result = filter(v -> v[2] - v[1] == delta_12 && v[3] - v[1] == delta_13, vs)
    @assert length(result) == 1 "No definitive answer was found! Something went wrong."

    # Convert relative coordinates from the origin to actual coordinates
    # to determine the target coordinates.
    cidx_1, _, _, cidx_target = first(result)
    Tuple(cidx_target + (light_1 - cidx_1))
end

end #module

using .Day06: d06_p1, d06_p2
export d06_p1, d06_p2

# test cases for example inputs on Advent of Code 2026

# I also placed the example inputs shown in the problem statements in separate
# files such as `input0`, `input1`, etc.
#
# For example:
#
# $ ls ./day_01
# d01.jl  input  input0
#
# Of course, input files can be freely named. These examples are my taste.

@testset verbose = true "Advent of Code 2026 (examples)" begin
    @testset "Day 1 / Part 1" begin
        @test d01_p1("input0") == 186276
    end
    @testset "Day 1 / Part 2" begin
        @test d01_p2("input0") == 193050
    end
end

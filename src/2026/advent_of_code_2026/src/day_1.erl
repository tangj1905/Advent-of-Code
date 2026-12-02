-module(day_1).
-export([solve_part_1/1]).


-spec solve_part_1(Lines :: [binary()]) -> integer().
solve_part_1(Lines) ->
    length(Lines).

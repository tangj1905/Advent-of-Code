-module(day_3).
-export([part_1/1, part_2/1]).
-include_lib("eunit/include/eunit.hrl").


-spec part_1(Lines :: [binary()]) -> integer().
%% Checking pairs of trees to see if the other two trees exist:
part_1(Lines) ->
    Coords = tree_coordinates([binary_to_list(Row) || Row <- Lines]),
    CoordSet = sets:from_list(Coords, [{version, 2}]),
    length([1 || {{I, J1}, {I, J2}} <- pairs(Coords),
                 sets:is_element({I + J2 - J1, J1}, CoordSet),
                 sets:is_element({I + J2 - J1, J2}, CoordSet)]).
    

-spec part_2(Lines :: [binary()]) -> integer().
%% Same idea here - we just have to be wary of double-counting.
part_2(Lines) ->
    Coords = tree_coordinates([binary_to_list(Row) || Row <- Lines]),
    CoordSet = sets:from_list(Coords, [{version, 2}]),
    Ct = length([1 || {{I1, J1}, {I2, J2}} <- pairs(Coords),
                 sets:is_element({I1 - J2 + J1, J1 + I2 - I1}, CoordSet),
                 sets:is_element({I2 - J2 + J1, J2 + I2 - I1}, CoordSet)]),
    Ct div 2.


-spec tree_coordinates(Grid :: [string()]) -> [{integer(), integer()}].
tree_coordinates(Grid) ->
    [{I, J} || {I, Row} <- lists:enumerate(Grid),
               {J, $#} <- lists:enumerate(Row)].


-spec pairs(List :: [term()]) -> [{term(), term()}].
pairs([X | Xs]) ->
    [{X, Y} || Y <- Xs] ++ pairs(Xs);
pairs([]) ->
    [].


%% Unit tests:
-define(INPUT1, [
    <<".##..">>,
    <<".##.#">>,
    <<".....">>,
    <<"#.##.">>,
    <<"..##.">>
]).
-define(INPUT2, [
    <<"#.#.#">>,
    <<".....">>,
    <<"#.#.#">>,
    <<".....">>,
    <<"#.#.#">>
]).
-define(INPUT3, [
    <<"#####">>,
    <<"#####">>,
    <<"#####">>,
    <<"#####">>,
    <<"#####">>
]).
-spec part_1_test() -> none().
part_1_test() ->
    [?assertEqual(2, part_1(?INPUT1)),
    ?assertEqual(5, part_1(?INPUT2)),
    ?assertEqual(30, part_1(?INPUT3))].


-define(INPUT4, [
    <<"....#..">>,
    <<".......">>,
    <<"#......">>,
    <<".......">>,
    <<"......#">>,
    <<".......">>,
    <<"..#....">>
]).
-define(INPUT5, [
    <<"#.###">>,
    <<".##.#">>,
    <<"##.##">>,
    <<".#.#.">>,
    <<".##.#">>
]).
-define(INPUT6, [
    <<"#######">>,
    <<"#######">>,
    <<"#######">>,
    <<"#######">>,
    <<"#######">>,
    <<"#######">>,
    <<"#######">>
]).
-spec part_2_test() -> none().
part_2_test() ->
    [?assertEqual(1, part_2(?INPUT4)),
    ?assertEqual(5, part_2(?INPUT5)),
    ?assertEqual(196, part_2(?INPUT6))].
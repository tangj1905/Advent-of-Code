-module(day_2).
-export([part_1/1, part_2/1]).
-include_lib("eunit/include/eunit.hrl").


-spec part_1(Lines :: [binary()]) -> integer().
%% Counting pairwise characters via modulus:
part_1([Line]) ->
    count([$r | binary_to_list(Line)], 0).


-spec part_2(Lines :: [binary()]) -> integer().
%% Same thing, but sort the string first.
%% It's optimal to have the r's come first, then the remaining characters in reverse:
part_2([Line]) ->
    Xs = binary_to_list(Line),
    Sorted = lists:sort(fun (C1, C2) -> string:chr("rvbgyo", C1) =< string:chr("rvbgyo", C2) end, Xs),
    count([$r | Sorted], 0).


-spec count(Str :: string(), Acc :: integer()) -> integer().
count([X1, X2 | Xs], Acc) ->
    count([X2 | Xs], Acc + distance(X1, X2));
count(_, Acc) ->
    Acc.


-spec distance(char(), char()) -> integer().
distance(C1, C2) ->
    S = "roygbv",
    P1 = string:chr(S, C1),
    P2 = string:chr(S, C2),
    case P2 - P1 of
        D when D > 0 -> D;
        D -> D + 6
    end.


%% Unit tests:
-spec part_1_test() -> none().
part_1_test() ->
    [?assertEqual(11, part_1([<<"roygbv">>])),
    ?assertEqual(30, part_1([<<"vbgyor">>])),
    ?assertEqual(35, part_1([<<"vvvvvv">>]))].


-spec part_2_test() -> none().
part_2_test() ->
    [?assertEqual(33, part_2([<<"vrvbvg">>])),
    ?assertEqual(55, part_2([<<"groovyyoyo">>])),
    ?assertEqual(103, part_2([<<"roygbvroygbvroygbv">>]))].
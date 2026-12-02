-module(day_1).
-include_lib("eunit/include/eunit.hrl").
-export([part_1/1, part_2/1]).


-spec part_1(Lines :: [binary()]) -> integer().
%% Frequency count and sort:
part_1(Lines) ->
    Freqs = frequency_count(Lines),
    [{X1, _}, {X2, _}, {X3, _} | _] = lists:sort(fun ({_, C1}, {_, C2}) -> C1 > C2 end, maps:to_list(Freqs)),
    binary_to_integer(X1) * binary_to_integer(X2) * binary_to_integer(X3).


-spec part_2(Lines :: [binary()]) -> integer().
%% Same thing, different sort criteria:
part_2(Lines) ->
    Freqs = frequency_count(Lines),
    [{X1, _}, {X2, _}, {X3, _} | _] = lists:sort(fun ({_, C1}, {_, C2}) -> C1 =< C2 end, maps:to_list(Freqs)),
    binary_to_integer(X1) * binary_to_integer(X2) * binary_to_integer(X3).


-spec frequency_count(List :: [dynamic()]) -> #{dynamic() => integer()}.
frequency_count(List) ->
    lists:foldl(
        fun (E, Acc) -> maps:update_with(E, fun (Ct) -> Ct + 1 end, 1, Acc) end,
        #{},
        List
    ).


%% Unit tests:
-define(INPUT, [
    <<"57">>,
    <<"57">>,
    <<"55">>,
    <<"57">>,
    <<"76">>,
    <<"78">>,
    <<"57">>,
    <<"45">>,
    <<"43">>,
    <<"78">>,
    <<"43">>,
    <<"76">>,
    <<"43">>,
    <<"78">>,
    <<"57">>,
    <<"45">>,
    <<"57">>,
    <<"76">>,
    <<"43">>,
    <<"43">>,
    <<"76">>
]).
-spec part_1_test() -> none().
part_1_test() ->
    ?_assert(part_1(?INPUT) =:= 186276).


-spec part_2_test() -> none().
    part_2_test() ->
        ?_assert(part_2(?INPUT) =:= 193050).
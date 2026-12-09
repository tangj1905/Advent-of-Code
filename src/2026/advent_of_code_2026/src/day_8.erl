-module(day_8).
-export([part_1/1, part_2/1]).
-include_lib("eunit/include/eunit.hrl").


-spec part_1(Lines :: [binary()]) -> binary().
%% Once again - piggy-backing from part 2:
part_1([<<"Seed: ", S/binary>>, <<"Password start: ", Start/binary>>, <<"Password length: ", L/binary>>]) ->
    {StartPos, Len} = {binary_to_integer(Start), binary_to_integer(L)},
    solve(S, StartPos, Len).


-spec part_2(Lines :: [binary()]) -> binary().
%% Recursively derive the index of the seed character given a password index:
part_2([<<"Seed: ", S/binary>>, <<"Password start: ", Start/binary>>, <<"Password length: ", L/binary>>]) ->
    {StartPos, Len} = {binary_to_integer(Start), binary_to_integer(L)},
    solve(S, StartPos + 100_000_000_000_000, Len).


-spec solve(S :: binary(), StartPos :: integer(), Len :: integer()) -> binary().
solve(S, StartPos, Len) ->
    SeedLen = byte_size(S),
    << <<(binary:at(S, index_of(SeedLen, I) - 1)):8>> ||
        I <- lists:seq(StartPos, StartPos + Len - 1) >>.


-spec index_of(SeedLen :: integer(), I :: integer()) -> integer().
%% 1-indexing since it makes the off-by-ones more bearable.
%% We utilize the fact that the nth chunk is of length n,
%% so the nth chunk is at position n * (n + 1) / 2:
index_of(SeedLen, I) when I =< SeedLen -> I;
index_of(SeedLen, I) ->
    Pos = I - SeedLen,
    ChkNo = round(math:sqrt(Pos * 2)),
    ChkPos = ChkNo * (ChkNo + 1) div 2,
    index_of(SeedLen, ChkPos + ChkNo - Pos).


%% Unit tests:
-define(INPUT, [
    <<"Seed: abcde">>,
    <<"Password start: 60">>,
    <<"Password length: 8">>
]).

-spec part_1_test() -> none().
part_1_test() ->
    ?assertEqual(<<"dceacbed">>, part_1(?INPUT)).

-spec part_2_test() -> none().
part_2_test() ->
    ?assertEqual(<<"edebcaac">>, part_2(?INPUT)).
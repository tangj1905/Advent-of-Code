-module(day_4).
-export([part_1/1, part_2/1]).
-include_lib("eunit/include/eunit.hrl").


-spec part_1(Lines :: [binary()]) -> integer().
%% Checking blocks of increasing size: 
part_1(Lines) ->
    lists:sum([solve(S) || S <- Lines]).


-spec part_2(Lines :: [binary()]) -> integer().
%% Same idea here, but concatenate the input:
part_2(Lines) ->
    solve(iolist_to_binary(Lines)).


-spec solve(S :: binary()) -> integer().
solve(S) ->
    IsPrintable = fun(Size) ->
        Chunks = chunk(S, Size),
        lists:all(
            fun(P) -> length(lists:usort([binary:at(Chunk, P) || Chunk <- Chunks]) -- [$?]) =< 1 end,
            lists:seq(0, Size - 1)
        )
    end,
    {value, N} = lists:search(IsPrintable, lists:seq(1, byte_size(S))),
    N.


-spec chunk(S :: binary(), N :: integer()) ->  [binary()].
%% Splits S into a list of N-byte sequences.
%% We pad any remainders with '?' for easier processing:
chunk(S, N) -> chunk(S, N, []).
chunk(<<>>, _, Acc) -> Acc;
chunk(S, N, Acc) ->
    case S of
        <<Chunk:N/binary, Rest/binary>> ->
            chunk(Rest, N, [Chunk | Acc]);
        _ ->
            Pad = binary:copy(<<"?">>, N - byte_size(S)),
            [<<S/binary, Pad/binary>> | Acc]
    end.


%% Unit tests:
-spec part_1_test() -> none().
part_1_test() ->
    [?assertEqual(3, part_1([<<"rgbrgbrgbr">>])),
    ?assertEqual(2, part_1([<<"?rv">>])),
    ?assertEqual(5, part_1([<<"o??v???y">>])),
    ?assertEqual(4, part_1([<<"??bg?v??">>])),
    ?assertEqual(1, part_1([<<"??b?????">>])),
    ?assertEqual(1, part_1([<<"???">>]))].


-define(INPUT, [
    <<"rro??">>,
    <<"?g">>,
    <<"?g???">>,
    <<"??r?????">>,
    <<"??g?">>,
    <<"??">>,
    <<"yy?v?o">>,
    <<"???v">>,
    <<"b?g??">>,
    <<"?y??v?or">>,
    <<"????r?o">>,
    <<"??">>,
    <<"?????">>,
    <<"?r??v?r">>
]).
-spec part_2_test() -> none().
part_2_test() ->
    ?assertEqual(16, part_2(?INPUT)).
-module(day_7).
-export([part_1/1, part_2/1]).
-include_lib("eunit/include/eunit.hrl").


-type row() :: #{binary() | x | y => number()}.
-type matrix() :: #{binary() => row()}.


-spec part_1(Lines :: [binary()]) -> {integer(), integer()}.
%% Piggy-backed from Part 2's solution:
part_1(Lines) ->
    solve(Lines, <<"SHOVEL">>).


-spec part_2(Lines :: [binary()]) -> {integer(), integer()}.
%% The constraints give us a system of equations, which we'll need
%% to use Gaussian elimination to solve:
part_2(Lines) ->
    solve(Lines, <<"X">>).


-spec solve(Lines :: [binary()], Target :: binary()) -> {integer(), integer()}.
%% Here, we process each input line-by-line and perform row reduction with each line.
%% The matrix is represented as a map of maps because it's gonna be pretty sparse:
solve(Lines, Target) -> solve(Lines, Target, #{}).
solve([Line | Lines], Target, M) ->
    {_R, M0} = row_reduce(parse(Line), M),
    solve(Lines, Target, M0);
solve([], Target, M) ->
    {R, _M0} = row_reduce(#{Target => -1.0}, M),
    case R of
        #{x := X, y := Y} when map_size(R) =:= 2 -> {trunc(X), trunc(Y)};
        _                                        -> error(indeterminate, Target)
    end.


-spec parse(Line :: binary()) -> R :: row().
parse(Line) ->
    case binary:split(Line, [<<" ">>, <<",">>], [global]) of
        [L0, <<"is">>, <<"at">>, X, Y]                   -> #{L0 => 1, x => binary_to_integer(X), y => binary_to_integer(Y)};
        [L0, <<"is">>, Dx, Dy, <<"from">>, L1]           -> #{L0 => 1, L1 => -1, x => binary_to_integer(Dx), y => binary_to_integer(Dy)};
        [L0, <<"is">>, <<"between">>, L1, <<"and">>, L2] -> #{L0 => 1, L1 => -0.5, L2 => -0.5};
        _ -> error(invalid_instruction, Line)
    end.


-spec row_reduce(R :: row(), M :: matrix()) -> {row(), matrix()}.
%% The augmented columns are keyed by 'x' and 'y' atoms (while the rest are keyed with normal binaries) -
row_reduce(R, M) ->
    case lists:search(fun is_binary/1, maps:keys(R)) of
        {value, Pivot} ->
            R0 = maps:get(Pivot, M, R),
            Factor = -(maps:get(Pivot, R) / maps:get(Pivot, R0)),
            R1 = #{Col => Factor * V || Col := V <- R0},
            ReducedR = #{C => V || C := V <- maps:merge_with(fun (_, V0, V1) -> V0 + V1 end, R, R1),
                                   C =/= Pivot,
                                   V /= 0},
            row_reduce(ReducedR, maps:update_with(Pivot, fun(V) -> V end, R, M));
        _ -> {R, M}
    end.


%% Unit tests:
-define(INPUT, [
    <<"A is at 10606,13707">>,
    <<"B is +17,-161 from A">>,
    <<"C is -91,+60 from D">>,
    <<"E is at 10379,13888">>,
    <<"G is +0,-0 from H">>,
    <<"SHOVEL is between F and C">>,
    <<"F is at 9960,13817">>,
    <<"D is between E and B">>
]).

-define(HARDER_INPUT, [
    <<"A is at 0,0">>,
    <<"A is between B and F">>,
    <<"C is +1,+1 from B">>,
    <<"X is between C and E">>,
    <<"E is +1,+1 from F">>
]).

-spec part_1_test() -> none().
part_1_test() ->
    ?assertEqual({10185, 13797}, part_1(?INPUT)).

-spec part_2_test() -> none().
part_2_test() ->
    ?assertEqual({1, 1}, part_2(?HARDER_INPUT)).
-module(day_5).
-export([part_1/1, part_2/1]).
-include_lib("eunit/include/eunit.hrl").


-spec part_1(Lines :: [binary()]) -> integer().
%% Parsing each button into a function:
part_1([Line]) ->
    Actions = [parse(B) || B <- binary:split(Line, <<" ">>, [global, trim_all])],
    Next = fun
        ({0, _}) -> stop;
        ({N, Acc}) -> {N - 1, lists:usort(Acc ++ [A(X) || X <- Acc, A <- Actions])}
    end,
    {_, Results} = iterate({3, [0]}, Next),
    lists:sum(Results).


-spec part_2(Lines :: [binary()]) -> integer().
%% Same idea here, but we also filter off elements exceeding 10000:
part_2([Line]) ->
    Actions = [parse(B) || B <- binary:split(Line, <<" ">>, [global, trim_all])],
    Next = fun ({Seen, Acc}) ->
        Acc1 = lists:usort([Res || X <- Acc,
                                   A <- Actions,
                                   Res <- [A(X)],
                                   Res =< 9999 andalso not sets:is_element(Res, Seen)]),
        case Acc1 of [] -> stop; _ -> {sets:union(Seen, sets:from_list(Acc1, [{version, 2}])), Acc1} end
    end,
    {Results, _} = iterate({sets:from_list([0], [{version, 2}]), [0]}, Next),
    sets:fold(fun erlang:'+'/2, 0, Results).


-spec parse(Button :: binary()) -> Action :: fun((integer()) -> integer()).
%% Depending on the button pressed, this generates a function that
%% performs the button's action:
parse(<<"[", A:1/binary, "]">>) ->
    fun(N) -> N * 10 + binary_to_integer(A) end;
parse(<<"[*", A:1/binary, "]">>) ->
    fun(N) -> N * binary_to_integer(A) end;
parse(<<"[/", A:1/binary, "]">>) ->
    fun(N) -> N div binary_to_integer(A) end;
parse(<<"[", A:1/binary, "->", B:1/binary, "]">>) ->
    fun(N) -> binary_to_integer(binary:replace(integer_to_binary(N), A, B, [global])) end;
parse(<<"[oct]">>) ->
    fun(N) -> binary_to_integer(integer_to_binary(N, 8)) end;
parse(<<"[bksp]">>) ->
    fun(N) -> N div 10 end.


-spec iterate(State :: term(), F :: fun((term()) -> term() | stop)) -> term().
%% A generic function that'll repeatedly iterate some initial state
%% until the given function returns 'stop' (kinda like Elixir's Stream.iterate()):
iterate(State, F) ->
    case F(State) of
        stop -> State;
        State1 -> iterate(State1, F)
    end.


%% Unit tests:
-spec part_1_test() -> none().
part_1_test() ->
    ?assertEqual(4268, part_1([<<"[9] [*9] [/2] [1->9] [oct] [bksp]">>])).


-spec part_2_test() -> none().
part_2_test() ->
    ?assertEqual(35332647, part_2([<<"[9] [*9] [/2] [1->9] [oct] [bksp]">>])).
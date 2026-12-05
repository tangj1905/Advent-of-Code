-module(aoc2026).
-export([main/1]).

-spec main(Args :: [string()]) -> none().
main([Day, Part]) ->
    application:load(aoc2026),
    io:setopts([binary]),
    Mod = list_to_existing_atom("day_" ++ Day),
    {Time, Res} = case Part of
        "1" -> timer:tc(Mod, part_1, [read_lines()], microsecond);
        "2" -> timer:tc(Mod, part_2, [read_lines()], microsecond);
        _   ->
            io:format(standard_error, <<"Only parts 1 or 2 are supported.~n">>, []),
            halt(1)
    end,
    io:format(<<"Solution: ~b~n">>, [Res]),
    io:format(<<"Finished in ~.3f s~n">>, [Time / 1000000]);
main(_) ->
    io:format(standard_error, <<"Usage: <day> <part>~n">>, []),
    halt(1).


-spec read_lines() -> [binary()].
read_lines() -> read_lines([]).
read_lines(Acc) ->
    case io:get_line("") of
        eof -> lists:reverse(Acc);
        {error, Err} ->
            io:format(standard_error, Err, []),
            halt(1);
        Line ->
            S = string:trim(Line),
            read_lines([S | Acc])
    end.

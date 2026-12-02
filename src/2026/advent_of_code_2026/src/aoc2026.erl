-module(aoc2026).
-export([main/1]).

-spec main(Args :: [string()]) -> none().
main([Day, Part]) ->
    application:load(aoc2026),
    io:setopts([binary]),
    Mod = list_to_existing_atom("day_" ++ Day),
    Res = case Part of
        "1" -> Mod:solve_part_1(read_lines());
        "2" -> Mod:solve_part_2(read_lines());
        _   ->
            io:put_chars(standard_error, <<"Only parts 1 or 2 are supported.">>),
            halt(1)
    end,
    io:format(<<"~b\n">>, [Res]);
main(_) ->
    io:put_chars(standard_error, <<"Usage: <day> <part>\n">>),
    halt(1).


-spec read_lines() -> [binary()].
read_lines() -> read_lines([]).
read_lines(Acc) ->
    case io:get_line("") of
        eof -> lists:reverse(Acc);
        {error, Err} ->
            io:put_chars(standard_error, Err),
            halt(1);
        Line ->
            S = string:trim(Line),
            read_lines([S | Acc])
    end.

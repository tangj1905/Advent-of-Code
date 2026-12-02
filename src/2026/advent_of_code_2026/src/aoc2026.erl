-module(aoc2026).
-export([main/1]).

-spec main(Args :: [string()]) -> none().
main([Day, Part]) ->
    io:format(<<"Got the following inputs: ~s ~s">>, [Day, Part]).
main(_) ->
    io:put_chars(standard_error, <<"Usage: <day> <part>">>),
    halt(1).

Advent of Code 2026
=====

My Advent of Code solutions for 2026! Written in Erlang using [Rebar3](https://rebar3.org/) for project management.

## Usage

Run `rebar3 escriptize` to generate an escript executable. This is placed under `./_build/default/bin/aoc2026` by default.

After generating the escript, use `echo "<INPUT>" | ./_build/default/bin/aoc2026 <day> <part>` to run the solution. Inputs are expected to be piped via stdin. Use `rebar3 eunit` to run all unit tests (or `rebar3 eunit --module=day_X` to run tests for a specific day).

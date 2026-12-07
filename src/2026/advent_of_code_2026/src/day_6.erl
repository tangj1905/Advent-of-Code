-module(day_6).
-export([part_1/1, part_2/1]).


%% Anchors for part 2:
-ifdef(EUNIT).
-include_lib("eunit/include/eunit.hrl").
-define(ANCHORS, #{<<"1">> => {11, 20}, <<"2">> => {10, 22}, <<"3">> => {12, 20}}).
-else.
-define(ANCHORS, #{<<"1">> => {47, 30}, <<"2">> => {29, 59}, <<"3">> => {56, 35}}).
-endif.


-spec part_1(Lines :: [binary()]) -> integer().
%% Start from vertices with in-degree <= 2 and gradually eliminate from the outside.
%% Not really a functional solution (since digraphs are implemented via ETS)
%% but you gotta work with what you've got
part_1(Lines) ->
    G = to_graph(Lines),
    C = center(G),
    digraph:delete(G),
    binary_to_integer(C).


-spec part_2(Lines :: [binary()]) -> {integer(), integer()}.
%% Given the graph, we need to fill the vertices with a logical coordinate system.
%% Then we can construct a transform matrix that'll map light 2026 back to its actual position:
part_2(Lines) ->
    G = to_graph(Lines),
    G1 = with_coordinates(G),
    {X1, Y1} = maps:get(<<"1">>, ?ANCHORS),
    {X2, Y2} = maps:get(<<"2">>, ?ANCHORS),
    {X3, Y3} = maps:get(<<"3">>, ?ANCHORS),
    {_, {I1, J1}} = digraph:vertex(G1, <<"1">>),
    {_, {I2, J2}} = digraph:vertex(G1, <<"2">>),
    {_, {I3, J3}} = digraph:vertex(G1, <<"3">>),
    {_, {I2026, J2026}} = digraph:vertex(G1, <<"2026">>),
    digraph:delete(G1),
    A = I2 - I1,
    B = J2 - J1,
    C = I3 - I1,
    D = J3 - J1,
    Det = A * D - B * C,
    Ux = (D * (X2 - X1) - B * (X3 - X1)) div Det,
    Uy = (D * (Y2 - Y1) - B * (Y3 - Y1)) div Det,
    Vx = (A * (X3 - X1) - C * (X2 - X1)) div Det,
    Vy = (A * (Y3 - Y1) - C * (Y2 - Y1)) div Det,
    Dx = I2026 - I1,
    Dy = J2026 - J1,
    {X1 + (Dx * Ux) + (Dy * Vx), Y1 + (Dx * Uy) + (Dy * Vy)}.


-spec to_graph(Lines :: [binary()]) -> digraph:graph().
%% Creates a digraph from the input format:
to_graph(Lines) ->
    Entries = [binary:split(Line, <<"-">>) || Line <- Lines],
    Edges = [E || [V, Out] <- Entries,
                  V1 <- binary:split(Out, <<",">>, [global]),
                  E <- [{V, V1}, {V1, V}]],
    Vertices = lists:uniq([V || {V, _V1} <- Edges]),
    G = digraph:new([cyclic]),
    lists:foreach(fun (V) -> digraph:add_vertex(G, V) end, Vertices),
    lists:foreach(fun ({V, V1}) -> digraph:add_edge(G, V, V1) end, Edges),
    G.


-spec center(G :: digraph:graph()) -> digraph:vertex().
%% Start from corners & remove layer-by-layer:
center(G) ->
    center(G, [V || V <- digraph:vertices(G), digraph:in_degree(G, V) =< 2]).
center(_G, [V]) -> V;
center(G, Vs) ->
    Neighbors = lists:uniq([V1 || V <- Vs, V1 <- digraph:out_neighbours(G, V)]),
    digraph:del_vertices(G, Vs),
    center(G, Neighbors).


-spec with_coordinates(G :: digraph:graph()) -> digraph:graph().
%% Start from an arbitrary corner (0, 0) & flood-fill the graph with coordinates!
%% We arbitrarily assign basis vectors for the two initial neighbors and work from there:
with_coordinates(G) ->
    {value, V0} = lists:search(fun (V) -> digraph:in_degree(G, V) =:= 2 end, digraph:vertices(G)),
    [V1, V2] = digraph:out_neighbours(G, V0),
    digraph:add_vertex(G, V0, {0, 0}),
    digraph:add_vertex(G, V1, {0, 1}),
    digraph:add_vertex(G, V2, {1, 0}),
    flood(G, [V1, V2]).


-spec flood(G :: digraph:graph(), Frontier :: [digraph:vertex()]) -> digraph:graph().
flood(G, []) -> G;
flood(G, Vs) ->
    Connections = [{V1, V0} || V0 <- Vs,
                               V1 <- digraph:out_neighbours(G, V0),
                               {_V, []} <- [digraph:vertex(G, V1)]],
    FromPos = maps:groups_from_list(
        fun ({V1, _V0}) -> V1 end,
        fun ({_V1, V0}) -> {_V, Pos} = digraph:vertex(G, V0), Pos end,
        Connections
    ),
    maps:foreach(
        fun (V1, [{0, J}]) -> digraph:add_vertex(G, V1, {0, J + 1});
            (V1, [{I, 0}]) -> digraph:add_vertex(G, V1, {I + 1, 0});
            (V1, [{I1, J1}, {I2, J2}]) -> digraph:add_vertex(G, V1, {max(I1, I2), max(J1, J2)}) end,
        FromPos
    ),
    flood(G, maps:keys(FromPos)).


%% Unit tests:
-ifdef(EUNIT).
-define(INPUT, [
    <<"2026-8">>,
    <<"6-9,8">>,
    <<"1-4,6">>,
    <<"5-2026,6,2">>,
    <<"9-2,4">>,
    <<"3-1">>,
    <<"8-3">>
]).

-spec part_1_test() -> none().
part_1_test() ->
    ?assertEqual(6, part_1(?INPUT)).

-spec part_2_test() -> none().
part_2_test() ->
    ?assertEqual({12, 22}, part_2(?INPUT)).
-endif.
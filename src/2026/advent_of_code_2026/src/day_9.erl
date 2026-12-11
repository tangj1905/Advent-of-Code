-module(day_9).
-export([part_1/1, part_2/1]).
-include_lib("eunit/include/eunit.hrl").


-spec dir(Trace :: char()) -> [{integer(), integer()}].
%% Connection directions for each trace:
dir($|) -> [{-1, 0}, {1, 0}];
dir($-) -> [{0, -1}, {0, 1}];
dir($F) -> [{1, 0}, {0, 1}];
dir($7) -> [{1, 0}, {0, -1}];
dir($L) -> [{-1, 0}, {0, 1}];
dir($J) -> [{-1, 0}, {0, -1}];
dir($.) -> [{1, 0}, {-1, 0}, {0, 1}, {0, -1}].


-spec cost(Trace :: char()) -> integer().
%% Cost to print each trace:
cost($|) -> 2;
cost($-) -> 3;
cost($F) -> 5;
cost($7) -> 7;
cost($L) -> 11;
cost($J) -> 13;
cost($.) -> 0.


-spec part_1(Lines :: [binary()]) -> integer().
%% Construct the graph and iteratively fill in required pieces:
part_1(Lines) ->
    G = to_graph(Lines),
    S = time_to_print(fill_unknowns(G, fun select_trace_1/2)),
    digraph:delete(G),
    S.


-spec part_2(Lines :: [binary()]) -> binary().
%% Add heuristics to eliminate impossible edges:
part_2(Lines) ->
    G = to_graph(Lines),
    S = time_to_print(fill_unknowns(G, fun select_trace_2/2)),
    digraph:delete(G),
    S.


-spec to_graph(Lines :: [binary()]) -> G :: digraph:graph().
to_graph(Lines) ->
    G = digraph:new(),
    Poss = [{Trace, {X, Y}} || {X, Row} <- lists:enumerate(0, Lines),
                               {Y, Trace} <- lists:enumerate(0, binary_to_list(Row)),
                               Trace =/= $#],
    %% Filling in all vertices:
    lists:foreach(fun ({Trace, Pos}) -> digraph:add_vertex(G, Pos, Trace) end, Poss),
    
    %% ...then all edges:
    lists:foreach(fun ({Trace, Pos = {X, Y}}) ->
        Neighbors = [Nb || {Dx, Dy} <- dir(Trace), {Nb, _} <- [digraph:vertex(G, {X + Dx, Y + Dy})]],
        lists:foreach(fun (Nb) -> digraph:add_edge(G, {Pos, Nb}, Pos, Nb, []) end, Neighbors)
    end, Poss),
    
    %% ...then culling one-way edges:
    lists:foreach(fun ({_Trace, Pos}) ->
        Ins = digraph:in_neighbours(G, Pos),
        Es = [E || E = {_, Nb} <- digraph:out_edges(G, Pos), not lists:member(Nb, Ins)],
        digraph:del_edges(G, Es)
    end, Poss),
    G.


-spec fill_unknowns(G :: digraph:graph(), TraceSelector :: fun()) -> digraph:graph().
fill_unknowns(G, TraceSelector) -> fill_unknowns(G, digraph:vertices(G), TraceSelector, false).
fill_unknowns(G, [], _, false) -> G;
fill_unknowns(G, [], TraceSelector, true) -> fill_unknowns(G, digraph:vertices(G), TraceSelector, false);
fill_unknowns(G, [Pos | Poss], TraceSelector, HasChange) ->
    case digraph:vertex(G, Pos) of
        {_, $.} -> fill_unknowns(G, Poss, TraceSelector, fill_unknown_trace(G, Pos, TraceSelector) orelse HasChange);
        _ ->       fill_unknowns(G, Poss, TraceSelector, HasChange)
    end.


-spec fill_unknown_trace(G :: digraph:graph(), Pos :: digraph:vertex(), TraceSelector :: fun()) -> bool.
fill_unknown_trace(G, Pos, TraceSelector) ->
    case TraceSelector(G, {X, Y} = Pos) of
        $. -> false;
        Trace ->
            NewNeighbors = [{X + Dx, Y + Dy} || {Dx, Dy} <- dir(Trace)],
            Es = [E || Nb <- digraph:in_neighbours(G, Pos), not lists:member(Nb, NewNeighbors), E <- [{Pos, Nb}, {Nb, Pos}]],
            digraph:del_edges(G, Es),
            digraph:add_vertex(G, Pos, Trace),
            true
    end.


-spec select_trace_1(G :: digraph:graph(), Pos :: digraph:vertex()) -> char().
%% Part 1 - If a trace is unknown but can be determined (by having exactly two fixed neighbors), fill it:
select_trace_1(G, Pos = {X, Y}) ->
    Neighbors = digraph:in_neighbours(G, Pos),
    FixedNeighbors = case Neighbors of
        Ins = [_, _] -> Ins;
        Ins -> [In || In <- Ins, {_, Trace} <- [digraph:vertex(G, In)], Trace =/= $.]
    end,
    case [{X1 - X, Y1 - Y} || {X1, Y1} <- lists:sort(FixedNeighbors)] of
        [{-1, 0}, {1, 0}] -> $|;
        [{0, -1}, {0, 1}] -> $-;
        [{0, -1}, {1, 0}] -> $7;
        [{0, 1}, {1, 0}] -> $F;
        [{-1, 0}, {0, 1}] -> $L;
        [{-1, 0}, {0, -1}] -> $J;
        _ -> $.
    end.


-spec select_trace_2(G :: digraph:graph(), Pos :: digraph:vertex()) -> char().
%% Part 2 - If there's one known neighbor, follow that neighbor's chain and eliminate
%% the spot that it lands on (backtracking timed out, so we're using heuristics instead)
select_trace_2(G, Pos) ->
    case select_trace_1(G, Pos) of
        $. ->
            FixedNeighbors = [Nb || Nb <- digraph:in_neighbours(G, Pos), {_, Trace} <- [digraph:vertex(G, Nb)], Trace =/= $.],
            case FixedNeighbors of [Nb] -> eliminate_chain_end(G, Pos, Nb); _ -> true end,
            $.;
        Trace -> Trace
    end.


-spec eliminate_chain_end(G :: digraph:graph(), Pos :: digraph:vertex(), Pos1 :: digraph:vertex()) -> true.
eliminate_chain_end(G, Pos, Pos1) ->
    Walk = fun F(P1, P2) ->
        case digraph:out_neighbours(G, P2) of
            [P1, P] -> F(P2, P);
            [P, P1] -> F(P2, P);
            _ -> P2
        end
    end,
    End = Walk(Pos, Pos1),
    digraph:del_edges(G, [{Pos, End}, {End, Pos}]).


-spec time_to_print(G :: digraph:graph()) -> integer().
time_to_print(G) ->
    lists:sum([cost(Trace) * (1 + X + Y * 1000) || V <- digraph:vertices(G),
                                                   {{X, Y}, Trace} <- [digraph:vertex(G, V)]]).


%% Unit tests:
-define(INPUT, [
    <<"..........">>,
    <<".|.F..|...">>,
    <<"..|....-..">>,
    <<"...L.F-..J">>,
    <<"L...#...-.">>,
    <<".....-...|">>,
    <<"..7#L..|..">>,
    <<"|.........">>,
    <<"..||..-.-.">>,
    <<"..........">>
]).

-spec part_1_test() -> none().
part_1_test() ->
    ?assertEqual(1853455, part_1(?INPUT)).

-spec part_2_test() -> none().
part_2_test() ->
    ?assertEqual(2663193, part_2(?INPUT)).
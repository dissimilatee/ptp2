:- discontiguous state/2.
:- discontiguous initial/2.
:- discontiguous transition/4.

list_difference([], _, []).
list_difference([H|T], ToRemove, Result) :-
    member(H, ToRemove), !,
    list_difference(T, ToRemove, Result).
list_difference([H|T], ToRemove, [H|Result]) :-
    \+ member(H, ToRemove),
    list_difference(T, ToRemove, Result).

reachable_states(TestID, ReachableStates) :-
    findall(Init, initial(TestID, Init), InitialStates),
    traverse_graph(TestID, InitialStates, [], Visited),
    sort(Visited, ReachableStates).

unreachable_states(TestID, UnreachableStates) :-
    reachable_states(TestID, Reachable),
    findall(S, state(TestID, S), AllUnsorted),
    sort(AllUnsorted, AllStates),
    list_difference(AllStates, Reachable, UnreachableStates).

traverse_graph(_, [], Visited, Visited).
traverse_graph(TestID, [Current|RestFrontier], Visited, Result) :-
    member(Current, Visited), !,
    traverse_graph(TestID, RestFrontier, Visited, Result).
traverse_graph(TestID, [Current|RestFrontier], Visited, Result) :-
    \+ member(Current, Visited),
    findall(Next, transition(TestID, Current, _, Next), Neighbors),
    append(Neighbors, RestFrontier, NewFrontier),
    traverse_graph(TestID, NewFrontier, [Current|Visited], Result).

% test 1: fully reachable automaton
state(test1, q0).
state(test1, q1).
state(test1, q2).

initial(test1, q0).

transition(test1, q0, a, q1).
transition(test1, q1, b, q2).

% test 2: one unreachable state
state(test2, q0).
state(test2, q1).
state(test2, q2).

initial(test2, q0).

transition(test2, q0, a, q1).

% test 3: several unreachable states
state(test3, q0).
state(test3, q1).
state(test3, q2).
state(test3, q3).
state(test3, q4).

initial(test3, q0).

transition(test3, q0, a, q1).
transition(test3, q3, x, q4).

% test 4: automaton with cycles, fully reachable
state(test4, q0).
state(test4, q1).
state(test4, q2).
state(test4, q3).

initial(test4, q0).

transition(test4, q0, a, q1).
transition(test4, q1, b, q2).
transition(test4, q2, c, q0).
transition(test4, q2, d, q3).

run_tests :-
    run_single_test(test1, 'Test 1: fully reachable automaton'),
    run_single_test(test2, 'Test 2: one unreachable state'),
    run_single_test(test3, 'Test 3: several unreachable states'),
    run_single_test(test4, 'Test 4: automaton with cycles').

run_single_test(TestID, Description) :-
    format('~w~n', [Description]),
    findall(S, state(TestID, S), AllUnsorted),
    sort(AllUnsorted, AllStates),
    format('  All states         : ~w~n', [AllStates]),
    reachable_states(TestID, Reachable),
    format('  Reachable states   : ~w~n', [Reachable]),
    unreachable_states(TestID, Unreachable),
    format('  Unreachable states : ~w~n~n', [Unreachable]).

main :- run_tests.

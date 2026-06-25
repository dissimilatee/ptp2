:- discontiguous production/3.

all_productive([], _).
all_productive([t(_)|T], Prod) :- all_productive(T, Prod).
all_productive([nt(N)|T], Prod) :- member(N, Prod), all_productive(T, Prod).

productive_step(TestID, ProdIn, ProdOut) :-
    findall(Lhs, (production(TestID, Lhs, Rhs), all_productive(Rhs, ProdIn)), L),
    sort(L, ProdOut).

fixpoint_loop(TestID, ProdIn, ProdOut) :-
    productive_step(TestID, ProdIn, ProdNext),
    ( ProdNext == ProdIn -> ProdOut = ProdIn ; fixpoint_loop(TestID, ProdNext, ProdOut) ).

productive_nonterminals(TestID, Prod) :-
    fixpoint_loop(TestID, [], Prod).

unproductive_nonterminals(TestID, Unprod) :-
    productive_nonterminals(TestID, Prod),
    findall(Lhs, production(TestID, Lhs, _), AllUnsorted),
    sort(AllUnsorted, All),
    subtract(All, Prod, Unprod).

eliminate_unproductive(TestID, Simplified) :-
    productive_nonterminals(TestID, Prod),
    findall(Lhs-Rhs,
        ( production(TestID, Lhs, Rhs),
          member(Lhs, Prod),
          rhs_ok(Rhs, Prod)
        ),
        Simplified).

rhs_ok([], _).
rhs_ok([t(_)|T], Prod) :- rhs_ok(T, Prod).
rhs_ok([nt(N)|T], Prod) :- member(N, Prod), rhs_ok(T, Prod).

show_symbol(t(S)) :- write(S).
show_symbol(nt(S)) :- write(S).

show_rhs([]) :- write(epsilon).
show_rhs([S]) :- show_symbol(S).
show_rhs([S|T]) :- T \= [], show_symbol(S), write(' '), show_rhs(T).

show_production(Lhs-Rhs) :-
    write(Lhs), write(' -> '), show_rhs(Rhs).

show_grammar([]).
show_grammar([P]) :- !, show_production(P).
show_grammar([P|T]) :- show_production(P), write('; '), show_grammar(T).

show_set([]) :- write('{}').
show_set(Set) :-
    Set \= [],
    write('{'), show_set_elems(Set), write('}').

show_set_elems([X]) :- write(X).
show_set_elems([X|T]) :- T \= [], write(X), write(', '), show_set_elems(T).

run_test(TestID, Desc, ExpProd, ExpUnprod) :-
    findall(Lhs-Rhs, production(TestID, Lhs, Rhs), Grammar),
    productive_nonterminals(TestID, Prod),
    unproductive_nonterminals(TestID, Unprod),
    eliminate_unproductive(TestID, Simplified),
    format('~w~n', [Desc]),
    write('  Grammar             : '), show_grammar(Grammar), nl,
    write('  Expected productive : '), show_set(ExpProd), nl,
    write('  Actual productive   : '), show_set(Prod), nl,
    write('  Expected unproduct. : '), show_set(ExpUnprod), nl,
    write('  Actual unproduct.   : '), show_set(Unprod), nl,
    write('  Simplified grammar  : '), show_grammar(Simplified), nl,
    ( Prod == ExpProd, Unprod == ExpUnprod -> write('  PASS') ; write('  FAIL') ), nl, nl.

% Test 1: S -> A B; A -> a; B -> b  (all productive)
production(test1, 'S', [nt('A'), nt('B')]).
production(test1, 'A', [t(a)]).
production(test1, 'B', [t(b)]).

% Test 2: S -> A B | a; A -> a; B -> B C; C -> B  (B, C unproductive)
production(test2, 'S', [nt('A'), nt('B')]).
production(test2, 'S', [t(a)]).
production(test2, 'A', [t(a)]).
production(test2, 'B', [nt('B'), nt('C')]).
production(test2, 'C', [nt('B')]).

% Test 3: S -> A; A -> B; B -> C; C -> c  (chain, several fixpoint rounds)
production(test3, 'S', [nt('A')]).
production(test3, 'A', [nt('B')]).
production(test3, 'B', [nt('C')]).
production(test3, 'C', [t(c)]).

% Test 4: S -> A | D; A -> a; D -> D D  (D isolated, unproductive)
production(test4, 'S', [nt('A')]).
production(test4, 'S', [nt('D')]).
production(test4, 'A', [t(a)]).
production(test4, 'D', [nt('D'), nt('D')]).

main :-
    run_test(test1, 'Test 1: all nonterminals productive', ['A','B','S'], []),
    run_test(test2, 'Test 2: B and C unproductive (mutual recursion without base case)', ['A','S'], ['B','C']),
    run_test(test3, 'Test 3: chain that becomes productive after several fixpoint rounds', ['A','B','C','S'], []),
    run_test(test4, 'Test 4: isolated unproductive nonterminal D', ['A','S'], ['D']).

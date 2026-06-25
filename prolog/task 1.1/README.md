## Парадигма логічного програмування, мова Пролог

### Розділ 1. Варіант 20

*Вилучити зі списку елементи, що входять у нього двічі.*

### Код програми
```prolog
count(_, [], 0).
count(X, [X|T], N) :-
    count(X, T, N1),
    N is N1 + 1.
count(X, [Y|T], N) :-
    X \= Y,
    count(X, T, N).

remove_twice(List, Result) :-
    remove_twice(List, List, Result).

remove_twice([], _, []).
remove_twice([H|T], Full, Result) :-
    count(H, Full, N),
    remove_twice(T, Full, Rest),
    ( N =:= 2 -> Result = Rest ; Result = [H|Rest] ).

show_array(List) :-
    write('['),
    write_elements(List),
    write(']').

write_elements([]).
write_elements([X]) :- write(X).
write_elements([H|T]) :-
    write(H), write(', '),
    write_elements(T).

run_test(N, Input, Expected) :-
    remove_twice(Input, Result),
    format("Test ~w:~n", [N]),
    write("  Input:    "), show_array(Input), nl,
    write("  Expected: "), show_array(Expected), nl,
    write("  Result:   "), show_array(Result), nl,
    ( Result = Expected -> write("  PASS\n\n") ; write("  FAIL\n\n") ).

main :-
    write("Choose input type:\n"),
    write("1 - Int\n"),
    write("2 - Double\n"),
    write("3 - String\n"),
    read(_Choice),

    write("Enter elements (for example, [1,2,3]):\n"),
    read(Input),

    remove_twice(Input, Result),
    write("Result: "), show_array(Result), nl, nl,

    run_test(1, [1,2,3,2,4,5,1,1], [1,3,4,5,1,1]),
    run_test(2, [a,b,a,c,b], [c]),
    run_test(3, [1.1,2.2,1.1,3.3], [2.2,3.3]),
    run_test(4, [5,5,5,6,6,7], [5,5,5,7]).
```

### Результати тестів
![Tests](tests.jpg)

## Парадигма логічного програмування, мова Пролог

### Розділ 1. Варіант 58

*Підрахувати кількість від'ємних чисел у списку та сформувати список з номерами позицій цих чисел.*

### Код програми
```prolog
negative_positions(List, Count, Positions) :-
    negative_positions_from(List, 1, Positions),
    length(Positions, Count).

negative_positions_from([], _, []).
negative_positions_from([H|T], Idx, Positions) :-
    Idx1 is Idx + 1,
    negative_positions_from(T, Idx1, RestPositions),
    ( H < 0 -> Positions = [Idx|RestPositions] ; Positions = RestPositions ).

show_array(List) :-
    write('['),
    write_elements(List),
    write(']').

write_elements([]).
write_elements([X]) :- write(X).
write_elements([H|T]) :-
    write(H), write(', '),
    write_elements(T).

run_test(N, Input, ExpCount, ExpPositions) :-
    negative_positions(Input, Count, Positions),
    format("Test ~w:~n", [N]),
    write("  Input:    "), show_array(Input), nl,
    format("  Expected: count = ~w, positions = ", [ExpCount]), show_array(ExpPositions), nl,
    format("  Result:   count = ~w, positions = ", [Count]), show_array(Positions), nl,
    ( Count =:= ExpCount, Positions = ExpPositions -> write("  PASS\n\n") ; write("  FAIL\n\n") ).

main :-
    write("Choose input type:\n"),
    write("1 - Int\n"),
    write("2 - Double\n"),
    read(_Choice),

    write("Enter elements (for example, [1,-2,3]):\n"),
    read(Input),

    negative_positions(Input, Count, Positions),
    format("Result: count = ~w, positions = ", [Count]), show_array(Positions), nl, nl,

    run_test(1, [3,-1,4,-1,5,-9,2], 3, [2,4,6]),
    run_test(2, [1,2,3,4,5], 0, []),
    run_test(3, [-1,-2,-3], 3, [1,2,3]),
    run_test(4, [-1.5,2.0,-3.5,0.0,-0.1], 3, [1,3,5]).
```

### Результати тестів
![Tests](tests.jpg)

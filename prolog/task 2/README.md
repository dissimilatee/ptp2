## Парадигма логічного програмування, мова Пролог

### Розділ 2. Варіант 28

*Розбити заданий список на кілька списків, записуючи у перший список значення, які менші за 11, у другий – які менші за 22 та не потрапили до попереднього списку, у третій – які менші за 33 та не потрапили до двох попередніх списків, у четвертий – які менші за 44 та не потрапили до попередніх списків і т.д.*

### Код програми
```prolog
bucket_index(X, Idx) :- bucket_index(X, 0, Idx).

bucket_index(X, K, K) :-
    Threshold is 11 * (K + 1),
    X < Threshold, !.
bucket_index(X, K, Idx) :-
    K1 is K + 1,
    bucket_index(X, K1, Idx).

split_by_elevens(List, Result) :-
    findall(X-Idx, (member(X, List), bucket_index(X, Idx)), Pairs),
    findall(I, member(_-I, Pairs), Idxs),
    sort(Idxs, UniqueIdxs),
    findall(Bucket,
        ( member(I, UniqueIdxs),
          findall(X, member(X-I, Pairs), Bucket)
        ),
        Result).

show_array(List) :-
    write('['),
    write_elements(List),
    write(']').

write_elements([]).
write_elements([X]) :- write(X).
write_elements([H|T]) :-
    write(H), write(', '),
    write_elements(T).

show_2d_array(List) :-
    write('['),
    write_sub_elements(List),
    write(']').

write_sub_elements([]).
write_sub_elements([X]) :- show_array(X).
write_sub_elements([H|T]) :-
    show_array(H), write(', '),
    write_sub_elements(T).

run_test(N, Input, Expected) :-
    split_by_elevens(Input, Result),
    format("Test ~w:~n", [N]),
    write("  Input:    "), show_array(Input), nl,
    write("  Expected: "), show_2d_array(Expected), nl,
    write("  Result:   "), show_2d_array(Result), nl,
    ( Result = Expected -> write("  PASS\n\n") ; write("  FAIL\n\n") ).

main :-
    write("Enter elements (for example, [1,2,3]):\n"),
    read(Input),

    split_by_elevens(Input, Result),
    write("Result: "), show_2d_array(Result), nl, nl,

    run_test(1, [5,15,25,35,3], [[5,3],[15],[25],[35]]),
    run_test(2, [40,12,1,23], [[1],[12],[23],[40]]),
    run_test(3, [-4,0,10,21,33], [[-4,0,10],[21],[33]]),
    run_test(4, [11,22,33,44], [[11],[22],[33],[44]]).
```

### Результати тестів
![Tests](tests.jpg)

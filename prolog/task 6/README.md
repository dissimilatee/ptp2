## Парадигма логічного програмування, мова Пролог

### Розділ 6. Варіант В (8-10 балів)

*Розробка простої експертної системи.*

Об'єкти ідентифікації — тварини, назви яких українською починаються на літеру **"В"**: вовк, ведмідь, верблюд, видра, ворона, вепр, валабі, вікунья, в'юрок (9 об'єктів, що задовольняє вимогу "не менше 8").

Використано класифікатор (узагальнююче поняття) — клас тварини: ссавець / птах (+1 бал), а також властивість із трьома альтернативами — тип живлення: хижак / травоїдний / всеїдний (+1 бал).

### Код програми
```prolog
:- dynamic known/3.

% Об'єкти -- тварини, назви яких починаються на літеру "В" (варіант)

klas(vovk, ssavets).
klas(vedmid, ssavets).
klas(verbljud, ssavets).
klas(vydra, ssavets).
klas(vorona, ptah).
klas(vepr, ssavets).
klas(valabi, ssavets).
klas(vikunja, ssavets).
klas(vjurok, ptah).

% Середовище проживання: lis (ліс), step (степ), pustelia (пустеля), voda (водойма)
seredovysche(vovk, lis).
seredovysche(vedmid, lis).
seredovysche(verbljud, pustelia).
seredovysche(vydra, voda).
seredovysche(vorona, lis).
seredovysche(vepr, lis).
seredovysche(valabi, step).
seredovysche(vikunja, step).
seredovysche(vjurok, lis).

% Тип живлення (3 альтернативи): hyzhak (хижак), travoyidnyi (травоїдний), vseyidnyi (всеїдний)
zhyvlennia(vovk, hyzhak).
zhyvlennia(vedmid, vseyidnyi).
zhyvlennia(verbljud, travoyidnyi).
zhyvlennia(vydra, hyzhak).
zhyvlennia(vorona, vseyidnyi).
zhyvlennia(vepr, vseyidnyi).
zhyvlennia(valabi, travoyidnyi).
zhyvlennia(vikunja, travoyidnyi).
zhyvlennia(vjurok, travoyidnyi).

% Активність: den (вдень), nich (вночі)
aktyvnist(vovk, nich).
aktyvnist(vedmid, den).
aktyvnist(verbljud, den).
aktyvnist(vydra, den).
aktyvnist(vorona, den).
aktyvnist(vepr, nich).
aktyvnist(valabi, nich).
aktyvnist(vikunja, den).
aktyvnist(vjurok, den).

name_display(vovk, "Вовк").
name_display(vedmid, "Ведмідь").
name_display(verbljud, "Верблюд").
name_display(vydra, "Видра").
name_display(vorona, "Ворона").
name_display(vepr, "Вепр").
name_display(valabi, "Валабі").
name_display(vikunja, "Вікунья").
name_display(vjurok, "В'юрок").

ssavets_chy_ptah(X) :- klas(X, ssavets).
khyzhyi(X) :- zhyvlennia(X, hyzhak).
lisovyi_zhytel(X) :- seredovysche(X, lis).

identify(Animal) :-
    retractall(known(_, _, _)),
    write("============================================"), nl,
    write("   Експертна система \"Тварини на В\"        "), nl,
    write("============================================"), nl,
    write("Загадайте одну з тварин:"), nl,
    write("вовк, ведмідь, верблюд, видра, ворона,"), nl,
    write("вепр, валабі, вікунья, в'юрок"), nl,
    write("Відповідайте \"y.\" або \"n.\""), nl, nl,
    infer_animal(Animal),
    !.

identify(unknown) :-
    nl, write("На жаль, за вашими відповідями тварину не вдалося визначити."), nl.

infer_animal(X) :-
    klas(X, _),
    check_klas(X),
    check_seredovysche(X),
    check_zhyvlennia(X),
    check_aktyvnist(X),
    nl, write("=> Ви загадали: "), name_display(X, Name), write(Name), nl.

check_klas(X)         :- klas(X, Val), ask(klas, Val).
check_seredovysche(X) :- seredovysche(X, Val), ask(seredovysche, Val).
check_zhyvlennia(X)   :- zhyvlennia(X, Val), ask(zhyvlennia, Val).
check_aktyvnist(X)    :- aktyvnist(X, Val), ask(aktyvnist, Val).

describe_animal(Animal) :-
    klas(Animal, _),
    !,
    name_display(Animal, Name),
    write(" Характеристики тварини: "), write(Name), nl,
    klas(Animal, Klas),
    write("- Клас:             "), write(Klas), nl,
    seredovysche(Animal, Sered),
    write("- Середовище:       "), write(Sered), nl,
    zhyvlennia(Animal, Zhyv),
    write("- Тип живлення:     "), write(Zhyv), nl,
    aktyvnist(Animal, Akt),
    write("- Активність:       "), write(Akt), nl.

describe_animal(Animal) :-
    nl, write("На жаль, \""), write(Animal), write("\" відсутній(я) у базі знань."), nl.

ask(Property, Value) :-
    known(yes, Property, Value), !.

ask(Property, Value) :-
    known(no, Property, Value), !, fail.

ask(Property, Value) :-
    known(yes, Property, OtherValue),
    OtherValue \== Value,
    !,
    assertz(known(no, Property, Value)),
    fail.

ask(Property, Value) :-
    format_question(Property, Value),
    read(Response),
    process_response(Response, Property, Value).

process_response(y, Property, Value) :-
    assertz(known(yes, Property, Value)), !.

process_response(n, Property, Value) :-
    assertz(known(no, Property, Value)), !, fail.

process_response(_, Property, Value) :-
    write("Некоректний ввід. Введіть рівно \"y.\" або \"n.\""), nl,
    ask(Property, Value).

format_question(klas, ssavets) :- write("Це ссавець? (y/n)> ").
format_question(klas, ptah)    :- write("Це птах? (y/n)> ").

format_question(seredovysche, lis)      :- write("Її основне середовище -- ліс? (y/n)> ").
format_question(seredovysche, step)     :- write("Її основне середовище -- степ? (y/n)> ").
format_question(seredovysche, pustelia) :- write("Її основне середовище -- пустеля? (y/n)> ").
format_question(seredovysche, voda)     :- write("Її основне середовище -- водойма? (y/n)> ").

format_question(zhyvlennia, hyzhak)      :- write("Вона хижак? (y/n)> ").
format_question(zhyvlennia, travoyidnyi) :- write("Вона травоїдна? (y/n)> ").
format_question(zhyvlennia, vseyidnyi)   :- write("Вона всеїдна? (y/n)> ").

format_question(aktyvnist, den)  :- write("Вона активна вдень? (y/n)> ").
format_question(aktyvnist, nich) :- write("Вона активна вночі? (y/n)> ").

run_demo(Animal) :-
    retractall(known(_, _, _)),
    klas(Animal, Klas), assertz(known(yes, klas, Klas)),
    seredovysche(Animal, Sered), assertz(known(yes, seredovysche, Sered)),
    zhyvlennia(Animal, Zhyv), assertz(known(yes, zhyvlennia, Zhyv)),
    aktyvnist(Animal, Akt), assertz(known(yes, aktyvnist, Akt)),
    name_display(Animal, Name),
    format("Test (~w):~n", [Name]),
    findall(A, (klas(A,_), check_klas(A), check_seredovysche(A), check_zhyvlennia(A), check_aktyvnist(A)), [Found|_]),
    name_display(Found, FoundName),
    format("  Загадано:    ~s~n", [Name]),
    format("  Визначено:   ~s~n", [FoundName]),
    ( Found == Animal -> write("  PASS") ; write("  FAIL") ), nl, nl.

main :-
    run_demo(vovk),
    run_demo(vorona),
    run_demo(verbljud),
    run_demo(vjurok),
    retractall(known(_, _, _)).
```

На скріншоті показано приклад інтерактивного діалогу `identify/1` (загадано "Верблюд", система визначила його за 5 запитаннями), а далі — автоматичний прогін чотирьох тестів через `main/0`, який підставляє відомі властивості обраної тварини у базу `known/3` і перевіряє, що алгоритм виведення `infer_animal/1` коректно її визначає.

### Результати тестів
![Tests](tests.jpg)

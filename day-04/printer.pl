:- initialization(main, main).

color('?', _) :- !.
color(C, C) :- memberchk(C, [r, o, y, g, b, v]), !.
color(C, _) :- format(user_error, "not a color: ~w~n", [C]), halt(1).

instructions(Line, Count) :-
    string_chars(Line, Chars),
    maplist(color, Chars, Barcode),
    length(Barcode, Length),
    between(1, Length, Count),
    length(Loop, Count),
    append(Loop, Printer, Printer),
    append(Barcode, _, Printer),
    !.

hue(r, 196). hue(o, 208). hue(y, 226). hue(g, 46). hue(b, 33). hue(v, 129).

cell(X) :- var(X), !, format("\e[90m· \e[0m").
cell(X) :- hue(X, H), format("\e[1;38;5;16;48;5;~dm~w \e[0m", [H, X]).

lay([], _, _, none).
lay([C | Cs], [S | Ss], I, Clash) :-
    (   C = S
    ->  I1 is I + 1, lay(Cs, Ss, I1, Clash)
    ;   Clash = I
    ).

rows([], _, _, _) :- nl.
rows([C | Cs], Count, I, Clash) :-
    (   I mod Count =:= 0 -> format("~n  ") ; true ),
    (   I == Clash -> format("\e[1;97;41m✗ \e[0m") ; cell(C) ),
    I1 is I + 1,
    (   Clash \== none, I1 > Clash, I1 mod Count =:= 0
    ->  nl
    ;   rows(Cs, Count, I1, Clash)
    ).

frame(Count, Loop, Barcode, Clash) :-
    format("\e[?25l\e[2J\e[H~n  \e[1m~d instructions\e[0m~n~n  ", [Count]),
    maplist(cell, Loop),
    nl,
    rows(Barcode, Count, 0, Clash),
    (   Clash == none
    ->  format("~n  \e[32mprinted\e[0m~n")
    ;   format("~n  \e[31mclash at color ~d\e[0m~n", [Clash])
    ),
    flush_output,
    sleep(0.8).

show(Line) :-
    string_chars(Line, Chars),
    maplist(color, Chars, Template),
    length(Template, Length),
    between(1, Length, Count),
    copy_term(Template, Barcode),
    length(Loop, Count),
    append(Loop, Printer, Printer),
    lay(Barcode, Printer, 0, Clash),
    frame(Count, Loop, Barcode, Clash),
    Clash == none,
    !,
    sleep(2.5).

barcodes('1', Lines, Lines).
barcodes('2', Lines, [Barcode]) :- atomic_list_concat(Lines, Barcode).

main :-
    current_prolog_flag(argv, [File, Part | Mode]),
    read_file_to_string(File, Text, []),
    split_string(Text, "\n", " \r", Lines),
    exclude(==(""), Lines, Pieces),
    barcodes(Part, Pieces, Barcodes),
    (   Mode == [show]
    ->  maplist(show, Barcodes)
    ;   maplist(instructions, Barcodes, Counts),
        sum_list(Counts, Total),
        format("~d~n", [Total])
    ).

% display.pl - ASCII board rendering for TESUGI

:- module(display, [
    print_board/0,
    print_board/1,
    print_position/0,
    print_groups/0,
    print_liberties/0,
    format_point/2
]).

:- use_module(board).
:- use_module(groups).

% Print the current board state
print_board :-
    board_size(Size),
    print_board(Size).

print_board(Size) :-
    nl,
    print_column_labels(Size),
    print_rows(Size, Size),
    print_column_labels(Size),
    nl.

% Print column labels (A B C ... T, skipping I)
print_column_labels(Size) :-
    write('   '),
    forall(
        between(1, Size, X),
        (column_label(X, Label), format(' ~w', [Label]))
    ),
    nl.

% Convert column number to letter (skipping I)
column_label(N, Label) :-
    N < 9,
    !,
    Code is N + 64,  % A=1, B=2, ...
    char_code(Label, Code).
column_label(N, Label) :-
    Code is N + 65,  % Skip I: J=9, K=10, ...
    char_code(Label, Code).

% Print all rows
print_rows(0, _) :- !.
print_rows(Y, Size) :-
    Y > 0,
    format('~|~t~d~2+ ', [Y]),
    print_row(1, Y, Size),
    format('~d~n', [Y]),
    Y1 is Y - 1,
    print_rows(Y1, Size).

% Print a single row
print_row(X, _, Size) :-
    X > Size,
    !.
print_row(X, Y, Size) :-
    point_char(X, Y, Size, Char),
    format(' ~w', [Char]),
    X1 is X + 1,
    print_row(X1, Y, Size).

% Get character for a point
point_char(X, Y, _, 'X') :-
    stone(black, X, Y),
    !.
point_char(X, Y, _, 'O') :-
    stone(white, X, Y),
    !.
point_char(X, Y, Size, '+') :-
    is_star_point(X, Y, Size),
    !.
point_char(_, _, _, '.').

% Star points (hoshi) for different board sizes
is_star_point(X, Y, 19) :-
    member(X, [4, 10, 16]),
    member(Y, [4, 10, 16]).
is_star_point(X, Y, 13) :-
    member(X, [4, 7, 10]),
    member(Y, [4, 7, 10]).
is_star_point(X, Y, 9) :-
    member(X, [3, 5, 7]),
    member(Y, [3, 5, 7]).

% Print position with additional info
print_position :-
    print_board,
    (current_player(Player) ->
        format('To play: ~w~n', [Player])
    ;
        true
    ),
    (ko_point(KX, KY) ->
        format('Ko at: ~w~n', [(KX, KY)])
    ;
        true
    ),
    (captured_count(black, BC), BC > 0 ->
        format('Black captured: ~w~n', [BC])
    ;
        true
    ),
    (captured_count(white, WC), WC > 0 ->
        format('White captured: ~w~n', [WC])
    ;
        true
    ).

% Print all groups with their liberties
print_groups :-
    all_groups(Groups),
    forall(
        member(group(Color, Stones), Groups),
        (
            liberties(Stones, Libs),
            length(Libs, LibCount),
            format('~w group at ~w: ~w liberties~n', [Color, Stones, LibCount])
        )
    ).

% Print liberties for all groups
print_liberties :-
    all_groups(Groups),
    forall(
        member(group(Color, Stones), Groups),
        (
            liberties(Stones, Libs),
            Stones = [(X, Y) | _],
            format('~w group at (~w,~w): liberties = ~w~n', [Color, X, Y, Libs])
        )
    ).

% Format a point for display
format_point((X, Y), Str) :-
    column_label(X, Col),
    format(atom(Str), '~w~w', [Col, Y]).

% board.pl - Board representation for TESUGI
% Handles 19x19 (or 9x9/13x13) board state

:- module(board, [
    init_board/0,
    init_board/1,
    clear_board/0,
    board_size/1,
    set_board_size/1,
    stone/3,
    empty/2,
    place_stone/3,
    remove_stone/2,
    is_on_board/2,
    adjacent/4,
    adjacent_points/3,
    opponent/2
]).

:- dynamic stone/3.       % stone(Color, X, Y)
:- dynamic empty/2.       % empty(X, Y)
:- dynamic board_size/1.  % board_size(Size)

% Color opponent relationship
opponent(black, white).
opponent(white, black).

% Initialize empty board with default size 19
init_board :-
    init_board(19).

% Initialize empty board with given size
init_board(Size) :-
    clear_board,
    assertz(board_size(Size)),
    forall(
        (between(1, Size, X), between(1, Size, Y)),
        assertz(empty(X, Y))
    ).

% Clear all board state
clear_board :-
    retractall(stone(_, _, _)),
    retractall(empty(_, _)),
    retractall(board_size(_)).

% Set board size (clears and reinitializes)
set_board_size(Size) :-
    init_board(Size).

% Check if coordinates are on the board
is_on_board(X, Y) :-
    board_size(Size),
    X >= 1, X =< Size,
    Y >= 1, Y =< Size.

% Place a stone on the board
place_stone(Color, X, Y) :-
    is_on_board(X, Y),
    (empty(X, Y) -> retract(empty(X, Y)) ; true),
    retractall(stone(_, X, Y)),
    assertz(stone(Color, X, Y)).

% Remove a stone from the board
remove_stone(X, Y) :-
    retractall(stone(_, X, Y)),
    (empty(X, Y) -> true ; assertz(empty(X, Y))).

% Adjacent point relationships (orthogonal only)
adjacent(X, Y, AX, AY) :-
    AX is X + 1, AY = Y.
adjacent(X, Y, AX, AY) :-
    AX is X - 1, AY = Y.
adjacent(X, Y, AX, AY) :-
    AX = X, AY is Y + 1.
adjacent(X, Y, AX, AY) :-
    AX = X, AY is Y - 1.

% Get all adjacent points that are on the board
adjacent_points(X, Y, Points) :-
    findall(
        (AX, AY),
        (adjacent(X, Y, AX, AY), is_on_board(AX, AY)),
        Points
    ).

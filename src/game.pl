% game.pl - Move making with capture and ko rules for TESUGI

:- module(game, [
    make_move/3,
    legal_move/3,
    capture_stones/2,
    check_captures/4,
    current_player/1,
    set_current_player/1
]).

:- use_module(board).
:- use_module(groups).

:- dynamic current_player/1.
:- dynamic consecutive_passes/1.
:- dynamic captured_count/2.  % captured_count(Color, Count)
:- dynamic ko_point/2.  % ko_point(X, Y) - point that cannot be played due to ko rule

% Initialize game state
:- assertz(current_player(black)).
:- assertz(consecutive_passes(0)).
:- assertz(captured_count(black, 0)).
:- assertz(captured_count(white, 0)).

% Set current player
set_current_player(Color) :-
    retractall(current_player(_)),
    assertz(current_player(Color)).

% Check if a move is legal
legal_move(Color, X, Y) :-
    is_on_board(X, Y),
    empty(X, Y),
    \+ ko_violation(X, Y),
    \+ suicide_move(Color, X, Y).

% Check for ko violation
ko_violation(X, Y) :-
    ko_point(X, Y).

% Check if move is suicide (illegal unless it captures)
suicide_move(Color, X, Y) :-
    %  Temporarily place stone
    place_stone(Color, X, Y),
    % Check if it would have zero liberties
    group_at(X, Y, Color, Group),
    liberty_count(Group, 0),
    % Check if it captures anything
    opponent(Color, Opponent),
    \+ would_capture(X, Y, Opponent),
    % Remove the temporary stone
    remove_stone(X, Y),
    assertz(empty(X, Y)).

% Check if placing at (X,Y) would capture opponent stones
would_capture(X, Y, Opponent) :-
    adjacent_points(X, Y, Adjacent),
    member((AX, AY), Adjacent),
    stone(Opponent, AX, AY),
    group_at(AX, AY, Opponent, Group),
    liberty_count(Group, 0).

% Make a move (place stone and handle captures)
make_move(Color, X, Y) :-
    legal_move(Color, X, Y),
    !,
    place_stone(Color, X, Y),
    opponent(Color, Opponent),
    check_captures(X, Y, Opponent, CapturedStones),
    update_ko(X, Y, Color, CapturedStones),
    retractall(consecutive_passes(_)),
    assertz(consecutive_passes(0)),
    switch_player.

make_move(Color, X, Y) :-
    format("Illegal move: ~w at (~w, ~w)~n", [Color, X, Y]),
    fail.

% Check and perform captures after a move
check_captures(X, Y, Opponent, CapturedStones) :-
    adjacent_points(X, Y, Adjacent),
    findall(
        Group,
        (
            member((AX, AY), Adjacent),
            stone(Opponent, AX, AY),
            group_at(AX, AY, Opponent, Group),
            is_captured(Group)
        ),
        CapturedGroups
    ),
    flatten(CapturedGroups, AllCaptured),
    list_to_set(AllCaptured, UniqueCaptured),
    capture_stones(UniqueCaptured, Opponent),
    CapturedStones = UniqueCaptured.

% Remove captured stones from the board
capture_stones([], _) :- !.
capture_stones(Stones, Color) :-
    length(Stones, NumCaptured),
    update_capture_count(Color, NumCaptured),
    forall(
        member((X, Y), Stones),
        remove_stone(X, Y)
    ).

% Update capture count
update_capture_count(Color, NumCaptured) :-
    captured_count(Color, Current),
    retract(captured_count(Color, Current)),
    New is Current + NumCaptured,
    assertz(captured_count(Color, New)).

% Update ko point after a capture
% Ko occurs when: exactly one stone captured, and the capturing stone would be
% immediately recapturable
update_ko(X, Y, _Color, CapturedStones) :-
    retractall(ko_point(_, _)),
    % Check if exactly one stone was captured
    (CapturedStones = [(KoX, KoY)] ->
        % Check if the capturing stone at (X,Y) has only one liberty
        group_at(X, Y, _, Group),
        liberty_count(Group, 1),
        % Mark the captured point as ko
        assertz(ko_point(KoX, KoY))
    ;
        true  % No ko situation
    ).

% Switch to the other player
switch_player :-
    current_player(Color),
    opponent(Color, NextColor),
    set_current_player(NextColor).

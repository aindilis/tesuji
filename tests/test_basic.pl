% test_basic.pl - Basic tests for TESUGI

:- use_module('../src/tesuji').
:- use_module('../src/board').
:- use_module('../src/groups').
:- use_module('../src/concepts').
:- use_module('../src/display').

% Test board initialization
test_init :-
    writeln('Testing board initialization...'),
    init_board(9),
    board_size(9),
    empty(1, 1),
    empty(9, 9),
    writeln('  PASS: Board initialized correctly').

% Test stone placement
test_placement :-
    writeln('Testing stone placement...'),
    init_board(9),
    place_stone(black, 5, 5),
    stone(black, 5, 5),
    \+ empty(5, 5),
    writeln('  PASS: Stone placement works').

% Test group detection
test_groups :-
    writeln('Testing group detection...'),
    init_board(9),
    place_stone(black, 5, 5),
    place_stone(black, 5, 6),
    place_stone(black, 6, 5),
    group_at(5, 5, black, Group),
    length(Group, 3),
    writeln('  PASS: Group detection works').

% Test liberty counting
test_liberties :-
    writeln('Testing liberty counting...'),
    init_board(9),
    place_stone(black, 5, 5),
    group_at(5, 5, black, Group),
    liberty_count(Group, 4),
    writeln('  PASS: Single stone has 4 liberties'),
    
    place_stone(white, 5, 6),
    group_at(5, 5, black, Group2),
    liberty_count(Group2, 3),
    writeln('  PASS: Liberty reduced to 3 after adjacent opponent stone').

% Test atari detection
test_atari :-
    writeln('Testing atari detection...'),
    init_board(9),
    place_stone(black, 1, 1),  % Corner stone
    place_stone(white, 2, 1),
    atari(black, _, _),
    writeln('  PASS: Atari detected for corner stone').

% Test cutting point detection
test_cutting_point :-
    writeln('Testing cutting point detection...'),
    init_board(9),
    place_stone(black, 3, 3),
    place_stone(black, 5, 3),
    % Point (4,3) should be a cutting point
    cutting_point(black, (4, 3)),
    writeln('  PASS: Cutting point detected').

% Test eye detection
test_eye :-
    writeln('Testing eye detection...'),
    init_board(9),
    % Create a simple eye shape
    place_stone(black, 2, 2),
    place_stone(black, 3, 2),
    place_stone(black, 4, 2),
    place_stone(black, 2, 3),
    place_stone(black, 4, 3),
    place_stone(black, 2, 4),
    place_stone(black, 3, 4),
    place_stone(black, 4, 4),
    % (3,3) should be an eye
    eye(black, (3, 3)),
    writeln('  PASS: Eye detected').

% Test display
test_display :-
    writeln('Testing display...'),
    init_board(9),
    place_stone(black, 5, 5),
    place_stone(white, 4, 5),
    place_stone(black, 3, 3),
    print_board,
    writeln('  PASS: Board displayed').

% Run all tests
run_tests :-
    writeln(''),
    writeln('=== TESUGI Test Suite ==='),
    writeln(''),
    test_init,
    test_placement,
    test_groups,
    test_liberties,
    test_atari,
    test_cutting_point,
    test_eye,
    test_display,
    writeln(''),
    writeln('=== All tests passed! ==='),
    writeln('').

% Auto-run tests when loaded
:- initialization(run_tests).

% tesuji.pl - Top-level loader for TESUGI
% Theorem-Encoded Strategic Understanding via Judicious Inference

:- module(tesuji, [
    tesuji_version/1,
    tesuji_help/0,
    
    % Re-export main interfaces
    init_board/0,
    init_board/1,
    print_board/0,
    print_position/0,
    
    make_move/3,
    place_stone/3,
    remove_stone/2,
    
    load_sgf/1,
    load_sgf/2,
    
    analyze_position/0,
    analyze_position/1,
    analyze_position/2,
    find_concepts/1,
    
    % Group operations
    group_at/4,
    liberties/2,
    liberty_count/2,
    in_atari/1,
    all_groups/1,
    
    % Concepts
    atari/3,
    cutting_point/3,
    eye/3,
    false_eye/3,
    connection_point/3,
    find_all_ataris/1,
    tigers_mouth/4,
    sente_move/3,
    gote_move/3,
    ladder/4,
    bamboo_joint/5,
    empty_triangle/5,
    table_shape/5,
    
    
    % Display
    print_groups/0,
    print_liberties/0,
    
    % Coordinate format
    set_coord_format/1,
    coord_format/1
]).

:- use_module(board).
:- use_module(groups).
:- use_module(concepts).
:- use_module(game).
:- use_module(sgf).
:- use_module(display).
:- use_module(analysis).
:- use_module(util).

% Coordinate display format: numeric (default) or algebraic (e.g., D4)
:- dynamic coord_format/1.
:- assertz(coord_format(numeric)).

% Set coordinate display format
set_coord_format(Format) :-
    member(Format, [numeric, algebraic]),
    retractall(coord_format(_)),
    assertz(coord_format(Format)).
set_coord_format(Format) :-
    \+ member(Format, [numeric, algebraic]),
    format('Error: Format must be numeric or algebraic, got: ~w~n', [Format]),
    fail.

tesuji_version('0.1.0').

tesuji_help :-
    nl,
    writeln('=== TESUGI ==='),
    writeln('Theorem-Encoded Strategic Understanding via Judicious Inference'),
    nl,
    writeln('Quick Start:'),
    writeln('  init_board.           % Initialize empty 19x19 board'),
    writeln('  init_board(9).        % Initialize 9x9 board'),
    writeln('  print_board.          % Display the board'),
    nl,
    writeln('Playing moves:'),
    writeln('  make_move(black, 4, 4).   % Play black at D4'),
    writeln('  place_stone(white, 3, 3). % Place white at C3 (no captures)'),
    nl,
    writeln('Loading SGF:'),
    writeln('  load_sgf(\'game.sgf\').      % Load SGF to final position'),
    writeln('  load_sgf(\'game.sgf\', 50).  % Load SGF to move 50'),
    nl,
    writeln('Analysis:'),
    writeln('  analyze_position.          % Analyze current position'),
    writeln('  find_concepts(C).          % Find all tactical concepts'),
    writeln('  print_groups.              % Show all groups and liberties'),
    nl,
    writeln('Display options:'),
    writeln('  set_coord_format(numeric).    % Use (4,16) format (default)'),
    writeln('  set_coord_format(algebraic).  % Use D16 format'),
    nl,
    writeln('Concepts recognized:'),
    writeln('  atari, double_atari, cutting_point, eye, false_eye,'),
    writeln('  tigers_mouth, bamboo_joint, ladder, net, snapback, sente'),
    nl.

% Initialization message
:- initialization((
    tesuji_version(V),
    format('TESUGI v~w loaded.~n', [V]),
    writeln('Type tesuji_help. for usage information.')
)).

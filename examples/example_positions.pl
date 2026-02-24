% example_positions.pl - Example positions for TESUJI demonstration

:- use_module('../src/tesuji').
:- use_module('../src/board').
:- use_module('../src/display').
:- use_module('../src/analysis').

% Example 1: Simple atari situation
example_atari :-
    writeln('=== Example: Atari ==='),
    init_board(9),
    place_stone(black, 5, 5),
    place_stone(white, 5, 6),
    place_stone(white, 5, 4),
    place_stone(white, 4, 5),
    % Black stone at (5,5) is in atari - only liberty at (6,5)
    analyze_position.

% Example 2: Ladder setup
example_ladder :-
    writeln('=== Example: Ladder ==='),
    init_board(9),
    % Black stone being chased
    place_stone(black, 3, 3),
    % White stones forming ladder
    place_stone(white, 2, 3),
    place_stone(white, 3, 2),
    place_stone(white, 4, 3),
    % Black in atari, potential ladder
    analyze_position.

% Example 3: Cutting point
example_cutting_point :-
    writeln('=== Example: Cutting Point ==='),
    init_board(9),
    % Two black groups that can be cut
    place_stone(black, 3, 5),
    place_stone(black, 3, 6),
    place_stone(black, 5, 5),
    place_stone(black, 5, 6),
    % (4,5) and (4,6) are cutting points
    analyze_position.

% Example 4: Eye shape
example_eye :-
    writeln('=== Example: Eye Shape ==='),
    init_board(9),
    % Create a group with an eye
    place_stone(black, 2, 2),
    place_stone(black, 3, 2),
    place_stone(black, 4, 2),
    place_stone(black, 5, 2),
    place_stone(black, 2, 3),
    place_stone(black, 5, 3),
    place_stone(black, 2, 4),
    place_stone(black, 3, 4),
    place_stone(black, 4, 4),
    place_stone(black, 5, 4),
    % Eyes at (3,3) and (4,3)
    analyze_position.

% Example 5: Tiger's mouth
example_tigers_mouth :-
    writeln('=== Example: Tiger\'s Mouth ==='),
    init_board(9),
    place_stone(black, 5, 5),
    place_stone(black, 6, 5),
    place_stone(black, 5, 6),
    % Tiger's mouth threatens (6,6)
    analyze_position.

% Example 6: Double atari
example_double_atari :-
    writeln('=== Example: Double Atari ==='),
    init_board(9),
    % Two white groups each with 2 liberties
    place_stone(white, 3, 3),
    place_stone(black, 2, 3),
    place_stone(black, 3, 2),
    
    place_stone(white, 5, 3),
    place_stone(black, 6, 3),
    place_stone(black, 5, 2),
    
    % Black can play at (4,3) for double atari
    analyze_position.

% Example 7: Bamboo joint
example_bamboo_joint :-
    writeln('=== Example: Bamboo Joint ==='),
    init_board(9),
    place_stone(black, 4, 4),
    place_stone(black, 5, 5),
    % Diagonal stones form bamboo joint - solidly connected
    analyze_position.

% Run all examples
run_examples :-
    example_atari, nl,
    example_ladder, nl,
    example_cutting_point, nl,
    example_eye, nl,
    example_tigers_mouth, nl,
    example_double_atari, nl,
    example_bamboo_joint.

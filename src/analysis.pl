% analysis.pl - Main analysis interface for TESUGI

:- module(analysis, [
    analyze_position/0,
    analyze_position/1,
    analyze_position/2,
    analyze_sgf/1,
    analyze_sgf/2,
    find_concepts/1,
    explain_concept/2,
    position_summary/1
]).

:- use_module(board).
:- use_module(groups).
:- use_module(concepts).
:- use_module(display).
:- use_module(sgf).

% Analyze the current position
analyze_position :-
    nl,
    writeln('=== TESUGI Position Analysis ==='),
    nl,
    print_board,
    nl,
    find_concepts(Concepts),
    print_concepts(Concepts),
    nl.

% Analyze position from SGF file
analyze_position(Filename) :-
    analyze_position(Filename, end).

% Analyze position from SGF file at specific move
analyze_position(Filename, MoveNum) :-
    load_sgf(Filename, MoveNum),
    analyze_position.

% Alias for analyze_position with SGF
analyze_sgf(Filename) :-
    analyze_position(Filename).

analyze_sgf(Filename, MoveNum) :-
    analyze_position(Filename, MoveNum).

% Find all concepts present in the current position
find_concepts(Concepts) :-
    findall(Concept, find_concept(Concept), ConceptList),
    list_to_set(ConceptList, Concepts).

% Individual concept finders
find_concept(atari(Color, Group, Liberty)) :-
    atari(Color, Group, Liberty).

find_concept(double_atari(Color, Move, G1, G2)) :-
    double_atari(Color, Move, G1, G2).

find_concept(cutting_point(Color, Point, Reason)) :-
    cutting_point(Color, Point, Reason).

find_concept(eye(Color, Point, Type)) :-
    eye(Color, Point, Type).

find_concept(false_eye(Color, Point, Reason)) :-
    false_eye(Color, Point, Reason).

find_concept(tigers_mouth(X, Y, Color, Open)) :-
    tigers_mouth(X, Y, Color, Open).

find_concept(bamboo_joint(X1, Y1, X2, Y2, Color)) :-
    bamboo_joint(X1, Y1, X2, Y2, Color).

find_concept(ladder(Color, Group, Dir, Escape)) :-
    ladder(Color, Group, Dir, Escape).

find_concept(net(Color, Group, NetPoint)) :-
    net(Color, Group, NetPoint).

find_concept(snapback(Color, Group, Capture, Recapture)) :-
    snapback(Color, Group, Capture, Recapture).

find_concept(sente_move(Color, Move, Reason)) :-
    sente_move(Color, Move, Reason).

find_concept(connection_point(Color, Point, Reason)) :-
    connection_point(Color, Point, Reason).

find_concept(empty_triangle(X1, Y1, X2, Y2, Color)) :-
    concepts:empty_triangle(X1, Y1, X2, Y2, Color).

find_concept(table_shape(X1, Y1, X2, Y2, Color)) :-
    concepts:table_shape(X1, Y1, X2, Y2, Color).

find_concept(throw_in(Color, Point, Group, Purpose)) :-
    throw_in(Color, Point, Group, Purpose).

find_concept(peep(Color, Point, G1, G2)) :-
    peep(Color, Point, G1, G2).

find_concept(ko_threat(Color, Move, Value)) :-
    ko_point(_, _),  % Only look for ko threats if there's an active ko
    ko_threat(Color, Move, Value).

% Print found concepts
print_concepts([]) :-
    writeln('No tactical concepts found.').
print_concepts(Concepts) :-
    Concepts \= [],
    writeln('Found concepts:'),
    forall(
        member(C, Concepts),
        (write('  - '), print_concept(C), nl)
    ).

% Pretty print individual concepts
print_concept(atari(Color, Group, Liberty)) :-
    Group = [(X, Y) | _],
    format_coord(X, Y, CoordStr),
    format_coord_point(Liberty, LibertyStr),
    format('ATARI: ~w group at ~w with liberty at ~w', [Color, CoordStr, LibertyStr]).

print_concept(double_atari(Color, Move, _, _)) :-
    format_coord_point(Move, MoveStr),
    format('DOUBLE ATARI: ~w can play at ~w', [Color, MoveStr]).

print_concept(cutting_point(Color, Point, _Reason)) :-
    format_coord_point(Point, PointStr),
    format('CUTTING POINT: ~w vulnerable at ~w', [Color, PointStr]).

print_concept(eye(Color, Point, _Type)) :-
    format_coord_point(Point, PointStr),
    format('EYE: ~w has potential eye at ~w', [Color, PointStr]).

print_concept(false_eye(Color, Point, _Reason)) :-
    format_coord_point(Point, PointStr),
    format('FALSE EYE: ~w eye at ~w is false', [Color, PointStr]).

print_concept(tigers_mouth(X, Y, Color, Open)) :-
    format_coord(X, Y, CoordStr),
    format_coord_point(Open, OpenStr),
    format('TIGER\'S MOUTH: ~w at ~w threatens ~w', [Color, CoordStr, OpenStr]).

print_concept(bamboo_joint(X1, Y1, X2, Y2, Color)) :-
    format_coord(X1, Y1, Coord1Str),
    format_coord(X2, Y2, Coord2Str),
    format('BAMBOO JOINT: ~w stones at ~w and ~w', [Color, Coord1Str, Coord2Str]).

print_concept(ladder(Color, Group, Dir, _)) :-
    Group = [(X, Y) | _],
    format_coord(X, Y, CoordStr),
    format('LADDER: ~w group at ~w in ~w ladder', [Color, CoordStr, Dir]).

print_concept(net(Color, Group, NetPoint)) :-
    Group = [(X, Y) | _],
    format_coord(X, Y, CoordStr),
    format_coord_point(NetPoint, NetStr),
    format('NET: ~w group at ~w caught by net at ~w', [Color, CoordStr, NetStr]).

print_concept(snapback(Color, Group, Capture, _)) :-
    Group = [(X, Y) | _],
    format_coord(X, Y, CoordStr),
    format_coord_point(Capture, CaptureStr),
    format('SNAPBACK: ~w group at ~w - capturing at ~w leads to snapback', [Color, CoordStr, CaptureStr]).

print_concept(sente_move(Color, Move, Reason)) :-
    format_coord_point(Move, MoveStr),
    format('SENTE: ~w move at ~w (~w)', [Color, MoveStr, Reason]).

print_concept(connection_point(Color, Point, _Reason)) :-
    format_coord_point(Point, PointStr),
    format('CONNECTION: ~w can connect groups at ~w', [Color, PointStr]).

print_concept(empty_triangle(X1, Y1, X2, Y2, Color)) :-
    format_coord(X1, Y1, Coord1Str),
    format_coord(X2, Y2, Coord2Str),
    format('EMPTY TRIANGLE (bad shape): ~w at ~w-~w', [Color, Coord1Str, Coord2Str]).

print_concept(table_shape(X1, Y1, X2, Y2, Color)) :-
    format_coord(X1, Y1, Coord1Str),
    format_coord(X2, Y2, Coord2Str),
    format('TABLE SHAPE: ~w at ~w-~w', [Color, Coord1Str, Coord2Str]).

print_concept(throw_in(Color, Point, _Group, Purpose)) :-
    format_coord_point(Point, PointStr),
    format('THROW-IN: ~w sacrifice at ~w (~w)', [Color, PointStr, Purpose]).

print_concept(peep(Color, Point, _G1, _G2)) :-
    format_coord_point(Point, PointStr),
    format('PEEP: ~w threatens cut at ~w', [Color, PointStr]).

print_concept(ko_threat(Color, Move, Value)) :-
    format_coord_point(Move, MoveStr),
    format('KO THREAT (~w): ~w at ~w', [Value, Color, MoveStr]).

print_concept(Other) :-
    format('~w', [Other]).

% Explain a concept
explain_concept(atari, Explanation) :-
    Explanation = 'Atari: A group with only one liberty. The opponent can capture it on the next move.'.

explain_concept(double_atari, Explanation) :-
    Explanation = 'Double Atari: A move that puts two enemy groups in atari simultaneously. Usually captures at least one.'.

explain_concept(cutting_point, Explanation) :-
    Explanation = 'Cutting Point: A point where the opponent can play to separate your groups.'.

explain_concept(eye, Explanation) :-
    Explanation = 'Eye: An empty point surrounded by stones of one color. Two eyes make a group alive.'.

explain_concept(false_eye, Explanation) :-
    Explanation = 'False Eye: A point that looks like an eye but can be filled due to diagonal weaknesses.'.

explain_concept(tigers_mouth, Explanation) :-
    Explanation = 'Tiger\'s Mouth: A three-stone shape that threatens to capture a stone played in the mouth.'.

explain_concept(ladder, Explanation) :-
    Explanation = 'Ladder (Shicho): A capturing sequence where the attacker chases a group diagonally across the board.'.

explain_concept(net, Explanation) :-
    Explanation = 'Net (Geta): A capturing technique where a group cannot escape even with multiple moves.'.

explain_concept(snapback, Explanation) :-
    Explanation = 'Snapback: A situation where capturing a stone allows immediate recapture of a larger group.'.

explain_concept(sente, Explanation) :-
    Explanation = 'Sente: A move that demands a response. Having sente means controlling the initiative.'.

explain_concept(connection_point, Explanation) :-
    Explanation = 'Connection Point: A point where playing connects two or more separate groups.'.

explain_concept(empty_triangle, Explanation) :-
    Explanation = 'Empty Triangle: A bad shape where three stones form a triangle with an empty center. Inefficient.'.

explain_concept(table_shape, Explanation) :-
    Explanation = 'Table Shape: Four stones forming a square. Generally solid but can be heavy.'.

explain_concept(throw_in, Explanation) :-
    Explanation = 'Throw-in: Sacrificing a stone inside opponent territory to reduce their liberties or eye space.'.

explain_concept(peep, Explanation) :-
    Explanation = 'Peep: A move that threatens to cut a connection, usually forcing a defensive response.'.

explain_concept(ko_threat, Explanation) :-
    Explanation = 'Ko Threat: A move significant enough that opponent must respond, allowing you to retake the ko.'.

% Generate a position summary for LLM consumption
position_summary(Summary) :-
    find_concepts(Concepts),
    all_groups(black, BlackGroups),
    all_groups(white, WhiteGroups),
    length(BlackGroups, NumBlackGroups),
    length(WhiteGroups, NumWhiteGroups),
    count_stones(black, BlackStones),
    count_stones(white, WhiteStones),
    format(
        atom(Summary),
        'Position: ~w black stones in ~w groups, ~w white stones in ~w groups. Concepts: ~w',
        [BlackStones, NumBlackGroups, WhiteStones, NumWhiteGroups, Concepts]
    ).

% Helper to count stones
count_stones(Color, Count) :-
    findall((X, Y), stone(Color, X, Y), Stones),
    length(Stones, Count).

% Helper to format coordinates based on current format setting
format_coord(X, Y, Formatted) :-
    (tesuji:coord_format(algebraic) ->
        coord_to_algebraic(X, Y, Formatted)
    ;
        format(atom(Formatted), '(~w,~w)', [X, Y])
    ).

% Helper to format a point (X, Y)
format_coord_point((X, Y), Formatted) :-
    format_coord(X, Y, Formatted).

% Convert numeric coordinates to algebraic notation (e.g., D4)
coord_to_algebraic(X, Y, Algebraic) :-
    X >= 1, X =< 19,
    Y >= 1, Y =< 19,
    % Convert X to letter (A-T, skipping I)
    (X < 9 ->
        CharCode is 64 + X  % A-H
    ;
        CharCode is 65 + X  % J-T (skipping I)
    ),
    char_code(Letter, CharCode),
    format(atom(Algebraic), '~w~w', [Letter, Y]).

% concepts.pl - Tactical concept recognition for TESUGI
% Identifies Go positional concepts: atari, ladder, net, cutting points, etc.

:- module(concepts, [
    % Primitive concepts
    atari/3,
    double_atari/4,
    capture_threat/3,
    cutting_point/3,
    connection_point/3,
    
    % Eye-related
    eye/3,
    false_eye/3,
    
    % Shape concepts
    tigers_mouth/4,
    bamboo_joint/5,
    empty_triangle/5,
    table_shape/5,
    
    % Tactical concepts
    ladder/4,
    ladder_works/4,
    net/3,
    snapback/4,
    throw_in/4,
    peep/4,
    
    % Ko
    ko_point/2,
    ko_threat/3,
    
    % Strategic concepts
    sente_move/3,
    gote_move/3,
    influence_point/3,
    territory_point/3,
    
    % Analysis
    find_all_ataris/1,
    find_cutting_points/2,
    find_connection_points/2
]).

:- use_module(board).
:- use_module(groups).

% ============================================================
% PRIMITIVE CONCEPTS
% ============================================================

% atari(Color, Group, Liberty) - Group of Color is in atari with single Liberty
atari(Color, Group, Liberty) :-
    all_groups(Color, Groups),
    member(Group, Groups),
    atari_liberty(Group, Liberty).

% double_atari(Color, Move, Group1, Group2) - Move puts two groups in atari
double_atari(Color, (MX, MY), Group1, Group2) :-
    opponent(Color, Opponent),
    empty(MX, MY),
    % Find two different opponent groups that would be in atari after this move
    all_groups(Opponent, Groups),
    member(Group1, Groups),
    member(Group2, Groups),
    Group1 \= Group2,
    liberties(Group1, Libs1),
    liberties(Group2, Libs2),
    member((MX, MY), Libs1),
    member((MX, MY), Libs2),
    length(Libs1, 2),
    length(Libs2, 2).

% capture_threat(Color, Group, Liberty) - Playing at Liberty captures Group
capture_threat(Color, Group, Liberty) :-
    opponent(Color, Opponent),
    atari(Opponent, Group, Liberty).

% cutting_point(Color, Point, Reason) - Empty point that if played by opponent cuts Color's groups
cutting_point(Color, Point, Reason) :-
    Point = (X, Y),
    empty(X, Y),
    adjacent_points(X, Y, Adj),
    % Find at least two different groups of Color adjacent to this point
    findall(
        Group,
        (
            member((AX, AY), Adj),
            stone(Color, AX, AY),
            group_at(AX, AY, Color, Group)
        ),
        Groups
    ),
    list_to_set(Groups, UniqueGroups),
    length(UniqueGroups, NumGroups),
    NumGroups >= 2,
    Reason = cuts_groups.

% connection_point(Color, Point, Reason) - Empty point that connects two or more groups of Color
connection_point(Color, Point, Reason) :-
    Point = (X, Y),
    cutting_point(Color, Point, _),
    % Verify it's actually a connection point (not just adjacent to multiple groups)
    adjacent_points(X, Y, Adj),
    findall(
        Group,
        (
            member((AX, AY), Adj),
            stone(Color, AX, AY),
            group_at(AX, AY, Color, Group)
        ),
        Groups
    ),
    list_to_set(Groups, UniqueGroups),
    length(UniqueGroups, NumGroups),
    NumGroups >= 2,
    Reason = connects_groups.

% ============================================================
% EYE-RELATED CONCEPTS
% ============================================================

% eye(Color, Point, Type) - Point is surrounded by Color's stones (potential eye)
eye(Color, Point, Type) :-
    Point = (X, Y),
    empty(X, Y),
    % All adjacent points must be Color's stones or edge
    adjacent_points(X, Y, Adj),
    forall(
        member((AX, AY), Adj),
        (stone(Color, AX, AY) ; \+ is_on_board(AX, AY))
    ),
    % Check diagonal points for eye type
    diagonal_points(X, Y, Diags),
    findall(
        1,
        (member((DX, DY), Diags), stone(Color, DX, DY)),
        ColorDiags
    ),
    length(ColorDiags, NumColorDiags),
    length(Diags, TotalDiags),
    (NumColorDiags =:= TotalDiags ->
        Type = true_eye
    ; NumColorDiags >= TotalDiags - 1 ->
        Type = likely_eye
    ;
        Type = potential_eye
    ).

% false_eye(Color, Point, Reason) - Looks like an eye but diagonal weakness makes it false
false_eye(Color, Point, Reason) :-
    eye(Color, Point, potential_eye),
    Point = (X, Y),
    diagonal_points(X, Y, Diags),
    opponent(Color, Opponent),
    % Count opponent stones on diagonals
    findall(
        1,
        (member((DX, DY), Diags), stone(Opponent, DX, DY)),
        OpponentDiags
    ),
    length(OpponentDiags, NumOpponent),
    NumOpponent >= 2,
    Reason = diagonal_weakness.

% ============================================================
% SHAPE CONCEPTS
% ============================================================

% tigers_mouth(X, Y, Color, OpenPoint) - Tiger's mouth shape at (X,Y)
% Three stones forming an L with one open point
tigers_mouth(X, Y, Color, (OX, OY)) :-
    stone(Color, X, Y),
    adjacent_points(X, Y, Adj),
    member((X1, Y1), Adj),
    member((X2, Y2), Adj),
    (X1, Y1) \= (X2, Y2),
    stone(Color, X1, Y1),
    stone(Color, X2, Y2),
    % X1,Y1 and X2,Y2 should be perpendicular from X,Y
    abs(X1 - X2) =:= 1,
    abs(Y1 - Y2) =:= 1,
    % The open point completes the square
    OX is X1 + X2 - X,
    OY is Y1 + Y2 - Y,
    empty(OX, OY).

% bamboo_joint(X1, Y1, X2, Y2, Color) - Two stones connected by bamboo joint
bamboo_joint(X1, Y1, X2, Y2, Color) :-
    stone(Color, X1, Y1),
    stone(Color, X2, Y2),
    % Diagonal relationship
    abs(X1 - X2) =:= 1,
    abs(Y1 - Y2) =:= 1,
    % Both connecting points are empty
    MX1 is X1, MY1 is Y2,
    MX2 is X2, MY2 is Y1,
    empty(MX1, MY1),
    empty(MX2, MY2).

% empty_triangle(X1, Y1, X2, Y2, Color) - Bad shape: three stones forming empty triangle
empty_triangle(X1, Y1, X2, Y2, Color) :-
    stone(Color, X1, Y1),
    stone(Color, X2, Y2),
    % Adjacent stones
    adjacent_points(X1, Y1, Adj1),
    member((X2, Y2), Adj1),
    % Find third stone that completes triangle
    adjacent_points(X1, Y1, Adj1All),
    adjacent_points(X2, Y2, Adj2All),
    member((X3, Y3), Adj1All),
    member((X3, Y3), Adj2All),
    stone(Color, X3, Y3),
    (X3, Y3) \= (X1, Y1),
    (X3, Y3) \= (X2, Y2),
    % The center point should be empty
    CX is (X1 + X2 + X3) // 3,
    CY is (Y1 + Y2 + Y3) // 3,
    empty(CX, CY).

% table_shape(X1, Y1, X2, Y2, Color) - Four stones in table/square shape
table_shape(X1, Y1, X2, Y2, Color) :-
    stone(Color, X1, Y1),
    stone(Color, X2, Y2),
    abs(X1 - X2) =:= 1,
    abs(Y1 - Y2) =:= 1,
    % Find other two corners
    X3 is X1, Y3 is Y2,
    X4 is X2, Y4 is Y1,
    stone(Color, X3, Y3),
    stone(Color, X4, Y4).

% ============================================================
% TACTICAL CONCEPTS
% ============================================================

% ladder(Color, Group, Direction, EscapePoint) - Group is in a ladder
% Direction is one of: ne, nw, se, sw
ladder(Color, Group, Direction, EscapePoint) :-
    atari(Color, Group, Liberty),
    Liberty = (_LX, _LY),
    % Determine ladder direction based on the shape
    ladder_direction(Group, Liberty, Direction),
    % Find where the ladder would end
    ladder_escape_point(Liberty, Direction, EscapePoint).

% Simplified ladder direction detection
ladder_direction(Group, Liberty, ne) :-
    Liberty = (LX, LY),
    member((SX, SY), Group),
    SX < LX, SY < LY.
ladder_direction(Group, Liberty, nw) :-
    Liberty = (LX, LY),
    member((SX, SY), Group),
    SX > LX, SY < LY.
ladder_direction(Group, Liberty, se) :-
    Liberty = (LX, LY),
    member((SX, SY), Group),
    SX < LX, SY > LY.
ladder_direction(Group, Liberty, sw) :-
    Liberty = (LX, LY),
    member((SX, SY), Group),
    SX > LX, SY > LY.

% Simplified escape point calculation
ladder_escape_point((X, Y), ne, (EX, EY)) :-
    board_size(Size),
    EX is min(Size, X + 10),
    EY is min(Size, Y + 10).
ladder_escape_point((X, Y), nw, (EX, EY)) :-
    board_size(Size),
    EX is max(1, X - 10),
    EY is min(Size, Y + 10).
ladder_escape_point((X, Y), se, (EX, EY)) :-
    board_size(Size),
    EX is min(Size, X + 10),
    EY is max(1, Y - 10).
ladder_escape_point((X, Y), sw, (EX, EY)) :-
    EX is max(1, X - 10),
    EY is max(1, Y - 10).

% ladder_works(Color, Group, Direction, Result) - Does the ladder capture?
% This is a simplified version - full ladder reading requires game tree search
ladder_works(Color, Group, Direction, Result) :-
    ladder(Color, Group, Direction, EscapePoint),
    EscapePoint = (EX, EY),
    % Check if escape point is on the board edge (ladder works)
    board_size(Size),
    ((EX =:= 1 ; EX =:= Size ; EY =:= 1 ; EY =:= Size) ->
        Result = works
    ;
        Result = unknown
    ).

% Helper: Get diagonal points from a position
diagonal_points(X, Y, Diagonals) :-
    DX1 is X - 1, DY1 is Y - 1,
    DX2 is X - 1, DY2 is Y + 1,
    DX3 is X + 1, DY3 is Y - 1,
    DX4 is X + 1, DY4 is Y + 1,
    findall(
        (DX, DY),
        (
            member((DX, DY), [(DX1, DY1), (DX2, DY2), (DX3, DY3), (DX4, DY4)]),
            is_on_board(DX, DY)
        ),
        Diagonals
    ).

% net(Color, Group, NetPoint) - Group can be captured by a net at NetPoint
% A net is when a group cannot escape even with multiple moves
net(Color, Group, NetPoint) :-
    atari(Color, Group, Liberty),
    Liberty = (LX, LY),
    % Check if playing at liberty doesn't give enough liberties to escape
    % This is simplified - full net detection requires reading
    adjacent_points(LX, LY, Adj),
    findall(
        (AX, AY),
        (member((AX, AY), Adj), empty(AX, AY), \+ member((AX, AY), Group)),
        EmptyAdj
    ),
    length(EmptyAdj, NumEmpty),
    NumEmpty =< 1,
    % The net point is one diagonal away
    diagonal_points(LX, LY, Diags),
    member(NetPoint, Diags),
    NetPoint = (NX, NY),
    is_on_board(NX, NY),
    empty(NX, NY).

% snapback(Color, Group, CapturePoint, RecaptureGroup) - Snapback situation
snapback(Color, Group, CapturePoint, RecaptureGroup) :-
    atari(Color, Group, CapturePoint),
    CapturePoint = (CX, CY),
    opponent(Color, Opponent),
    % After capturing, the capturing stone would be in atari
    adjacent_points(CX, CY, Adj),
    findall(
        (AX, AY),
        (member((AX, AY), Adj), stone(Opponent, AX, AY)),
        OpponentAdj
    ),
    % Check if opponent stones around capture point form a group that would capture back
    OpponentAdj = [(OX, OY) | _],
    group_at(OX, OY, Opponent, RecaptureGroup),
    liberties(RecaptureGroup, RecapLibs),
    length(RecapLibs, 2),
    member(CapturePoint, RecapLibs).

% throw_in(Color, Point, TargetGroup, Purpose) - Sacrifice stone to reduce liberties
throw_in(Color, Point, TargetGroup, Purpose) :-
    Point = (X, Y),
    empty(X, Y),
    opponent(Color, Opponent),
    % Find opponent group adjacent to this point
    adjacent_points(X, Y, Adj),
    member((AX, AY), Adj),
    stone(Opponent, AX, AY),
    group_at(AX, AY, Opponent, TargetGroup),
    liberties(TargetGroup, Libs),
    length(Libs, NumLibs),
    NumLibs >= 2,
    NumLibs =< 4,
    member(Point, Libs),
    % Playing here would be captured but reduces opponent liberties
    Purpose = reduce_liberties.

% peep(Color, Point, Group1, Group2) - Threatens to cut connection
peep(Color, Point, Group1, Group2) :-
    Point = (X, Y),
    empty(X, Y),
    opponent(Color, Opponent),
    % Find two opponent groups that would be cut
    adjacent_points(X, Y, Adj),
    findall(
        Group,
        (
            member((AX, AY), Adj),
            stone(Opponent, AX, AY),
            group_at(AX, AY, Opponent, Group)
        ),
        Groups
    ),
    list_to_set(Groups, UniqueGroups),
    UniqueGroups = [Group1, Group2 | _],
    Group1 \= Group2.

% ============================================================
% KO
% ============================================================

:- dynamic ko_point/2.  % ko_point(X, Y) - current ko point (illegal to play)

% ko_threat(Color, Move, Value) - Move that threatens enough to ignore ko
ko_threat(Color, Move, Value) :-
    Move = (X, Y),
    empty(X, Y),
    % A ko threat must be sente and significant
    sente_move(Color, Move, Reason),
    (Reason = creates_atari ->
        Value = high
    ; Reason = threatens_capture ->
        Value = medium
    ;
        Value = low
    ).

% influence_point(Color, Point, Strength) - Point that radiates influence
influence_point(Color, Point, Strength) :-
    Point = (X, Y),
    empty(X, Y),
    % Count nearby stones of this color
    findall(
        1,
        (
            between(-3, 3, DX),
            between(-3, 3, DY),
            \+ (DX =:= 0, DY =:= 0),
            NX is X + DX,
            NY is Y + DY,
            is_on_board(NX, NY),
            stone(Color, NX, NY)
        ),
        Nearby
    ),
    length(Nearby, Count),
    (Count >= 6 ->
        Strength = strong
    ; Count >= 3 ->
        Strength = medium
    ; Count >= 1 ->
        Strength = weak
    ;
        fail
    ).

% territory_point(Color, Point, Security) - Point likely to become territory
territory_point(Color, Point, Security) :-
    Point = (X, Y),
    empty(X, Y),
    % All nearby points should be controlled by Color
    findall(
        1,
        (
            between(-2, 2, DX),
            between(-2, 2, DY),
            \+ (DX =:= 0, DY =:= 0),
            NX is X + DX,
            NY is Y + DY,
            is_on_board(NX, NY),
            (stone(Color, NX, NY) ; empty(NX, NY))
        ),
        Controlled
    ),
    length(Controlled, Count),
    opponent(Color, Opponent),
    \+ (
        between(-2, 2, DX),
        between(-2, 2, DY),
        NX is X + DX,
        NY is Y + DY,
        is_on_board(NX, NY),
        stone(Opponent, NX, NY)
    ),
    (Count >= 20 ->
        Security = secure
    ; Count >= 12 ->
        Security = likely
    ;
        Security = contested
    ).

% ============================================================
% STRATEGIC CONCEPTS (simplified)
% ============================================================

% sente_move(Color, Move, Reason) - Move is sente (opponent must respond)
sente_move(Color, Move, Reason) :-
    Move = (X, Y),
    empty(X, Y),
    % Check if move creates atari
    (would_create_atari(Color, X, Y) ->
        Reason = creates_atari
    % Check if move threatens to cut
    ; would_create_cutting_point(Color, X, Y) ->
        Reason = threatens_cut
    % Check if move threatens capture
    ; would_threaten_capture(Color, X, Y) ->
        Reason = threatens_capture
    ;
        fail
    ).

% Helper: would move create atari?
would_create_atari(Color, X, Y) :-
    opponent(Color, Opponent),
    adjacent_points(X, Y, Adj),
    member((AX, AY), Adj),
    stone(Opponent, AX, AY),
    group_at(AX, AY, Opponent, Group),
    liberties(Group, Libs),
    length(Libs, 2),
    member((X, Y), Libs).

% Helper: would move create cutting point?
would_create_cutting_point(Color, X, Y) :-
    opponent(Color, Opponent),
    adjacent_points(X, Y, Adj),
    findall(
        Group,
        (
            member((AX, AY), Adj),
            stone(Opponent, AX, AY),
            group_at(AX, AY, Opponent, Group)
        ),
        Groups
    ),
    list_to_set(Groups, UniqueGroups),
    length(UniqueGroups, NumGroups),
    NumGroups >= 2.

% Helper: would move threaten capture?
would_threaten_capture(Color, X, Y) :-
    opponent(Color, Opponent),
    adjacent_points(X, Y, Adj),
    member((AX, AY), Adj),
    stone(Opponent, AX, AY),
    group_at(AX, AY, Opponent, Group),
    liberties(Group, Libs),
    length(Libs, 3),
    member((X, Y), Libs).

% gote_move(Color, Move, Reason) - Move is gote (no forcing follow-up)
gote_move(Color, Move, Reason) :-
    Move = (X, Y),
    empty(X, Y),
    \+ sente_move(Color, Move, _),
    Reason = no_immediate_threat.

% ============================================================
% ANALYSIS HELPERS
% ============================================================

% Find all groups currently in atari
find_all_ataris(Ataris) :-
    findall(
        atari(Color, Group, Liberty),
        atari(Color, Group, Liberty),
        Ataris
    ).

% Find all cutting points for a color
find_cutting_points(Color, Points) :-
    findall(
        Point,
        cutting_point(Color, Point),
        PointsList
    ),
    list_to_set(PointsList, Points).

% Find all connection points for a color
find_connection_points(Color, Points) :-
    find_cutting_points(Color, Points).

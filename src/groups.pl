% groups.pl - Connected component computation for TESUGI
% This layer has no CHAP2 analogue - Go concepts are group-based

:- module(groups, [
    group_at/4,
    group_stones/2,
    liberties/2,
    liberty_count/2,
    in_atari/1,
    atari_liberty/2,
    is_captured/1,
    all_groups/1,
    all_groups/2,
    find_group/3
]).

:- use_module(board).

% Find the group containing the stone at (X, Y)
% group_at(X, Y, Color, Group)
% Group is a list of (X, Y) coordinates
group_at(X, Y, Color, Group) :-
    stone(Color, X, Y),
    flood_fill([(X, Y)], Color, [], Group).

% Flood fill to find connected stones of same color
flood_fill([], _, Visited, Visited).
flood_fill([Point | Rest], Color, Visited, Group) :-
    member(Point, Visited),
    !,
    flood_fill(Rest, Color, Visited, Group).
flood_fill([Point | Rest], Color, Visited, Group) :-
    Point = (PX, PY),
    \+ stone(Color, PX, PY),
    !,
    flood_fill(Rest, Color, Visited, Group).
flood_fill([Point | Rest], Color, Visited, Group) :-
    Point = (PX, PY),
    stone(Color, PX, PY),
    \+ member(Point, Visited),
    adjacent_points(PX, PY, Adjacent),
    append(Rest, Adjacent, NewQueue),
    flood_fill(NewQueue, Color, [Point | Visited], Group).

% Get all stones in a group (alias for clarity)
group_stones(Group, Group).

% Calculate liberties of a group
% liberties(Group, Liberties) - Liberties is list of empty adjacent points
liberties(Group, Liberties) :-
    findall(
        (LX, LY),
        (
            member((X, Y), Group),
            adjacent(X, Y, LX, LY),
            is_on_board(LX, LY),
            empty(LX, LY)
        ),
        AllLiberties
    ),
    list_to_set(AllLiberties, Liberties).

% Count liberties
liberty_count(Group, Count) :-
    liberties(Group, Liberties),
    length(Liberties, Count).

% Check if a group is in atari (exactly one liberty)
in_atari(Group) :-
    liberty_count(Group, 1).

% Get the single liberty of a group in atari
atari_liberty(Group, Liberty) :-
    liberties(Group, [Liberty]).

% Check if a group is captured (zero liberties)
is_captured(Group) :-
    liberty_count(Group, 0).

% Find all groups on the board
all_groups(Groups) :-
    findall(
        group(Color, Group),
        (
            stone(Color, X, Y),
            group_at(X, Y, Color, Group),
            % Only include each group once (by checking if (X,Y) is the "minimum" point)
            sort(Group, SortedGroup),
            SortedGroup = [(X, Y) | _]
        ),
        Groups
    ).

% Find all groups of a specific color
all_groups(Color, Groups) :-
    findall(
        Group,
        (
            stone(Color, X, Y),
            group_at(X, Y, Color, Group),
            sort(Group, SortedGroup),
            SortedGroup = [(X, Y) | _]
        ),
        Groups
    ).

% Find the group containing a specific point
find_group(X, Y, group(Color, Group)) :-
    stone(Color, X, Y),
    group_at(X, Y, Color, Group).

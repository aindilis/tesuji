% sgf.pl - SGF (Smart Game Format) parser for TESUGI
% Parses SGF files and loads positions into the board

:- module(sgf, [
    load_sgf/1,
    load_sgf/2,
    parse_sgf/2,
    sgf_to_position/2,
    sgf_to_position/3,
    sgf_coord/3
]).

:- use_module(board).
:- use_module(game).

% Load an SGF file and set up the final position
load_sgf(Filename) :-
    load_sgf(Filename, end).

% Load an SGF file and set up position at specific move number
load_sgf(Filename, MoveNum) :-
    read_file_to_string(Filename, Content, []),
    parse_sgf(Content, GameTree),
    sgf_to_position(GameTree, MoveNum).

% Parse SGF string into a game tree structure
% GameTree = game(Properties, Moves)
% Properties = list of property(Name, Values)
% Moves = list of move(Color, X, Y) or pass(Color)
parse_sgf(String, game(Properties, Moves)) :-
    string_codes(String, Codes),
    phrase(sgf_game(Properties, Moves), Codes, _).

% DCG for SGF parsing
sgf_game(Props, Moves) -->
    whites,
    "(", whites,
    ";", whites,
    sgf_properties(Props), whites,
    sgf_moves(Moves), whites,
    ")", whites.

sgf_properties([Prop | Rest]) -->
    sgf_property(Prop),
    !,
    whites,
    sgf_properties(Rest).
sgf_properties([]) --> [].

sgf_property(property(Name, Values)) -->
    sgf_prop_name(NameCodes),
    { atom_codes(Name, NameCodes) },
    sgf_prop_values(Values).

sgf_prop_name([C | Rest]) -->
    [C],
    { char_type(C, upper) },
    sgf_prop_name_rest(Rest).

sgf_prop_name_rest([C | Rest]) -->
    [C],
    { char_type(C, upper) },
    !,
    sgf_prop_name_rest(Rest).
sgf_prop_name_rest([]) --> [].

sgf_prop_values([Val | Rest]) -->
    "[",
    sgf_prop_value_codes(ValCodes),
    "]",
    { string_codes(Val, ValCodes) },
    whites,
    sgf_prop_values_rest(Rest).

sgf_prop_values_rest([Val | Rest]) -->
    "[",
    sgf_prop_value_codes(ValCodes),
    "]",
    { string_codes(Val, ValCodes) },
    whites,
    sgf_prop_values_rest(Rest).
sgf_prop_values_rest([]) --> [].

sgf_prop_value_codes([]) --> [].
sgf_prop_value_codes([C | Rest]) -->
    [C],
    { C \= 93, C \= 92 },  % 93 = ']', 92 = '\\'
    sgf_prop_value_codes(Rest).
sgf_prop_value_codes([C | Rest]) -->
    [92],  % '\\'
    [C],
    sgf_prop_value_codes(Rest).

sgf_moves([Move | Rest]) -->
    ";", whites,
    sgf_move(Move),
    !,
    whites,
    sgf_moves(Rest).
sgf_moves([]) --> [].

sgf_move(move(black, X, Y)) -->
    "B", "[", [C1, C2], "]",
    { sgf_coord_code(C1, X), sgf_coord_code(C2, Y) },
    whites,
    sgf_move_properties(_).
sgf_move(move(white, X, Y)) -->
    "W", "[", [C1, C2], "]",
    { sgf_coord_code(C1, X), sgf_coord_code(C2, Y) },
    whites,
    sgf_move_properties(_).
sgf_move(pass(black)) -->
    "B", "[", "]",
    whites,
    sgf_move_properties(_).
sgf_move(pass(white)) -->
    "W", "[", "]",
    whites,
    sgf_move_properties(_).
sgf_move(setup(Props)) -->
    sgf_setup_properties(Props),
    { Props \= [] }.

sgf_move_properties([Prop | Rest]) -->
    sgf_property(Prop),
    !,
    whites,
    sgf_move_properties(Rest).
sgf_move_properties([]) --> [].

sgf_setup_properties([add(black, X, Y) | Rest]) -->
    "AB",
    sgf_setup_points(black, Points),
    { member((X, Y), Points) },
    whites,
    sgf_setup_properties(Rest).
sgf_setup_properties([add(white, X, Y) | Rest]) -->
    "AW",
    sgf_setup_points(white, Points),
    { member((X, Y), Points) },
    whites,
    sgf_setup_properties(Rest).
sgf_setup_properties([]) --> [].

sgf_setup_points(_, [(X, Y) | Rest]) -->
    "[", [C1, C2], "]",
    { sgf_coord_code(C1, X), sgf_coord_code(C2, Y) },
    whites,
    sgf_setup_points(_, Rest).
sgf_setup_points(_, []) --> [].

whites --> [C], { char_type(C, space) }, !, whites.
whites --> [].

% Convert SGF coordinate character to board coordinate (1-indexed)
sgf_coord_char(Char, Coord) :-
    char_code(Char, Code),
    Code >= 97,  % 'a'
    Coord is Code - 96.

% Convert SGF coordinate code to board coordinate (1-indexed)
sgf_coord_code(Code, Coord) :-
    Code >= 97,  % 'a'
    Coord is Code - 96.

% Convert board coordinate to SGF character
coord_to_sgf(Coord, Char) :-
    Code is Coord + 96,
    char_code(Char, Code).

% Public interface for coordinate conversion
sgf_coord(SgfX, SgfY, (X, Y)) :-
    atom(SgfX),
    atom(SgfY),
    atom_codes(SgfX, [CX]),
    atom_codes(SgfY, [CY]),
    sgf_coord_code(CX, X),
    sgf_coord_code(CY, Y).

% Set up position from parsed game tree
sgf_to_position(game(Properties, Moves), MoveNum) :-
    % Get board size from properties, default to 19
    (member(property('SZ', [SizeStr]), Properties) ->
        number_string(Size, SizeStr)
    ;
        Size = 19
    ),
    init_board(Size),
    % Apply setup stones if any
    apply_setup_stones(Properties),
    % Apply moves up to MoveNum
    apply_moves(Moves, MoveNum, 1).

sgf_to_position(game(Properties, Moves), MoveNum, Info) :-
    sgf_to_position(game(Properties, Moves), MoveNum),
    extract_game_info(Properties, Info).

% Apply initial setup stones (AB, AW properties)
apply_setup_stones(Properties) :-
    (member(property('AB', BlackPoints), Properties) ->
        forall(
            member(PointStr, BlackPoints),
            (string_codes(PointStr, [C1, C2]),
             sgf_coord_code(C1, X),
             sgf_coord_code(C2, Y),
             place_stone(black, X, Y))
        )
    ;
        true
    ),
    (member(property('AW', WhitePoints), Properties) ->
        forall(
            member(PointStr, WhitePoints),
            (string_codes(PointStr, [C1, C2]),
             sgf_coord_code(C1, X),
             sgf_coord_code(C2, Y),
             place_stone(white, X, Y))
        )
    ;
        true
    ).

% Apply moves up to a certain move number
apply_moves(_, end, _) :- !.
apply_moves([], _, _) :- !.
apply_moves(_, MoveNum, Current) :-
    number(MoveNum),
    Current > MoveNum,
    !.
apply_moves([Move | Rest], MoveNum, Current) :-
    apply_single_move(Move),
    Next is Current + 1,
    apply_moves(Rest, MoveNum, Next).

apply_single_move(move(Color, X, Y)) :-
    make_move(Color, X, Y).
apply_single_move(pass(_)).
apply_single_move(setup(Props)) :-
    forall(
        member(add(Color, X, Y), Props),
        place_stone(Color, X, Y)
    ).

% Extract game information from properties
extract_game_info(Properties, Info) :-
    findall(
        Key-Value,
        (
            member(property(Key, [Value]), Properties),
            member(Key, ['PB', 'PW', 'BR', 'WR', 'DT', 'RE', 'KM', 'RU'])
        ),
        Info
    ).

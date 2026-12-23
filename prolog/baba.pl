% Complete the following predicates
% you should not submit the rest of the game engine' code

% game_won(+Board)
% Check if the player won the game
% The player wins if a You object is on the same cell as a Win object
game_won(Board) :-
	member(Line, Board),
	member(Cell, Line),
	has_property_obj(Cell, you),
	has_property_obj(Cell, win),
	!.

% game_lost(+Board)
% Check if the player lost the game
%     The player looses if there is no object of type You on the Board
game_lost(Board) :-
	\+ ( member(Line, Board),
	     member(Cell, Line),
	     has_property_obj(Cell, you) ).

% handle_sink(+Cell, -NewCell)
% SINK - check if something entered a sink cell
handle_sink(Cell, NewCell) :-
	has_property_obj(Cell, sink),
	Cell = [_,_|_],
	!,
	NewCell = [empty/o].
handle_sink(Cell, Cell).

% handle_defeat(+Cell, -NewCell)
% check if something entered a default cell
handle_defeat(Cell, NewCell) :-
	has_property_obj(Cell, defeat),
	!,
	you_names(You),
	remove_you(Cell, You, NewCell).
handle_defeat(Cell, Cell).

% ---------------------------------------------------------------------------
% Auxiliary predicates (also part of the submission)
% ---------------------------------------------------------------------------

% you_names(-Names)
% Collects every object name that currently has the 'you' property, across
% all property(you, _) facts. Deterministic; yields [] when the property is
% undefined or empty.
you_names(Names) :-
	findall(Name, ( property(you, L), member(Name, L) ), Names).

% has_property_obj(+Cell, +Property)
% True if Cell holds an object whose name has the given property
has_property_obj(Cell, Prop) :-
	property(Prop, Names),
	member(Name/o, Cell),
	member(Name, Names).

% remove_you(+Cell, +YouNames, -NewCell)
% Removes from Cell the objects whose name has the 'you' property
remove_you([], _, []).
remove_you([Piece|Pieces], You, Rest) :-
	is_you(Piece, You),
	!,
	remove_you(Pieces, You, Rest).
remove_you([Piece|Pieces], You, [Piece|Rest]) :-
	remove_you(Pieces, You, Rest).

% is_you(+Piece, +YouNames)
% True if Piece is an object whose name has the 'you' property
is_you(Name/o, You) :-
	member(Name, You).

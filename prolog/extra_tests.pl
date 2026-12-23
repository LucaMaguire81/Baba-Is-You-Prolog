% extra_tests.pl
% Comprehensive edge-case harness for the four required predicates.
% It loads the engine, removes ALL implementations of the four predicates and
% their helpers, then loads exclusively the submission baba.pl (same as
% validate_submission.pl). Rules (property/2) are then set by hand, as the real
% corrector does.
%
% Run with: swipl -q -g run_extra -t halt extra_tests.pl

:- consult('baba_base.pl').
:- abolish(game_won/1), abolish(game_lost/1),
   abolish(handle_sink/2), abolish(handle_defeat/2),
   abolish(has_property_obj/2), abolish(remove_you/3), abolish(is_you/2).
:- consult('baba.pl').

:- dynamic fail_count/1.
fail_count(0).

set_rules(Pairs) :-
    retractall(property(_,_)),
    forall(member(P-Names, Pairs), assertz(property(P, Names))).

% deterministic success of Goal
det_true(G) :- call_cleanup(call(G), D = true), nonvar(D).
% deterministic failure
det_false(G) :- \+ call(G).

ok(Fmt, Args) :- format('PASS  '), format(Fmt, Args), nl.
bad(Fmt, Args) :-
    format('FAIL  '), format(Fmt, Args), nl,
    retract(fail_count(N)), N1 is N+1, assertz(fail_count(N1)).

t_true(Name, Goal)  :- ( det_true(Goal)  -> ok(Name, []) ; bad(Name, []) ).
t_false(Name, Goal) :- ( det_false(Goal) -> ok(Name, []) ; bad(Name, []) ).

% Out is a fresh clause-local variable on every call: no leakage.
t_sink(Name, Cell, Expect) :-
    ( det_true(( handle_sink(Cell, Out), Out == Expect )) -> ok(Name, []) ; bad(Name, []) ).
t_defeat(Name, Cell, Expect) :-
    ( det_true(( handle_defeat(Cell, Out), Out == Expect )) -> ok(Name, []) ; bad(Name, []) ).
t_overlap(Name, Cell, Expect) :-
    ( det_true(( handle_overlap_cell(Cell, Out), Out == Expect )) -> ok(Name, []) ; bad(Name, []) ).

run_extra :-
    ( catch(run_all, E, (format('ERROR: ~w~n', [E]), fail)) -> true ; true ),
    fail_count(N),
    format('~n~w failure(s).~n', [N]).

run_all :-

    % ================= game_won (no output value) =================
    set_rules([you-[baba], win-[flag]]),
    t_true('won: baba+flag same cell', game_won([[[baba/o,flag/o]]])),
    t_false('won: separate cells',      game_won([[[baba/o]],[[flag/o]]])),
    t_true('won: found on 2nd line',   game_won([[[empty/o]],[[baba/o,flag/o]]])),
    t_true('won: multi-cell same line',game_won([[[empty/o],[baba/o,flag/o],[empty/o]]])),
    t_false('won: you present, win elsewhere', game_won([[[baba/o]],[[flag/o]],[[empty/o]]])),
    t_false('won: you text + win object',  game_won([[[baba/t,flag/o]]])),
    t_false('won: you object + win text',  game_won([[[baba/o,flag/t]]])),
    t_false('won: text only',              game_won([[[baba/t,flag/t]]])),

    set_rules([you-[baba], win-[baba]]),
    t_true('won: single self object',   game_won([[[baba/o]]])),
    t_false('won: self object not on board', game_won([[[rock/o]]])),
    t_false('won: self object only as text', game_won([[[baba/t]]])),

    set_rules([you-[baba], win-[]]),
    t_false('won: win property has no objects', game_won([[[baba/o,flag/o]]])),
    set_rules([you-[baba]]),
    t_false('won: no win rule at all', game_won([[[baba/o,flag/o]]])),
    set_rules([win-[flag]]),
    t_false('won: no you rule at all', game_won([[[baba/o,flag/o]]])),

    set_rules([you-[baba,keke], win-[flag]]),
    t_true('won: keke on flag', game_won([[[keke/o,flag/o]]])),

    set_rules([you-[baba], win-[flag]]),
    t_false('won: det fail (no win on board)', game_won([[[baba/o]]])),
    t_true('won: det on two winning cells',   game_won([[[baba/o,flag/o],[baba/o,flag/o]]])),

    % ================= game_lost (no output value) =================
    set_rules([you-[baba]]),
    t_true('lost: no you object',      game_lost([[[rock/o]]])),
    t_false('lost: you object present', game_lost([[[baba/o]]])),
    t_true('lost: you only as text',   game_lost([[[baba/t]]])),
    t_true('lost: empty board',        game_lost([])),
    t_true('lost: empty cells only',   game_lost([[[empty/o],[empty/o]]])),

    set_rules([you-[]]),
    t_true('lost: you property with empty list', game_lost([[[baba/o]]])),
    set_rules([]),
    t_true('lost: property/2 empty (no rule)',   game_lost([[[baba/o]]])),

    set_rules([you-[baba,keke]]),
    t_false('lost: keke is you and present',   game_lost([[[keke/o]]])),
    t_false('lost: baba is also you and present', game_lost([[[baba/o]]])),
    t_true('lost: you rule but that object absent', game_lost([[[rock/o]]])),

    set_rules([you-[baba]]),
    t_true('lost: det on empty board',   game_lost([])),
    t_false('lost: det when you alive',   game_lost([[[baba/o]]])),

    % ================= handle_sink =================
    set_rules([sink-[water]]),
    t_sink('sink: water alone unchanged', [water/o],            [water/o]),
    t_sink('sink: no sink unchanged',     [rock/o],             [rock/o]),
    t_sink('sink: water+rock -> empty',   [water/o,rock/o],     [empty/o]),
    t_sink('sink: water+water -> empty',  [water/o,water/o],    [empty/o]),
    t_sink('sink: water+text -> empty',   [water/o,rock/t],     [empty/o]),
    t_sink('sink: water+empty -> empty',  [water/o,empty/o],    [empty/o]),
    t_sink('sink: three pieces -> empty', [water/o,rock/o,baba/o], [empty/o]),
    t_sink('sink: text water alone unchanged', [water/t],       [water/t]),
    t_sink('sink: text only unchanged',   [water/t,rock/t],     [water/t,rock/t]),
    t_sink('sink: empty unchanged',       [empty/o],            [empty/o]),
    t_false('sink: wrong output (unchanged) rejected',
            handle_sink([water/o,rock/o],[water/o,rock/o])),
    t_false('sink: [empty] for alone rejected', handle_sink([water/o],[empty/o])),

    set_rules([sink-[water,lava]]),
    t_sink('sink: water+lava -> empty', [water/o,lava/o], [empty/o]),
    t_sink('sink: lava+rock -> empty',  [lava/o,rock/o],  [empty/o]),
    t_sink('sink: lava alone unchanged',[lava/o],         [lava/o]),

    set_rules([sink-[water]]),
    t_sink('sink: sink/t text alone unchanged', [sink/t], [sink/t]),

    set_rules([]),
    t_sink('sink: no rule, cell unchanged', [water/o,rock/o], [water/o,rock/o]),

    % ================= handle_defeat =================
    set_rules([you-[baba], defeat-[skull]]),
    t_defeat('defeat: baba dies, skull stays', [baba/o,skull/o],     [skull/o]),
    t_defeat('defeat: skull alone unchanged',  [skull/o],            [skull/o]),
    t_defeat('defeat: no defeat object unchanged', [baba/o],         [baba/o]),
    t_defeat('defeat: keeps other objects',    [baba/o,skull/o,rock/o], [skull/o,rock/o]),
    t_defeat('defeat: keeps text you piece',   [skull/o,baba/o,baba/t], [skull/o,baba/t]),
    t_defeat('defeat: text defeat/t does not kill', [baba/o,defeat/t],  [baba/o,defeat/t]),
    t_defeat('defeat: empty cell unchanged',   [empty/o],            [empty/o]),

    set_rules([you-[baba,keke], defeat-[skull]]),
    t_defeat('defeat: removes both you types', [baba/o,keke/o,skull/o], [skull/o]),

    set_rules([you-[baba], defeat-[baba]]),
    t_defeat('defeat: self you+defeat removed -> []', [baba/o], []),

    set_rules([defeat-[skull]]),
    t_defeat('defeat: no you rule, cell unchanged', [skull/o,baba/o], [skull/o,baba/o]),
    t_true('defeat: det with no you rule', handle_defeat([skull/o,baba/o],_)),

    set_rules([you-[], defeat-[skull]]),
    t_defeat('defeat: you empty list, unchanged', [skull/o,baba/o], [skull/o,baba/o]),

    set_rules([you-[baba]]),
    t_defeat('defeat: no defeat rule unchanged', [baba/o,skull/o], [baba/o,skull/o]),

    set_rules([you-[baba], defeat-[skull]]),
    t_true('defeat: det with defeat', handle_defeat([baba/o,skull/o],_)),
    t_true('defeat: det no defeat',   handle_defeat([baba/o],_)),

    % ================= interactions (handle_overlap_cell) =================
    set_rules([you-[baba], defeat-[skull], sink-[water]]),
    t_overlap('overlap: sink before defeat (water+baba) -> empty', [water/o,baba/o], [empty/o]),
    t_overlap('overlap: skull+baba -> [skull]', [skull/o,baba/o], [skull/o]),

    % ============ only property/2 is used, never board text ============
    set_rules([]),
    t_false('no property facts: no win', game_won([[[baba/o,flag/o]]])),
    t_true('no property facts: lost',   game_lost([[[baba/o,flag/o]]])),

    % ============ robustness: multiple property(you, _) facts ============
    retractall(property(_,_)),
    assertz(property(you, [baba])),
    assertz(property(you, [keke])),
    assertz(property(defeat, [skull])),
    t_defeat('defeat: two you facts, both removed', [baba/o,keke/o,skull/o], [skull/o]),
    t_true('defeat: det with two you facts', handle_defeat([baba/o,keke/o,skull/o],_)),

    true.

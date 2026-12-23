% corrector_tests.pl
% Reproducao (com plunit) das falhas reportadas pelo corretor.
% Correr com: swipl -q -g run_tests -t halt corrector_tests.pl
% Nota: esta versao do plunit nao tem a opcao det; usamos o predicado det/1
% para exigir determinismo explicitamente.

:- consult('baba_base.pl').

set_rules(Pairs) :-
	retractall(property(_,_)),
	forall(member(P-Names, Pairs), assertz(property(P, Names))).

det(Goal) :-
	call_cleanup(Goal, Det0 = true),
	( var(Det0) -> fail ; true ).

:- begin_tests(game_won).

test(you_on_win) :-
	set_rules([you-[baba], win-[flag]]),
	det(game_won([[[baba/o,flag/o]]])).

test(apart, fail) :-
	set_rules([you-[baba], win-[flag]]),
	game_won([[[baba/o]],[[flag/o]]]).

:- end_tests(game_won).

:- begin_tests(game_lost).

test(no_you_object) :-
	set_rules([you-[baba]]),
	det(game_lost([[[rock/o]]])).

test(not_when_baba_alive, fail) :-
	set_rules([you-[baba]]),
	game_lost([[[baba/o]]]).

:- end_tests(game_lost).

:- begin_tests(handle_sink).

test(with_other) :-
	set_rules([sink-[water]]),
	det(handle_sink([water/o, rock/o], Out)),
	Out == [empty/o].

test(alone) :-
	set_rules([sink-[water]]),
	det(handle_sink([water/o], Out)),
	Out == [water/o].

test(wrong_output, fail) :-
	set_rules([sink-[water]]),
	handle_sink([water/o, rock/o], [water/o, rock/o]).

test(wrong_output_alone, fail) :-
	set_rules([sink-[water]]),
	handle_sink([water/o], [empty/o]).

:- end_tests(handle_sink).

:- begin_tests(handle_defeat).

test(kills_you) :-
	set_rules([you-[baba], defeat-[skull]]),
	det(handle_defeat([baba/o, skull/o], Out)),
	Out == [skull/o].

test(no_you_rule) :-
	set_rules([defeat-[skull]]),
	det(handle_defeat([skull/o, baba/o], Out)),
	Out == [skull/o, baba/o].

:- end_tests(handle_defeat).

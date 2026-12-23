% checks.pl
% Verificações partilhadas (incluído por validate.pl e validate_submission.pl).
% NÃO faz parte da submissão.

check(Name, Goal):-
	( catch(call(Goal), E, (format('ERROR ~w: ~w~n', [Name, E]), fail)) ->
		format('PASS  ~w~n', [Name])
	;
		format('FAIL  ~w~n', [Name])
	).

% det(+Goal): sucede se Goal for deterministico (nao deixa pontos de escolha).
% Reproduz a exigencia do corretor ("succeeded nondet" conta como falha).
det(Goal):-
	call_cleanup(Goal, Det0 = true),
	( var(Det0) -> fail ; true ).

% Regras de fundo (you=[baba], win=[flag], defeat=[skull], sink=[water])
setup_rules:-
	board(rules, B), update_properties(B).

run_checks:-
	setup_rules,

	% ---- game_won/1 ----
	board(rules, B1),              update_properties(B1), check('game_won(rules)', game_won(B1)),
	board(you_on_win, B2),         update_properties(B2), check('game_won(you_on_win)', game_won(B2)),
	board(you_win_separate, B3),   update_properties(B3), check('game_won(you_win_separate) falha', \+ game_won(B3)),
	board(you_no_win, B4),         update_properties(B4), check('game_won(you_no_win) falha', \+ game_won(B4)),
	board(no_you, B5),             update_properties(B5), check('game_won(no_you) falha', \+ game_won(B5)),

	% ---- game_lost/1 ----
	board(no_you, L1),             update_properties(L1), check('game_lost(no_you)', game_lost(L1)),
	board(you_absent, L2),         update_properties(L2), check('game_lost(you_absent)', game_lost(L2)),
	board(rules, L3),              update_properties(L3), check('game_lost(rules) falha', \+ game_lost(L3)),
	board(you_no_win, L4),         update_properties(L4), check('game_lost(you_no_win) falha', \+ game_lost(L4)),

	% ---- handle_defeat/2 (regras do board rules) ----
	setup_rules,
	check('handle_defeat [baba,skull] -> [skull]',
	      handle_defeat([baba/o,skull/o], [skull/o])),
	check('handle_defeat [baba,skull,rock] -> [skull,rock]',
	      handle_defeat([baba/o,skull/o,rock/o], [skull/o,rock/o])),
	check('handle_defeat [skull] inalterado',
	      handle_defeat([skull/o], [skull/o])),
	check('handle_defeat [baba] inalterado (sem defeat)',
	      handle_defeat([baba/o], [baba/o])),
	check('handle_defeat [skull,baba,baba/t] -> [skull,baba/t] mantém texto',
	      handle_defeat([skull/o,baba/o,baba/t], [skull/o,baba/t])),

	% ---- handle_sink/2 (regras do board rules) ----
	check('handle_sink [water,rock] -> [empty]',
	      handle_sink([water/o,rock/o], [empty/o])),
	check('handle_sink [water] inalterado (sozinho)',
	      handle_sink([water/o], [water/o])),
	check('handle_sink [rock] inalterado (sem sink)',
	      handle_sink([rock/o], [rock/o])),
	check('handle_sink [water,rock/t] -> [empty] (texto também)',
	      handle_sink([water/o,rock/t], [empty/o])),
	check('handle_sink [water,water] -> [empty] (dois sink)',
	      handle_sink([water/o,water/o], [empty/o])),

	% ---- Casos-limite ----
	board(baba_you_and_win, EW1), update_properties(EW1),
	check('game_won: objeto YOU e WIN ao mesmo tempo', game_won(EW1)),

	board(text_you_on_win, EW2), update_properties(EW2),
	check('game_won: texto you + objeto win NÃO ganha', \+ game_won(EW2)),

	board(text_you_only, EL1), update_properties(EL1),
	check('game_lost: só texto you (sem objeto you)', game_lost(EL1)),
	check('game_won: só texto you falha', \+ game_won(EL1)),

	board(win_absent, WA), update_properties(WA),
	check('game_won: regra WIN mas sem objeto win falha', \+ game_won(WA)),
	check('game_lost: you presente com regra WIN não perde', \+ game_lost(WA)),

	board(empty_board, EB), update_properties(EB),
	check('game_lost: tabuleiro vazio', game_lost(EB)),
	check('game_won: tabuleiro vazio falha', \+ game_won(EB)),

	board(two_sinks, TS), update_properties(TS),
	check('handle_sink: dois tipos SINK diferentes -> [empty]',
	      handle_sink([water/o,lava/o], [empty/o])),
	check('handle_sink: texto sink/t sozinho inalterado',
	      handle_sink([sink/t], [sink/t])),
	check('handle_sink: texto sink/t + texto inalterado',
	      handle_sink([sink/t,rock/t], [sink/t,rock/t])),

	board(you_two, YT), update_properties(YT),
	check('handle_defeat: remove os dois tipos you',
	      handle_defeat([baba/o,keke/o,skull/o], [skull/o])),

	board(baba_you_defeat, BYD), update_properties(BYD),
	check('handle_defeat: objeto you+defeat -> célula []',
	      handle_defeat([baba/o], [])),

	setup_rules,
	check('handle_sink: célula vazia inalterada',
	      handle_sink([empty/o], [empty/o])),
	check('handle_defeat: célula vazia inalterada',
	      handle_defeat([empty/o], [empty/o])),
	check('handle_defeat: texto defeat/t NÃO mata',
	      handle_defeat([baba/o,defeat/t], [baba/o,defeat/t])),
	check('handle_overlap_cell: sink antes de defeat (water+baba) -> [empty]',
	      handle_overlap_cell([water/o,baba/o], [empty/o])),
	check('handle_overlap_cell: skull+baba -> [skull]',
	      handle_overlap_cell([skull/o,baba/o], [skull/o])),

	% ---- Determinismo (o corretor exige det; "succeeded nondet" = falha) ----
	board(rules, DT), update_properties(DT),
	check('game_won determinístico', det(game_won(DT))),
	board(no_you, DL), update_properties(DL),
	check('game_lost determinístico', det(game_lost(DL))),
	setup_rules,
	check('handle_sink determinístico (com sink)', det(handle_sink([water/o,rock/o], _))),
	check('handle_sink determinístico (sozinho)', det(handle_sink([water/o], _))),
	check('handle_defeat determinístico', det(handle_defeat([baba/o,skull/o], _))),

	% ---- Saídas erradas têm de FALHAR (teste wrong_output do corretor) ----
	check('handle_sink rejeita a célula inalterada como saída',
	      \+ handle_sink([water/o,rock/o], [water/o,rock/o])),
	check('handle_sink rejeita [empty/o] quando o sink está sozinho',
	      \+ handle_sink([water/o], [empty/o])),
	check('handle_sink rejeita saída [rock/o]',
	      \+ handle_sink([water/o,rock/o], [rock/o])),

	% ---- handle_defeat quando NÃO existe regra YOU (teste no_you_rule) ----
	retractall(property(_,_)),
	assertz(property(defeat, [skull])),
	check('handle_defeat sem regra YOU: célula inalterada',
	      handle_defeat([skull/o,baba/o], [skull/o,baba/o])),
	check('handle_defeat sem regra YOU: determinístico',
	      det(handle_defeat([skull/o,baba/o], _))),
	setup_rules,

	format('~nValidação concluída.~n').

% validate_submission.pl
% Simula o corretor: usa o motor SEM os quatro predicados e carrega
% apenas o ficheiro de submissao (baba.pl).
% Correr com: swipl -q -g run_checks -t halt validate_submission.pl

:- consult('baba_base.pl').
:- consult('tests.pl').

% Remove as implementacoes que estao no motor, para garantir que as que
% sao usadas vem EXCLUSIVAMENTE do ficheiro de submissao baba.pl.
:- abolish(game_won/1), abolish(game_lost/1),
   abolish(handle_sink/2), abolish(handle_defeat/2),
   abolish(has_property_obj/2), abolish(remove_you/3), abolish(is_you/2).

:- consult('baba.pl').
:- include('checks.pl').

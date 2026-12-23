% validate.pl
% Testa a implementação que está DENTRO do motor (baba_base.pl).
% Correr com: swipl -q -g run_checks -t halt validate.pl

:- consult('baba_base.pl').
:- consult('tests.pl').
:- include('checks.pl').

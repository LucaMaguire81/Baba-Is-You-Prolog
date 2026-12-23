% tests.pl
% Boards de teste para os quatro predicados pedidos no enunciado.
% Cada board isola uma situação. Carregar com:
%   ?- consult('baba_base.pl'), consult('tests.pl').
% Nota: os boards têm de ser retangulares (todas as linhas com o mesmo
% comprimento), pois o motor usa transpose/2 em update_properties/1.

% BABA IS YOU, FLAG IS WIN, SKULL IS DEFEAT, WATER IS SINK; Baba em cima da flag.
board(rules,
  [[[baba/t],[is/t],[you/t]],                   % BABA IS YOU
   [[skull/t],[is/t],[defeat/t]],              % SKULL IS DEFEAT
   [[water/t],[is/t],[sink/t]],                % WATER IS SINK
   [[flag/t],[is/t],[win/t]],                  % FLAG IS WIN
   [[empty/o],[baba/o,flag/o],[empty/o]]]).    % Baba on the flag

% Sem regra YOU no tabuleiro: deve estar perdido.
board(no_you,
  [[[baba/o]]]).

% Regra YOU existe, mas não há nenhum objeto desse tipo no tabuleiro: perdido.
board(you_absent,
  [[[baba/t],[is/t],[you/t]],
   [[rock/o],[empty/o],[empty/o]]]).

% YOU presente mas sem WIN: nem ganho nem perdido.
board(you_no_win,
  [[[baba/t],[is/t],[you/t]],
   [[baba/o],[empty/o],[empty/o]]]).

% YOU e WIN em células diferentes: ainda não ganhou.
board(you_win_separate,
  [[[baba/t],[is/t],[you/t]],
   [[flag/t],[is/t],[win/t]],
   [[baba/o],[empty/o],[empty/o]],
   [[flag/o],[empty/o],[empty/o]]]).

% YOU e WIN na mesma célula: ganhou.
board(you_on_win,
  [[[baba/t],[is/t],[you/t]],
   [[flag/t],[is/t],[win/t]],
   [[baba/o,flag/o],[empty/o],[empty/o]]]).

% ---- Casos-limite ----

% O mesmo objeto é YOU e WIN (BABA IS YOU AND WIN): um baba/o basta para ganhar.
board(baba_you_and_win,
  [[[baba/t],[is/t],[you/t],[and/t],[win/t]],
   [[baba/o],[empty/o],[empty/o],[empty/o],[empty/o]]]).

% Na célula está o TEXTO baba (you) e o objeto flag (win): não deve contar como ganho.
board(text_you_on_win,
  [[[baba/t],[is/t],[you/t]],
   [[flag/t],[is/t],[win/t]],
   [[baba/t,flag/o],[empty/o],[empty/o]]]).

% Só existe o TEXTO baba no tabuleiro (nenhum objeto you): perdido.
board(text_you_only,
  [[[baba/t],[is/t],[you/t]],
   [[baba/t],[empty/o],[empty/o]]]).

% Regra WIN existe mas não há nenhum objeto WIN no tabuleiro: nem ganho nem perdido.
board(win_absent,
  [[[baba/t],[is/t],[you/t]],
   [[flag/t],[is/t],[win/t]],
   [[baba/o],[empty/o],[empty/o]]]).

% Tabuleiro sem nenhuma célula: não ganho, mas perdido (não há objeto you).
board(empty_board, []).

% Dois tipos diferentes de SINK (WATER AND LAVA IS SINK).
board(two_sinks,
  [[[water/t],[and/t],[lava/t],[is/t],[sink/t]]]).

% Dois tipos YOU (BABA AND KEKE IS YOU) e SKULL IS DEFEAT.
board(you_two,
  [[[baba/t],[and/t],[keke/t],[is/t],[you/t]],
   [[skull/t],[is/t],[defeat/t],[empty/o],[empty/o]],
   [[empty/o],[empty/o],[empty/o],[empty/o],[empty/o]]]).

% O próprio objeto é YOU e DEFEAT (BABA IS YOU; BABA IS DEFEAT): removido -> célula [].
board(baba_you_defeat,
  [[[baba/t],[is/t],[you/t]],
   [[baba/t],[is/t],[defeat/t]],
   [[empty/o],[empty/o],[empty/o]]]).

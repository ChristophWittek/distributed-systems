-module(ctimer).
-export([start/3, get/1, pause/1, resume/1, cancel/1, main/0]).
-compile({no_auto_import, [get/1]}).

%% Ticks    = Zeitspanne in Ticks
%% Fun      = Funktion ohne Argumente, die nach Ablauf aufgerufen wird
%% Interval = Millisekunden pro Tick
start(Ticks, Fun, Interval)
  when is_integer(Ticks), Ticks >= 0, is_function(Fun, 0) ->
    spawn(fun() -> loop(Ticks, Fun, Interval, running) end).

loop(0, Fun, _Interval, _State) ->
    Fun(),
    ok;
loop(Remaining, Fun, Interval, State) ->
    Timeout = case State of
                  running -> Interval;
                  paused  -> infinity
              end,
    receive
        {get, Pid} ->
            Pid ! {timer, Remaining},
            loop(Remaining, Fun, Interval, State);
        pause ->
            loop(Remaining, Fun, Interval, paused);
        resume ->
            loop(Remaining, Fun, Interval, running);
        cancel ->
            ok
    after Timeout ->
        loop(Remaining - 1, Fun, Interval, State)
    end.

%% Hilfsfunktionen
get(Timer) ->
    Timer ! {get, self()},
    receive
        {timer, Remaining} -> Remaining
    end.

pause(Timer)  -> Timer ! pause,  ok.
resume(Timer) -> Timer ! resume, ok.
cancel(Timer) -> Timer ! cancel, ok.


main() ->
    start(10, fun() -> io:format("Zeit abgelaufen!~n") end, 200).

-module(clock_tick).
-export([start/2, get/1, main/0]).
-compile({no_auto_import, [get/1]}).

start(StartTime, Interval) ->
    spawn(fun() ->
              Clock  = self(),
              Ticker = spawn_link(fun() -> ticker(Clock, Interval) end),
              loop(StartTime, running, false, Ticker)
          end).

%% ---- Ticker-Prozess ----

ticker(Clock, Interval) ->
    receive
        stop -> ok
    after Interval ->
        Clock ! {tick, self()},
        ticker(Clock, Interval)
    end.

%% ---- Clock-Prozess ----

loop(Time, State, Trace, Ticker) ->
    receive
        {tick, Ticker} ->                    %% Ticker ist gebunden: nur der eigene passt
            case State of
                running ->
                    log(Trace, "tick -> ~p", [Time + 1]),
                    loop(Time + 1, State, Trace, Ticker);
                paused ->
                    loop(Time, State, Trace, Ticker)
            end;

        {tick, Other} ->                     %% fremde Ticks verwerfen
            log(Trace, "fremder tick von ~p ignoriert", [Other]),
            loop(Time, State, Trace, Ticker);

        {set, Value} ->
            log(Trace, "set: ~p -> ~p", [Time, Value]),
            loop(Value, State, Trace, Ticker);

        {get, Pid} ->
            log(Trace, "get: sende ~p an ~p", [Time, Pid]),
            Pid ! {clock, Time},
            loop(Time, State, Trace, Ticker);

        pause ->
            log(Trace, "pause bei ~p", [Time]),
            loop(Time, paused, Trace, Ticker);

        resume ->
            log(Trace, "resume bei ~p", [Time]),
            loop(Time, running, Trace, Ticker);

        {trace, on} ->
            log(true, "trace an", []),
            loop(Time, State, true, Ticker);

        {trace, off} ->
            log(Trace, "trace aus", []),
            loop(Time, State, false, Ticker);

        stop ->
            log(Trace, "stop bei ~p", [Time]),
            Ticker ! stop,
            ok
    end.

get(Clock) ->
    Clock ! {get, self()},
    receive
        {clock, Value} -> Value
    end.

log(true, Format, Args) ->
    io:format("[clock ~p] " ++ Format ++ "~n", [self() | Args]);
log(false, _Format, _Args) ->
    ok.

main() ->
    C = start(0, 100),
    timer:sleep(1000), C ! {get, self()}, receive M -> M end,
    C ! pause,
    C ! {get, self()}, receive M2 -> M2 end,
    timer:sleep(500), C ! {get, self()}, receive M3 -> M3 end,
    C ! resume,
    C ! stop.
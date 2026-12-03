-module(clock).
-export([start/1, start/3, get/1]).
-export([main/0]).

start(Interval) ->
    spawn(fun() -> loop(0, Interval, running, true) end).
start(StartTime, Interval, Trace) ->
    spawn(fun() -> loop(StartTime, Interval, running, Trace) end).

loop(Time, Interval, State, Trace) ->
    Timeout = case State of
                  running -> Interval;
                  paused  -> infinity
              end,
    receive
        {set, Value} ->
            log(Trace, "set: ~p -> ~p", [Time, Value]),
            loop(Value, Interval, State, Trace);

        {get, Pid} ->
            log(Trace, "get: sende ~p an ~p", [Time, Pid]),
            Pid ! {clock, Time},
            loop(Time, Interval, State, Trace);

        pause ->
            log(Trace, "pause bei ~p", [Time]),
            loop(Time, Interval, paused, Trace);

        resume ->
            log(Trace, "resume bei ~p", [Time]),
            loop(Time, Interval, running, Trace);

        {trace, on} ->
            log(true, "trace an", []),
            loop(Time, Interval, State, true);

        {trace, off} ->
            log(Trace, "trace aus", []),
            loop(Time, Interval, State, false);

        stop ->
            log(Trace, "stop bei ~p", [Time]),
            ok

    after Timeout ->
        NewTime = Time + 1,
        log(Trace, "tick -> ~p", [NewTime]),
        loop(NewTime, Interval, State, Trace)
    end.

log(true, Format, Args) ->
    io:format("[clock ~p] " ++ Format ++ "~n", [self() | Args]);
log(false, _Format, _Args) ->
    ok.

get(Clock) ->
    Clock ! {get, self()},
    receive
        {clock, Value} -> Value
    end.

main() ->
    C = start(0, 100, true),
    timer:sleep(1000), C ! {get, self()}, receive M -> M end,
    C ! pause,
    C ! {get, self()}, receive M2 -> M2 end,
    timer:sleep(500), C ! {get, self()}, receive M3 -> M3 end,
    C ! resume,
    C ! stop.
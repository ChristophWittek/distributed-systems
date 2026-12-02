-module(ex7).
-export([double/1]).
-export([convert/2]).
-export([maxitem/1]).
-export([maxitem_trace/1]).
-export([diff/3]).

double(X) ->
    2 * X.

convert(Amount, inch) ->
    {cm,Amount * 2.54};
convert(Amount, cm) ->
    {inch,Amount / 2.54}.

maxitem([])      -> 0;
maxitem([H | T]) -> maxitem(T, H).

maxitem([], Max) -> Max;
maxitem([H | T], Max) when H > Max -> maxitem(T, H);
maxitem([_ | T], Max) -> maxitem(T, Max).



maxitem_trace([])      -> 0;
maxitem_trace([H | T]) -> maxitem_trace(T, H).

maxitem_trace([], Max) ->
    io:format("Liste leer, Ergebnis: ~p~n", [Max]),
    Max;
maxitem_trace([H | T], Max) when H > Max ->
    io:format("Liste: ~p, Max: ~p, ~p > ~p -> neues Maximum ~p~n",
              [[H | T], Max, H, Max, H]),
    maxitem_trace(T, H);
maxitem_trace([H | T], Max) ->
    io:format("Liste: ~p, Max: ~p, ~p =< ~p -> Maximum bleibt~n",
              [[H | T], Max, H, Max]),
    maxitem_trace(T, Max).


diff(F, X, H) -> (F(X + H) - F(X - H)) / (2 * H).
-module(culton_portfolio_app).
-behaviour(application).

-export([start/2, stop/1]).

start(_StartType, _StartArgs) ->
    ok = culton_portfolio_router:start(),
    culton_portfolio_sup:start_link().

stop(_State) ->
    ok = cowboy:stop_listener(http_listener),
    ok.

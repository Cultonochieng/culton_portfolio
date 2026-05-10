-module(cp_ws_visitor_handler).

-export([init/2, websocket_init/1, websocket_handle/2, websocket_info/2]).

init(Req, State) ->
    {cowboy_websocket, Req, State, #{idle_timeout => 120000}}.

websocket_init(State) ->
    cp_ws_registry:register(self()),
    Count = cp_visitor_counter:get_count(),
    Json = jsx:encode(#{type => <<"visitors">>, count => Count}),
    {[{text, Json}], State}.

websocket_handle(_Frame, State) ->
    {ok, State}.

websocket_info({broadcast, {visitor_update, Count}}, State) ->
    Json = jsx:encode(#{type => <<"visitors">>, count => Count}),
    {[{text, Json}], State};
websocket_info(_Info, State) ->
    {ok, State}.

-module(cp_ws_handler).

-export([init/2, websocket_init/1, websocket_handle/2, websocket_info/2, terminate/3]).

init(Req, State) ->
    {cowboy_websocket, Req, State, #{idle_timeout => 120000}}.

websocket_init(State) ->
    cp_ws_registry:register(self()),
    cp_visitor_counter:increment(),
    %% Send initial snapshot
    Snapshot = cp_beam_inspector:get_snapshot(),
    Json = jsx:encode(#{type => <<"snapshot">>, data => Snapshot}),
    {[{text, Json}], State}.

websocket_handle({text, _Msg}, State) ->
    %% Client can request a fresh snapshot on demand
    Snapshot = cp_beam_inspector:get_snapshot(),
    Json = jsx:encode(#{type => <<"snapshot">>, data => Snapshot}),
    {[{text, Json}], State};
websocket_handle(_Frame, State) ->
    {ok, State}.

websocket_info({broadcast, {beam_snapshot, Snapshot}}, State) ->
    Json = jsx:encode(#{type => <<"snapshot">>, data => Snapshot}),
    {[{text, Json}], State};
websocket_info({broadcast, {visitor_update, Count}}, State) ->
    Json = jsx:encode(#{type => <<"visitors">>, count => Count}),
    {[{text, Json}], State};
websocket_info(_Info, State) ->
    {ok, State}.

terminate(_Reason, _Req, _State) ->
    cp_ws_registry:unregister(self()),
    cp_visitor_counter:decrement(),
    ok.

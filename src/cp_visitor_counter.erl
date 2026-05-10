-module(cp_visitor_counter).
-behaviour(gen_server).

-export([start_link/0, increment/0, decrement/0, get_count/0]).
-export([init/1, handle_call/3, handle_cast/2]).

start_link() ->
    gen_server:start_link({local, ?MODULE}, ?MODULE, [], []).

increment() ->
    gen_server:cast(?MODULE, increment).

decrement() ->
    gen_server:cast(?MODULE, decrement).

get_count() ->
    gen_server:call(?MODULE, get_count).

%% Callbacks

init([]) ->
    {ok, 0}.

handle_call(get_count, _From, Count) ->
    {reply, Count, Count}.

handle_cast(increment, Count) ->
    NewCount = Count + 1,
    cp_ws_registry:broadcast({visitor_update, NewCount}),
    {noreply, NewCount};
handle_cast(decrement, Count) ->
    NewCount = max(0, Count - 1),
    cp_ws_registry:broadcast({visitor_update, NewCount}),
    {noreply, NewCount}.

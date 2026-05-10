-module(cp_ws_registry).
-behaviour(gen_server).

-export([start_link/0, register/1, unregister/1, broadcast/1]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2]).

start_link() ->
    gen_server:start_link({local, ?MODULE}, ?MODULE, [], []).

register(Pid) ->
    gen_server:cast(?MODULE, {register, Pid}).

unregister(Pid) ->
    gen_server:cast(?MODULE, {unregister, Pid}).

broadcast(Msg) ->
    gen_server:cast(?MODULE, {broadcast, Msg}).

%% Callbacks

init([]) ->
    {ok, #{pids => #{}}}.

handle_call(_Request, _From, State) ->
    {reply, ok, State}.

handle_cast({register, Pid}, #{pids := Pids} = State) ->
    Ref = monitor(process, Pid),
    {noreply, State#{pids => Pids#{Pid => Ref}}};
handle_cast({unregister, Pid}, #{pids := Pids} = State) ->
    case maps:find(Pid, Pids) of
        {ok, Ref} ->
            demonitor(Ref, [flush]),
            {noreply, State#{pids => maps:remove(Pid, Pids)}};
        error ->
            {noreply, State}
    end;
handle_cast({broadcast, Msg}, #{pids := Pids} = State) ->
    maps:foreach(fun(Pid, _Ref) ->
        Pid ! {broadcast, Msg}
    end, Pids),
    {noreply, State}.

handle_info({'DOWN', _Ref, process, Pid, _Reason}, #{pids := Pids} = State) ->
    {noreply, State#{pids => maps:remove(Pid, Pids)}};
handle_info(_Info, State) ->
    {noreply, State}.

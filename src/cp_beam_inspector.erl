-module(cp_beam_inspector).
-behaviour(gen_server).

-export([start_link/0, get_snapshot/0]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2]).

-define(INTERVAL, 2000).

start_link() ->
    gen_server:start_link({local, ?MODULE}, ?MODULE, [], []).

get_snapshot() ->
    gen_server:call(?MODULE, get_snapshot).

%% Callbacks

init([]) ->
    erlang:system_flag(scheduler_wall_time, true),
    erlang:send_after(?INTERVAL, self(), collect),
    {ok, #{snapshot => #{}, prev_sched => undefined}}.

handle_call(get_snapshot, _From, #{snapshot := Snapshot} = State) ->
    {reply, Snapshot, State}.

handle_cast(_Msg, State) ->
    {noreply, State}.

handle_info(collect, State) ->
    PrevSched = maps:get(prev_sched, State, undefined),
    Snapshot = collect_snapshot(PrevSched),
    CurrentSched = erlang:statistics(scheduler_wall_time),
    cp_ws_registry:broadcast({beam_snapshot, Snapshot}),
    erlang:send_after(?INTERVAL, self(), collect),
    {noreply, State#{snapshot => Snapshot, prev_sched => CurrentSched}};
handle_info(_Info, State) ->
    {noreply, State}.

%% Internal

collect_snapshot(PrevSched) ->
    Memory = erlang:memory(),
    #{
        process_count => erlang:system_info(process_count),
        memory => #{
            total => proplists:get_value(total, Memory, 0),
            processes => proplists:get_value(processes, Memory, 0),
            binary => proplists:get_value(binary, Memory, 0),
            ets => proplists:get_value(ets, Memory, 0),
            atom => proplists:get_value(atom, Memory, 0)
        },
        schedulers => collect_schedulers(PrevSched),
        tree => collect_tree(),
        system => #{
            otp_release => list_to_binary(erlang:system_info(otp_release)),
            beam_version => list_to_binary(erlang:system_info(version)),
            uptime_seconds => element(1, erlang:statistics(wall_clock)) div 1000,
            node => atom_to_binary(node(), utf8)
        },
        visitors => cp_visitor_counter:get_count()
    }.

collect_schedulers(undefined) ->
    [];
collect_schedulers(Prev) ->
    Current = erlang:statistics(scheduler_wall_time),
    case Current of
        undefined -> [];
        _ ->
            Sorted = lists:sort(Current),
            PrevSorted = lists:sort(Prev),
            lists:zipwith(fun({Id, A1, T1}, {_Id, A0, T0}) ->
                DeltaActive = A1 - A0,
                DeltaTotal = T1 - T0,
                Util = case DeltaTotal of
                    0 -> 0.0;
                    _ -> (DeltaActive / DeltaTotal) * 100
                end,
                #{id => Id, utilization => round_float(Util)}
            end, Sorted, PrevSorted)
    end.

collect_tree() ->
    try
        Children = supervisor:which_children(culton_portfolio_sup),
        #{
            name => <<"culton_portfolio_sup">>,
            type => <<"supervisor">>,
            children => [child_info(Child) || Child <- Children]
        }
    catch
        _:_ ->
            #{name => <<"culton_portfolio_sup">>, type => <<"supervisor">>, children => []}
    end.

child_info({Id, Pid, Type, _Modules}) when is_pid(Pid) ->
    Info = process_info(Pid, [reductions, memory, message_queue_len]),
    #{
        name => atom_to_binary(Id, utf8),
        type => atom_to_binary(Type, utf8),
        pid => list_to_binary(pid_to_list(Pid)),
        reductions => proplists:get_value(reductions, Info, 0),
        memory => proplists:get_value(memory, Info, 0),
        message_queue_len => proplists:get_value(message_queue_len, Info, 0)
    };
child_info({Id, _Pid, Type, _Modules}) ->
    #{
        name => atom_to_binary(Id, utf8),
        type => atom_to_binary(Type, utf8),
        pid => <<"undefined">>,
        reductions => 0,
        memory => 0,
        message_queue_len => 0
    }.

round_float(F) ->
    round(F * 10) / 10.

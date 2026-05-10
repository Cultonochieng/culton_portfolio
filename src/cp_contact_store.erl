-module(cp_contact_store).
-behaviour(gen_server).

-export([start_link/0, save/1, get_all/0]).
-export([init/1, handle_call/3, handle_cast/2, terminate/2]).

-define(TABLE, contact_submissions).

start_link() ->
    gen_server:start_link({local, ?MODULE}, ?MODULE, [], []).

save(Submission) ->
    gen_server:call(?MODULE, {save, Submission}).

get_all() ->
    gen_server:call(?MODULE, get_all).

%% Callbacks

init([]) ->
    DataDir = filename:join(code:priv_dir(culton_portfolio), "data"),
    ok = filelib:ensure_dir(filename:join(DataDir, "dummy")),
    DetsFile = filename:join(DataDir, "contacts.dets"),
    {ok, ?TABLE} = dets:open_file(?TABLE, [{file, DetsFile}, {type, set}]),
    {ok, #{table => ?TABLE}}.

handle_call({save, #{name := Name, email := Email, message := Msg}}, _From, State) ->
    Id = erlang:unique_integer([positive]),
    Timestamp = calendar:universal_time(),
    Entry = #{
        id => Id,
        name => Name,
        email => Email,
        message => Msg,
        timestamp => Timestamp
    },
    ok = dets:insert(?TABLE, {Id, Entry}),
    dets:sync(?TABLE),
    logger:info("Contact form submission from ~s (~s)", [Name, Email]),
    {reply, {ok, Id}, State};
handle_call(get_all, _From, State) ->
    Entries = dets:foldl(fun({_Id, Entry}, Acc) -> [Entry | Acc] end, [], ?TABLE),
    {reply, {ok, Entries}, State};
handle_call(_Request, _From, State) ->
    {reply, ok, State}.

handle_cast(_Msg, State) ->
    {noreply, State}.

terminate(_Reason, _State) ->
    dets:close(?TABLE),
    ok.

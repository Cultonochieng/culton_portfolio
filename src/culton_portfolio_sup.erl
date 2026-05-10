-module(culton_portfolio_sup).
-behaviour(supervisor).

-export([start_link/0]).
-export([init/1]).

start_link() ->
    supervisor:start_link({local, ?MODULE}, ?MODULE, []).

init([]) ->
    SupFlags = #{
        strategy => one_for_one,
        intensity => 5,
        period => 60
    },
    Children = [
        #{id => cp_visitor_counter,
          start => {cp_visitor_counter, start_link, []},
          restart => permanent,
          type => worker},
        #{id => cp_beam_inspector,
          start => {cp_beam_inspector, start_link, []},
          restart => permanent,
          type => worker},
        #{id => cp_ws_registry,
          start => {cp_ws_registry, start_link, []},
          restart => permanent,
          type => worker},
        #{id => cp_contact_store,
          start => {cp_contact_store, start_link, []},
          restart => permanent,
          type => worker}
    ],
    {ok, {SupFlags, Children}}.

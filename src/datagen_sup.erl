-module(datagen_sup).
-behaviour(supervisor).

-export([start_link/0]).
-export([init/1]).

start_link() ->
    supervisor:start_link({local, ?MODULE}, ?MODULE, []).

init([]) ->
    SupFlags = #{
        strategy => one_for_all, 
        intensity => 10, 
        period => 60
    },
    ChildSpecs = [
        datagen_registry_srv:child_spec(),
        datagen_table_sup:child_spec()
    ],
    {ok, {SupFlags, ChildSpecs}}.

-module(datagen_table_sup).
-behaviour(supervisor).

-include("datagen_schema.hrl").

-export([child_spec/0]).
-export([start_link/0]).
-export([start_table/1, stop_table/1]).
-export([init/1]).

child_spec() ->
    #{
        id => ?MODULE,
        start => {?MODULE, start_link, []},
        restart => permanent,
        shutdown => 5000,
        type => supervisor
    }.

start_link() ->
    supervisor:start_link({local, ?MODULE}, ?MODULE, []).

start_table(#datagen_schema_table{name = TableName, fields = Fields}) ->
    supervisor:start_child(?MODULE, datagen_table_srv:child_spec(TableName, Fields)).

stop_table(TableName) when is_atom(TableName) ->
    supervisor:terminate_child(?MODULE, {?MODULE, TableName}),
    supervisor:delete_child(?MODULE, {?MODULE, TableName}),
    ok.

init([]) ->
    SupFlags = #{
        strategy => one_for_one, 
        intensity => 10, 
        period => 60
    },
    ChildSpecs = [],
    {ok, {SupFlags, ChildSpecs}}.

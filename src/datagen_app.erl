-module(datagen_app).
-behaviour(application).

-export([get_conn/0]).
-export([start/2]).
-export([stop/1]).

-define(TAB, ?MODULE).

get_conn() ->
    ets:lookup_element(?TAB, conn, 2).

start(_Type, _Args) ->
    ets:new(?TAB, [protected, named_table]),
    setup(),
    datagen_sup:start_link().

stop(_State) ->
    ok.

%% Internal Functions

setup() ->
    case esqlite:open(datagen_config:get_db_path()) of
        {ok, Conn} ->
            ets:insert(?TAB, {conn, Conn});
        {error, Reason} ->
            exit({db_error, Reason})
    end.
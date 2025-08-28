-module(datagen_registry_srv).
-behaviour(gen_server).

-include("datagen_schema.hrl").

%% API.
-export([child_spec/0]).
-export([start_link/0]).
-export([
    exists/1,
    fetch/1,
    create/1
]).

%% gen_server.
-export([init/1]).
-export([handle_call/3]).
-export([handle_cast/2]).
-export([handle_info/2]).
-export([terminate/2]).
-export([code_change/3]).

-record(state, {
}).

-define(TAB, ?MODULE).

%% API.

child_spec() ->
    #{
        id => ?MODULE,
        start => {?MODULE, start_link, []},
        restart => permanent,
        shutdown => 5000,
        type => worker
    }.

-spec start_link() -> {ok, pid()}.
start_link() ->
    gen_server:start_link({local, ?MODULE}, [], []).

exists(TableName) when is_atom(TableName) ->
    ets:member(?TAB, TableName).

fetch(TableName) when is_atom(TableName) ->
    case ets:lookup(?TAB, TableName) of
        [] ->
            false;
        [{TableName, DataSchema}] ->
            {ok, DataSchema}
    end.

create(DataSchema) when is_record(DataSchema, datagen_schema_table) ->
    case exists(DataSchema#datagen_schema_table.name) of
        true ->
            {error, already_exists};
        false ->
            gen_server:call(?MODULE, {create, DataSchema})
    end.

%% gen_server.

init([]) ->
    ets:new(?TAB, [named_table, protected]),
    {ok, #state{}}.

handle_call({create, DataSchema}, _From, State) ->
    Ret = 
        case exists(DataSchema#datagen_schema_table.name) of
            false ->
                case datagen_table_sup:start_table(DataSchema) of
                    {ok, Pid} ->
                        monitor(process, Pid),
                        ets:insert(?TAB, {DataSchema#datagen_schema_table.name, Pid});
                    Err = {error, _} ->
                        Err
                end;
            true ->
                {error, already_exists}
        end,
    {reply, Ret, State};
handle_call(_, _From, State) ->
    {noreply, State}.

handle_cast(_Msg, State) ->
    {noreply, State}.

handle_info({'DOWN', Pid, process, _Ref, _Reason}, State) ->
    ets:match_delete(?TAB, {'$1', Pid}),
    {noreply, State};
handle_info(_Info, State) ->
    {noreply, State}.

terminate(_Reason, _State) ->
    ok.

code_change(_OldVsn, State, _Extra) ->
    {ok, State}.

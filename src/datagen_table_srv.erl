-module(datagen_table_srv).
-behaviour(gen_server).

%% API.
-export([child_spec/2]).
-export([start_link/2]).

%% gen_server.
-export([init/1]).
-export([handle_call/3]).
-export([handle_cast/2]).
-export([handle_info/2]).
-export([terminate/2]).
-export([code_change/3]).

-record(state, {
    table_name :: datagen_schema:table_name(),
    fields :: list(datagen_schema:field())
}).

%% API.

child_spec(TableName, Fields) ->
    #{
        id => {?MODULE, TableName},
        start => {?MODULE, start_link, [TableName, Fields]},
        restart => permanent,
        shutdown => 5000,
        type => worker
    }.

start_link(TableName, Fields) ->
    gen_server:start_link(?MODULE, [TableName, Fields], []).

%% gen_server.

init([TableName, Fields]) ->
    {ok, #state{
        table_name = TableName,
        fields = Fields
    }}.

handle_call(_Request, _From, State) ->
    {reply, ignored, State}.

handle_cast(_Msg, State) ->
    {noreply, State}.

handle_info(_Info, State) ->
    {noreply, State}.

terminate(_Reason, _State) ->
    ok.

code_change(_OldVsn, State, _Extra) ->
    {ok, State}.

-module(datagen_table_srv).
-behaviour(gen_server).

%% API.

%% gen_server.
-export([init/1]).
-export([handle_call/3]).
-export([handle_cast/2]).
-export([handle_info/2]).
-export([terminate/2]).
-export([code_change/3]).

-record(state, {
    table_mod :: module()
}).

%% API.

%% gen_server.

init([TableMod]) ->
    erlang:process_flag(trap_exit, true),
    TableMod:create_table(),
    {ok, #state{
        table_mod = TableMod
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

%% Internal Functions
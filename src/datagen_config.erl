-module(datagen_config).
-export([
    get_db_path/0
]).

get_db_path() ->
    get_value(db_path, "data.db").

%% Internal Functions

get_value(Key) ->
    application:get_env(datagen, Key).

get_value(Key, Default) ->
    case get_value(Key) of
        undefined -> Default;
        {ok, Value} -> Value
    end.
-module(datagen_schema).
-export([
    parse_schema/1,
    parse_schema_file/1
]).

-type table_name() :: atom().
-type field_name() :: binary().
-type field_type() :: integer | string | float | boolean.
-type attribute() :: key | {reference, table_name(), field_name()}.

-include("datagen_schema.hrl").

-type field() :: #datagen_schema_field{}.
-type table() :: #datagen_schema_table{}.
-type schema() :: list(table()).

-type error_reason() :: {lexer_error, term()}
                      | {parse_error, term()}
                      | {duplicate_table, table_name()}
                      | invalid_schema
                      | {duplicate_field, table_name(), field_name()}
                      | {multiple_auto_increments, table_name(), field_name()}
                      | {invalid_fields, table_name()}
                      | {multiple_keys, table_name()}
                      | {bad_reference, {source, table_name()}, {target, table_name()}}
                      | {bad_reference, {source, table_name()}, {target, {table_name(), field_name()}}}
                      | {unknown_attribute, table_name(), field_name(), term()}.

-export_type([
    table_name/0,
    field_name/0,
    field_type/0,
    attribute/0,
    field/0,
    table/0,
    schema/0,
    error_reason/0
]).

-spec parse_schema(SchemaText :: string()) -> {ok, schema()} | {error, error_reason()}.
parse_schema(SchemaText) when is_list(SchemaText) ->
    case datagen_schema_lexer:string(SchemaText) of
        {ok, Tokens, _} ->
            parse_tokens(Tokens);
        {error, Reason, _} ->
            {error, {lexer_error, Reason}}
    end.

-spec parse_schema_file(Filename :: iodata()) -> {ok, schema()} | {error, error_reason()}.
parse_schema_file(Filename) ->
    Ret =
        case file:open(Filename, [read, raw]) of
            {ok, IODevice} ->
                parse_schema_file_(IODevice, 1, []);
            Err = {error, _} ->
                Err
        end,
    case Ret of
        {ok, Tokens} ->
            parse_tokens(Tokens);
        {error, _} ->
            Ret
    end.

%% Internal Functions

parse_schema_file_(IODevice, LNum, Acc) ->
    Ret =
        case file:read_line(IODevice) of
            eof ->
                eof;
            {ok, Line} ->
                datagen_schema_lexer:string(Line, LNum);
            Err = {error, _} ->
                Err
        end,
    case Ret of
        eof ->
            file:close(IODevice),
            {ok, lists:flatten(lists:reverse(Acc))};
        {ok, Tokens, _} ->
            parse_schema_file_(IODevice, LNum+1, [Tokens|Acc]);
        {error, Reason, _} ->
            file:close(IODevice),
            {error, {lexer_error, Reason}}
    end.

parse_tokens(Tokens) ->
    case datagen_schema_parser:parse(Tokens) of
        Ok = {ok, _} ->
            Ok;
        {error, Reason} ->
            {error, {parse_error, Reason}}
    end.
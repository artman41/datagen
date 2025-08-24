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
-type schema() :: #datagen_schema{}.
-type schemas() :: list(schema()).

-type error_reason() :: {lexer_error, term()}
                      | {parse_error, term()}
                      | {duplicate_table, table_name()}
                      | invalid_schema
                      | {duplicate_field, table_name(), field_name()}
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
    schema/0,
    schemas/0,
    error_reason/0
]).

-spec parse_schema(SchemaText :: string()) -> {ok, schemas()} | {error, error_reason()}.
parse_schema(SchemaText) when is_list(SchemaText) ->
    case datagen_schema_lexer:string(SchemaText) of
        {ok, Tokens, _} ->
            parse_tokens(Tokens);
        {error, Reason, _} ->
            {error, {lexer_error, Reason}}
    end.

-spec parse_schema_file(Filename :: iodata()) -> {ok, schemas()} | {error, error_reason()}.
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
        {ok, ParsedSchemas} ->
            validate_schemas(ParsedSchemas);
        {error, Reason} ->
            {error, {parse_error, Reason}}
    end.

validate_schemas(Schemas) when is_list(Schemas) ->
    try 
        validate_schema_(Schemas, sets:new()),
        {ok, Schemas}
    catch throw:Reason ->
        {error, Reason}
    end.

validate_schema_([], _) ->
    ok;
validate_schema_([#datagen_schema{name = TableName, fields = Fields}|Tail], Seen0) ->
    ElemTable = {table, TableName},
    case sets:is_element(ElemTable, Seen0) of
        true ->
            throw({duplicate_table, TableName});
        false ->
            Seen1 = sets:add_element(ElemTable, Seen0),
            Seen2 = validate_fields(Fields, TableName, Seen1),
            validate_schema_(Tail, Seen2)
    end;
validate_schema_(_, _) ->
    throw(invalid_schema).

validate_fields([], _, Seen) ->
    Seen;
validate_fields([#datagen_schema_field{name = FieldName, attributes = Attributes}|Tail], TableName, Seen0) ->
    ElemField = {field, TableName, FieldName},
    case sets:is_element(ElemField, Seen0) of
        true ->
            throw({duplicate_field, TableName, FieldName});
        false ->
            Seen1 = sets:add_element(ElemField, Seen0),
            Seen2 = validate_attributes(Attributes, TableName, FieldName, Seen1),
            validate_fields(Tail, TableName, Seen2)
    end;
validate_fields(_, TableName, _) ->
    throw({invalid_fields, TableName}).

validate_attributes([], _TableName, _FieldName, Seen) ->
    Seen;
validate_attributes([key|Tail], TableName, FieldName, Seen0) ->
    KeyElem = {key, TableName},
    case sets:is_element(KeyElem, Seen0) of
        true ->
            throw({multiple_keys, TableName});
        false ->
            Seen1 = sets:add_element(KeyElem, Seen0),
            validate_attributes(Tail, TableName, FieldName, Seen1)
    end;
validate_attributes([{reference, TableName, _}|_], TableName, _, _) ->
    throw({bad_reference, {source, TableName}, {target, TableName}});
validate_attributes([{reference, RefTable, RefField}|Tail], TableName, FieldName, Seen0) ->
    case sets:is_element({table, RefTable}, Seen0) of
        false ->
            throw({bad_reference, {source, TableName}, {target, RefTable}});
        true ->
            case sets:is_element({field, RefTable, RefField}, Seen0) of
                false ->
                    throw({bad_reference, {source, TableName}, {target, {RefTable, RefField}}});
                true ->
                    validate_attributes(Tail, TableName, FieldName, Seen0)
            end 
    end;
validate_attributes([H|_], TableName, FieldName, _) ->
    throw({unknown_attribute, TableName, FieldName, H}).
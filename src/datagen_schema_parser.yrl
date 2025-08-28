Nonterminals
    schema 
    tables table 
    fields field 
    attributes attributes_intern attribute.

Terminals
    identifier member type attr '{' '}' '[' ']' '(' ')' ':' '.' ','.

Rootsymbol schema.

schema -> tables : schema_to_ast('$1').

tables -> table : ['$1'].
tables -> table tables : ['$1'|'$2'].

table -> identifier '{' fields '}' : to_table(unwrap('$1'), '$3').

fields -> field : ['$1'].
fields -> field fields : ['$1'|'$2'].

field -> attributes member ':' type : 
    to_schema_field(list_to_binary(atom_to_list(unwrap('$2'))), unwrap('$4'), '$1').

field -> member ':' type : 
    to_schema_field(list_to_binary(atom_to_list(unwrap('$1'))), unwrap('$3'), []).

attributes -> '[' attributes_intern ']' : '$2'.

attributes_intern -> attribute : ['$1'].
attributes_intern -> attribute ',' attributes_intern : ['$1'|'$3'].

attribute -> attr '(' identifier '.' member ')' : {unwrap('$1'), unwrap('$3'), atom_to_binary(unwrap('$5'))}.
attribute -> attr : unwrap('$1').

Erlang code.

-import(datagen_schema_ast, [to_ast/1]).
-include("datagen_schema.hrl").

to_table(TableName, Fields) ->
    #datagen_schema_table{name = TableName, fields = Fields}.

to_schema_field(Name, Type, Attributes) -> 
    #datagen_schema_field{name = Name, type = Type, attributes = Attributes}.

unwrap({_,_,V}) -> V.

schema_to_ast(Schema) ->
    case validate_tables(Schema) of
        ok ->
            [to_ast(Table) || Table <- Schema];
        {error, Reason} ->
            erlang:error(Reason)
    end.

validate_tables(Schema) when is_list(Schema) ->
    try 
        validate_tables_(Schema, sets:new()),
        ok
    catch throw:Reason ->
        {error, Reason}
    end.

validate_tables_([], _) ->
    ok;
validate_tables_([#datagen_schema_table{name = TableName, fields = Fields}|Tail], Seen0) ->
    ElemTable = {table, TableName},
    case sets:is_element(ElemTable, Seen0) of
        true ->
            throw({duplicate_table, TableName});
        false ->
            Seen1 = sets:add_element(ElemTable, Seen0),
            Seen2 = validate_fields(Fields, TableName, Seen1),
            validate_tables_(Tail, Seen2)
    end;
validate_tables_(_, _) ->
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
Nonterminals
    schema 
    tables table 
    fields field 
    attributes attributes_intern attribute.

Terminals
    identifier member type attr '{' '}' '[' ']' '(' ')' ':' '.' ','.

Rootsymbol schema.

schema -> tables : '$1'.

tables -> table : ['$1'].
tables -> table tables : ['$1'|'$2'].

table -> identifier '{' fields '}' : to_schema(unwrap('$1'), '$3').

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

-include("datagen_schema.hrl").

to_schema(TableName, Fields) ->
    #datagen_schema{name = TableName, fields = Fields}.

to_schema_field(Name, Type, Attributes) -> 
    #datagen_schema_field{name = Name, type = Type, attributes = Attributes}.

unwrap({_,_,V}) -> V.

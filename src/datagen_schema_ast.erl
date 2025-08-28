-module(datagen_schema_ast).

-include("datagen_schema.hrl").
-include_lib("syntax_tools/include/merl.hrl").

-compile({inline, [
    table_to_ast/1
]}).

-export([to_ast/1]).

to_ast(Table = #datagen_schema_table{}) ->
    table_to_ast(Table).

table_to_ast(#datagen_schema_table{name = Name, fields = Fields}) ->
    {Exports0,  Code} = fields_to_ast(Fields),
    Exports1 = [
        {name, 0}, 
        {child_spec, 0}, 
        {start_link, 0} 
    | Exports0],
    lists:flatten([
        ?Q("-module('Table." ++ atom_to_list(Name) ++ "')."),
        ?Q(lists:flatten([
            "-export([", 
            string:join([io_lib:format("~p/~b", [F,A]) || {F,A} <- Exports1],","), 
            "])."
        ])),
        ?Q("name() -> '" ++ atom_to_list(Name) ++ "'."),
        ?Q("
            child_spec() ->
                #{
                    id => ?MODULE,
                    start => {?MODULE, start_link, []},
                    restart => permanent,
                    shutdown => 5000,
                    type => worker
                }.
        "),
        ?Q("start_link() -> gen_server:start_link(datagen_table_srv, [?MODULE], [])."),
        Code
    ]).

fields_to_ast(Fields) ->
    Exports0 = [{fields, 0}, {field_attrs, 1}, {create_table, 0}],
    Code0 = [
        ?Q(lists:flatten(["fields() -> ", io_lib:print([{Name, Type} || #datagen_schema_field{name = Name, type = Type} <- Fields]) ++ "."])),
        ?Q(string:join([
            lists:flatten(["field_attrs(", io_lib:print(Name), ") -> ", io_lib:print(Attrs)])
        || #datagen_schema_field{name = Name, attributes = Attrs} <- Fields], ";") ++ "."),
        ?Q("
            create_table() ->
                esqlite3:q(datagen_app:get_conn(), [
                    \"CREATE TABLE \", name(), 
                    \" (\",
                    fields_to_sql(fields()),
                    \"id INTEGER PRIMARY KEY\",
                    \" )\"
                ]).

            fields_to_sql([H | Tail]) ->
                [
                    field_to_sql(H) |
                    [[\", \", field_to_sql(Field)] || Field <- Tail]
                ].

            field_to_sql({Name, Type}) ->
                Attributes = field_attrs(Name),
                NameStr =
                    case lists:keymember(reference, 1, Attributes) of
                        true ->
                            [\"FOREIGN KEY (\", Name, \")\"];
                        false ->
                            Name
                    end,
                [NameStr, \" \", type_to_sql(Type), \" \", attributes_to_sql(Attributes)].

            type_to_sql(integer) -> \"INTEGER\";
            type_to_sql(string) -> \"TEXT\";
            type_to_sql(float) -> \"REAL\";
            type_to_sql(boolean) -> \"INTEGER\".

            attributes_to_sql([]) -> [];
            attributes_to_sql([key | Tail]) ->
                [\"PRIMARY KEY \" | attributes_to_sql(Tail)];
            attributes_to_sql([{reference, Table, Field} | Tail]) ->
                [\" REFERENCES \", atom_to_list(Table), \"(\", Field, \")\" | attributes_to_sql(Tail)].
        ")
    ],
    {Exports0, Code0}.
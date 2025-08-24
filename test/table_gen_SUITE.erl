-module(table_gen_SUITE).

-compile(export_all).

-include_lib("datagen/src/datagen_schema.hrl").

-include_lib("common_test/include/ct.hrl").
-include_lib("stdlib/include/assert.hrl").

%%--------------------------------------------------------------------
%% CT callbacks
%%--------------------------------------------------------------------

all() ->
    [
        {group, file_processing}
    ].

groups() ->
    [
        {file_processing, [
            'file_processing - simple_data',
            'file_processing - complex_data',
            'file_processing - unknown_attribute',
            'file_processing - unknown_type',
            'file_processing - bad_reference_table',
            'file_processing - bad_reference_member',
            'file_processing - bad_reference_self',
            'file_processing - multiple_keys',
            'file_processing - duplicate_fields'
        ]}
    ].

init_per_suite(Config) ->
    Config.

end_per_suite(_Config) ->
    ok.

init_per_testcase(_TestCase, Config) ->
    Config.

end_per_testcase(_TestCase, _Config) ->
    ok.

%%--------------------------------------------------------------------
%% Test cases
%%--------------------------------------------------------------------

'file_processing - simple_data'(Config) ->
    DataDir = ?config(data_dir, Config),
    SchemaFilePath = filename:join(DataDir, "simple_data.schema"),
    Expected = {ok, [
        #datagen_schema{name = 'Table', fields = [
            #datagen_schema_field{name = <<"field">>, type = string, attributes = []}
        ]}
    ]},
    try ?assertEqual(Expected, datagen_schema:parse_schema_file(SchemaFilePath))
    catch C:R:S ->
        ct:pal("Failed with error ~p~n~300p~n", [{C,R}, S]),
        erlang:raise(C, R, S)
    end.

'file_processing - complex_data'(Config) ->
    DataDir = ?config(data_dir, Config),
    SchemaFilePath = filename:join(DataDir, "complex_data.schema"),
    Expected = {ok, [
        #datagen_schema{name = 'Type', fields = [
            #datagen_schema_field{name = <<"id">>, type = integer, attributes = [key]},
            #datagen_schema_field{name = <<"name">>, type = string, attributes = []}
        ]},
        #datagen_schema{name = 'Data', fields = [
            #datagen_schema_field{name = <<"id">>, type = integer, attributes = [key]},
            #datagen_schema_field{name = <<"typeId">>, type = integer, attributes = [{reference, 'Type', <<"id">>}]},
            #datagen_schema_field{name = <<"description">>, type = string, attributes = []},
            #datagen_schema_field{name = <<"value">>, type = float, attributes = []},
            #datagen_schema_field{name = <<"isEnabled">>, type = boolean, attributes = []}
        ]}
    ]},
    try ?assertEqual(Expected, datagen_schema:parse_schema_file(SchemaFilePath))
    catch C:R:S ->
        ct:pal("Failed with error ~p~n~300p~n", [{C,R}, S]),
        erlang:raise(C, R, S)
    end.

'file_processing - unknown_attribute'(Config) ->
    DataDir = ?config(data_dir, Config),
    SchemaFilePath = filename:join(DataDir, "unknown_attr.schema"),
    Expected = {error, {parse_error, {2,datagen_schema_parser, ["syntax error before: ", ["'UnknownAttribute'"]]}}},
    try ?assertEqual(Expected, datagen_schema:parse_schema_file(SchemaFilePath))
    catch C:R:S ->
        ct:pal("Failed with error ~p~n~300p~n", [{C,R}, S]),
        erlang:raise(C, R, S)
    end.

'file_processing - unknown_type'(Config) ->
    DataDir = ?config(data_dir, Config),
    SchemaFilePath = filename:join(DataDir, "unknown_type.schema"),
    Expected = {error, {parse_error, {2, datagen_schema_parser, ["syntax error before: ", ["unknown_type"]]}}},
    try ?assertEqual(Expected, datagen_schema:parse_schema_file(SchemaFilePath))
    catch C:R:S ->
        ct:pal("Failed with error ~p~n~300p~n", [{C,R}, S]),
        erlang:raise(C, R, S)
    end.

'file_processing - bad_reference_table'(Config) ->
    DataDir = ?config(data_dir, Config),
    SchemaFilePath = filename:join(DataDir, "bad_reference_table.schema"),
    Expected = {error, {bad_reference, {source, 'Table'}, {target, 'BadTable'}}},
    try ?assertEqual(Expected, datagen_schema:parse_schema_file(SchemaFilePath))
    catch C:R:S ->
        ct:pal("Failed with error ~p~n~300p~n", [{C,R}, S]),
        erlang:raise(C, R, S)
    end.

'file_processing - bad_reference_member'(Config) ->
    DataDir = ?config(data_dir, Config),
    SchemaFilePath = filename:join(DataDir, "bad_reference_member.schema"),
    Expected = {error, {bad_reference, {source, 'Table2'}, {target, {'Table1', <<"badMember">>}}}},
    try ?assertEqual(Expected, datagen_schema:parse_schema_file(SchemaFilePath))
    catch C:R:S ->
        ct:pal("Failed with error ~p~n~300p~n", [{C,R}, S]),
        erlang:raise(C, R, S)
    end.

'file_processing - bad_reference_self'(Config) ->
    DataDir = ?config(data_dir, Config),
    SchemaFilePath = filename:join(DataDir, "bad_reference_self.schema"),
    Expected = {error, {bad_reference, {source, 'Table'}, {target, 'Table'}}},
    try ?assertEqual(Expected, datagen_schema:parse_schema_file(SchemaFilePath))
    catch C:R:S ->
        ct:pal("Failed with error ~p~n~300p~n", [{C,R}, S]),
        erlang:raise(C, R, S)
    end.

'file_processing - multiple_keys'(Config) ->
    DataDir = ?config(data_dir, Config),
    SchemaFilePath = filename:join(DataDir, "multiple_keys.schema"),
    Expected = {error, {multiple_keys, 'Table'}},
    try ?assertEqual(Expected, datagen_schema:parse_schema_file(SchemaFilePath))
    catch C:R:S ->
        ct:pal("Failed with error ~p~n~300p~n", [{C,R}, S]),
        erlang:raise(C, R, S)
    end.

'file_processing - duplicate_fields'(Config) ->
    DataDir = ?config(data_dir, Config),
    SchemaFilePath = filename:join(DataDir, "duplicate_fields.schema"),
    Expected = {error, {duplicate_field, 'Table', <<"id">>}},
    try ?assertEqual(Expected, datagen_schema:parse_schema_file(SchemaFilePath))
    catch C:R:S ->
        ct:pal("Failed with error ~p~n~300p~n", [{C,R}, S]),
        erlang:raise(C, R, S)
    end.
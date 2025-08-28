-ifndef(DATAGEN_SCHEMA_HRL).
-define(DATAGEN_SCHEMA_HRL, 1).

-record(datagen_schema_field, {
    name :: datagen_schema:field_name(), 
    type :: datagen_schema:field_type(), 
    attributes :: list(datagen_schema:attribute())
}).

-record(datagen_schema_table, {
    name :: datagen_schema:table_name(),
    fields :: list(datagen_schema:field())
}).

-endif.
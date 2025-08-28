PROJECT = datagen
PROJECT_DESCRIPTION = New project
PROJECT_VERSION = 0.1.0

SP = 4

DEPS = esqlite3

ERLC_OPTS = +debug_info +warn_unused_vars +warn_unused_import +warn_shadow_vars +warn_export_all +warn_obsolete_guard +warn_unused_functions +warn_unused_record +warn_deprecated_function

dep_esqlite3 = git https://github.com/mmzeeman/esqlite.git 490c09d7a07140c372cada109b2b21d2fa26216c

include erlang.mk

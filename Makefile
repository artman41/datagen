PROJECT = datagen
PROJECT_DESCRIPTION = New project
PROJECT_VERSION = 0.1.0

DEPS = esqlite

dep_esqlite = git https://github.com/mmzeeman/esqlite.git 490c09d

include erlang.mk

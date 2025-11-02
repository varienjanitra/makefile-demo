CC := gcc
CFLAGS := --std=c23 -O2 -Wall -Werror -Wpedantic -Wextra

### Project Directory Definition
SRC_PATH := src
BUILD_PATH := build
DIST_PATH := ${BUILD_PATH}/dist
OBJ_PATH := ${BUILD_PATH}/obj

### Main Executable Source File Path Definition
EXECUTABLE_NAME := app
EXECUTABLE := ${DIST_PATH}/${EXECUTABLE_NAME}

### Modules Source File Path Definition
## App Module
APP_SRCS_DIR = ${SRC_PATH}/app
APP_SRCS = app.c
APP_OBJS_DIR = ${OBJ_PATH}/app
APP_OBJS = $(patsubst %.c, ${APP_OBJS_DIR}/%.o, ${APP_SRCS})

LIBS_NAME = ${UI_LIB_NAME}
LIBS = ${UI_LIB}

## UI Module
UI_LIB_NAME := ui
UI_LIB_FILE := lib${UI_LIB_NAME}.so
UI_LIB := ${DIST_PATH}/${UI_LIB_FILE}
UI_MODULE_CFLAGS := ${CFLAGS} -fPIC

UI_SRCS_DIR = ${SRC_PATH}/modules/ui
UI_SRCS = ui.c
UI_OBJS_DIR = ${OBJ_PATH}/modules/ui
UI_OBJS = $(patsubst %.c, ${UI_OBJS_DIR}/%.o, ${UI_SRCS})

### Main Executable Build Implementation Definition
## Main Executable
all: app

app: ${EXECUTABLE}

${EXECUTABLE}: ${APP_OBJS} ${LIBS}
	@echo "--- Compiling Final Executable ${EXECUTABLE_NAME} ---"
	@mkdir -p ${DIST_PATH} 
	$(CC) $^ $(CFLAGS) -L${DIST_PATH} -l${UI_LIB_NAME} -o $@

## Shared Libraries
# UI Module
${UI_LIB}: ${UI_OBJS}
	@echo "--- Creating Dynamic Library ${UI_LIB_FILE} ---"
	@mkdir -p ${DIST_PATH}
	$(CC) -shared $^ -o $@

## Object Files
# APP Module
${APP_OBJS}: ${APP_OBJS_DIR}/%.o: ${APP_SRCS_DIR}/%.c
	@echo "--- Compiling APP_OBJS ---"
	@mkdir -p ${APP_OBJS_DIR}
	$(CC) $(CFLAGS) -c $< -o $@

# UI Module
${UI_OBJS}: ${UI_OBJS_DIR}/%.o: ${UI_SRCS_DIR}/%.c
	@echo "--- Compiling UI_OBJS ---"
	@mkdir -p ${UI_OBJS_DIR}
	$(CC) $(UI_MODULE_CFLAGS) -c $< -o $@

### Execution Syntax
run: app
	@echo "--- Running ${EXECUTABLE_NAME} ---"
	@LD_LIBRARY_PATH=${DIST_PATH}:$$LD_LIBRARY_PATH ./${EXECUTABLE}
	@echo "----------------------------"

### Build Files Cleanup
clean:
	@echo "--- Cleaning Build Files ---"
	rm -rf ${BUILD_PATH}

.PHONY: all clean app run
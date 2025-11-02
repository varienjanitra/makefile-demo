#include "../include/ui_module.h"

#include <stdio.h>
#include <string.h>

static bool terminate_loop = false;

typedef void (*command_handler)(void *data);
typedef struct {
	const char *command;
	command_handler function;
} command_map;

static void handle_cmd_test(void *data)
{
	int *input_data = (int *)data;
	printf("Invoked test_cmd. You passed this data: %i\n", *input_data);
}

static void handle_cmd_quit([[maybe_unused]]void *data)
{
	printf("\"quit\" command received. Shutting down CLI...\n");
	terminate_loop = true;
}

command_map command_lookup_table[] = {
	{ "test", handle_cmd_test },
	{ "quit", handle_cmd_quit },
	{ nullptr, nullptr }
};

static void execute_command(char *command, void *data) {
	for (int i = 0; command_lookup_table[i].command != nullptr; i++) {
		if (strcmp(command_lookup_table[i].command, command) == 0) {
			command_lookup_table[i].function(data);
			return;
		}
	}

	printf("Unknown command: \"%s\"\n", command);
}

static void flush_stdin(void)
{
	int c;
	while ((c = getchar()) != '\n' && c != EOF);
}

static void cli_get_user_input(char *input_line_buffer, const size_t buffer_size)
{
	if (fgets(input_line_buffer, buffer_size, stdin) == NULL) {
		*input_line_buffer = '\0';
		return;
	}

	size_t input_length = strlen(input_line_buffer);

	if (input_length == buffer_size - 1 && input_line_buffer[input_length - 1] != '\n') {
		printf("WARNING: your input was larger than buffer %zu and was truncated\n", buffer_size);
		flush_stdin();
	}

	if (input_length > 0 && input_line_buffer[input_length - 1] == '\n')
		input_line_buffer[input_length - 1] = '\0';
}

void execute_ui_main_loop()
{
	int test_data = 69420;
	constexpr int buffer_size = 256;
	char input_line_buffer[buffer_size];

	do {
		printf(">> ");
		cli_get_user_input(input_line_buffer, buffer_size);

		if (input_line_buffer[0] == '\0') {
			printf("Input was empty\n");
			continue;
		}

		execute_command(input_line_buffer, &test_data);
		
		if (strcmp(input_line_buffer, "quit") == 0) {
			terminate_loop = true;
		}

	} while (terminate_loop == false);
}
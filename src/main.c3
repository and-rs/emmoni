module true_damage;
import read;
import write;
import err;

import std::collections::maybe;
import std::collections::list;
import std::collections::object;
import std::io;
import std::os;
import std::encoding::json;
import std::time;

excuse EMPTY_TODO_FILE;
enum TodoState {
	NOT_STARTED,
	IN_PROGRESS,
	DONE,
}

struct Todo {
	TodoState state;
	String description;
}

struct TodoContents {
	time::DateTime date;
	Todo[] todos;
}

struct TodoContainer {
	Maybe{TodoContents} contents;
	File file;
}

fn Todo read_todo_input() {
	io::print("Add Todo: ");
	String input = io::treadline()!!;
	return (Todo){ .description = input, .state = TodoState.NOT_STARTED };
}

fn void render_todo(Todo todo) {
	String result;
	switch (todo.state) {
		case NOT_STARTED:
			result = string::format(tmem, "- [ ] %s", todo.description);
		case IN_PROGRESS:
			result = string::format(tmem, "- [~] %s", todo.description);
		case DONE:
			result = string::format(tmem, "- [x] %s", todo.description);
	}
	io::printfn("%s", result);
}

fn void display_todo_file(Path filename) {
	TodoContainer container = read::read_todo_file(filename);
	defer container.file.close();
	if (container.contents.has_value == false) {
		err::exit_case("The todo file is empty, please write one.");
	}

	TodoContents state = container.contents.value;
	io::printfn("%s/%s\n", state.date.month, state.date.day);
	foreach (i, todo : state.todos) {
		render_todo(todo);
	}
}

fn int main(String[] args) {
	Path state_filepath = "todo_state.json";

	if (args.len == 1) {
		err::exit_case("Please provide the `read` or `write` flag.");
	}

	switch (args[1]){
		case "write":
			Todo result = read_todo_input();
			write::write_todo_file(state_filepath, result);
			display_todo_file(state_filepath);
		case "read":
			display_todo_file(state_filepath);
	}

	return 0;
}

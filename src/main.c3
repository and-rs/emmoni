module emmoni;
import read;
import write;
import err;

import std::math::random;
import std::collections::maybe;
import std::collections::list;
import std::collections::object;
import std::io;
import std::os;
import std::encoding::json;
import std::time;

const String RED    = "\e[31m";
const String GREEN  = "\e[32m";
const String YELLOW = "\e[33m";
const String BLUE   = "\e[34m";
const String BOLD   = "\e[1m";
const String RESET  = "\e[0m";

enum TodoState {
	NOT_STARTED,
	IN_PROGRESS,
	DONE,
}

struct Todo {
	TodoState state;
	time::DateTime date;
	String description;
	String id;
}

struct TodoContainer {
	Maybe{Todo[]} contents;
	File file;
}

fn Todo read_todo_input() {
	io::print("Add Todo: ");
	String input      = io::treadline()!!;
	String characters = "1234567890qwertyuiopasdfghjklzxcvbnm";
	DString triple_id;

	for (int i = 0; i < 3; i += 1) {
		triple_id.append(characters[rand_in_range(0, characters.len)]);
	};

	return (Todo){
		.date = datetime::now(),
		.description = input,
		.state = TodoState.NOT_STARTED,
		.id = triple_id.tcopy_str(),
	};
}

fn void render_todo(Todo todo) {
	DString result;
	String checklist_indicator;
	String formatted_date = string::format(
		tmem,
		"(%s/%s %s:%s) (%s%s%s) ",
		todo.date.month.abbrev,
		todo.date.day,
		todo.date.hour,
		todo.date.min,
		GREEN,
		todo.id,
		RESET,
	);

	switch (todo.state) {
		case NOT_STARTED:
			checklist_indicator = "- [ ] ";
		case IN_PROGRESS:
			checklist_indicator = "- [~] ";
		case DONE:
			checklist_indicator = "- [x] ";
	}

	String[] setup = { checklist_indicator, formatted_date, todo.description };
	foreach (i, word : setup) {
		result.append(word);
	}
	io::printfn("%s", result);
}

fn void display_todo_file(Path filename) {
	TodoContainer container = read::read_todo_file(filename);
	defer container.file.close();
	if (container.contents.has_value == false) {
		err::exit_case("The todo file is empty, please write one.");
	}

	Todo[] state = container.contents.value;
	foreach (i, todo : state) {
		render_todo(todo);
	}
}

fn sz find_todo(Path filename, String id) {
	TodoContainer todos = read::read_todo_file(filename);
	foreach (i, todo : todos.contents.value) {
		if (todo.id == id) {
			render_todo(todo);
			return i;
		}
	}
	err::exit_case("Todo id was not found.");
}

fn int main(String[] args) {
	Path state_filepath = "todo_state.json";

	if (args.len == 1) {
		err::exit_case("Please provide the `read`, `write` or `remove` flag.");
	}

	switch (args[1]){
		case "write":
			Todo result = read_todo_input();
			write::add_todo(state_filepath, result);
			display_todo_file(state_filepath);
		case "read":
			display_todo_file(state_filepath);
		case "remove":
			if (args.len < 1) {
				err::exit_case("Please provide the todo id.");
			}
			write::remove_todo(state_filepath, find_todo(state_filepath, args[2]));
	}

	return 0;
}

module write;
import emmoni;
import read;
import log;

import std::encoding::json;
import std::time::datetime;
import std::io::file;
import std::collections::list;
import std::io::path;

macro void execute_todo_operation(op, Path filename, ...) {
	TodoContainer state       = read::read_todo_file(filename);
	List{Todo} temp_todo_list = {};
	temp_todo_list.init_with_array(tmem, state.contents.value);
	defer temp_todo_list.free();

	op(&temp_todo_list, ...$vaarg);

	Todo[] dest           = (Todo[])temp_todo_list.to_array(tmem);
	String json_container = json::marshal(tmem, dest);
	state.file.reopen(filename, mode: "w+")!!;
	io::fprintf(&state.file, json_container)!!;
	state.file.close();
}

fn void add(List{Todo}* todo_list, Todo todo) {
	todo_list.push(todo);
}

fn void remove(List{Todo}* todo_list, sz todo_id) {
	Todo old_todo = todo_list.get(todo_id);
	todo_list.remove_at(todo_id);
	log::notify("Success removing `%s` at index `%s`", old_todo.description, todo_id);
}

fn void edit(List{Todo}* todo_list, String desc, sz old_i) {
	Todo old_todo    = todo_list.get(old_i);
	String desc_copy = desc.tcopy();
	todo_list.set(
		old_i,
		(Todo){
			.id = old_todo.id,
			.date = old_todo.date,
			.state = old_todo.state,
			.description = desc,
		}
	);
	log::notify("Success editing `%s` to `%s`", old_todo.id, desc_copy);
}

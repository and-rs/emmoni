module write;
import true_damage;
import read;

import std::encoding::json;
import std::time::datetime;
import std::io::file;
import std::collections::list;
import std::io::path;

fn void write_todo_file(Path path, Todo todo) {
	TodoContainer state = read::read_todo_file(path);

	List{Todo} temp_todo_list = {};
	temp_todo_list.init_with_array(tmem, state.contents.value.todos);
	defer temp_todo_list.free();
	temp_todo_list.push(todo);

	TodoContents dest     = (TodoContents){ .date = datetime::now(), .todos = temp_todo_list.to_array(tmem) };
	String json_container = json::marshal(tmem, dest);

	state.file.reopen(path, mode: "w+")!!;
	io::fprintf(&state.file, json_container)!!;
	state.file.close();
}

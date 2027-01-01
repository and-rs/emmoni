module write;
import emmoni;
import read;

import std::encoding::json;
import std::time::datetime;
import std::io::file;
import std::collections::list;
import std::io::path;

fn void add_todo(Path path, Todo todo) {
	TodoContainer state = read::read_todo_file(path);

	List{Todo} temp_todo_list = {};
	temp_todo_list.init_with_array(tmem, state.contents.value);
	defer temp_todo_list.free();
	temp_todo_list.push(todo);

	Todo[] dest           = (Todo[])temp_todo_list.to_array(tmem);
	String json_container = json::marshal(tmem, dest);

	state.file.reopen(path, mode: "w+")!!;
	io::fprintf(&state.file, json_container)!!;
	state.file.close();
}

fn void remove_todo(Path path, sz todo_id) {
	TodoContainer state = read::read_todo_file(path);

	List{Todo} temp_todo_list = {};
	temp_todo_list.init_with_array(tmem, state.contents.value);
	defer temp_todo_list.free();

	temp_todo_list.remove_at(todo_id);
	Todo[] dest           = (Todo[])temp_todo_list.to_array(tmem);
	String json_container = json::marshal(tmem, dest);

	state.file.reopen(path, mode: "w+")!!;
	io::fprintf(&state.file, json_container)!!;
	state.file.close();
}

module read;
import err;
import true_damage;

import std::encoding::json;
import std::collections::object;
import std::io::file;
import std::io::path;

fn TodoContainer read_todo_file(Path filename) {
	File file = file::open(filename, mode: "rb")!!;

	long len = file.size()!!;
	if (len > sz::max) {
		err::exit_case("Out of space when reading the todo file.");
	}

	char* data = alloc::malloc_try(tmem, (sz)len)!!;
	defer catch alloc::free(tmem, data);

	char[] file_contents = io::read_buffer_to_end(file, data[:len])!!;
	if (!file_contents) {
		return (TodoContainer){ .file = file, .contents.has_value = false };
	}

	object::Object* json_todo_contents = json::parse(tmem, (String)file_contents)!!;
	TodoContents marshalled_contents   = object::unmarshal{TodoContents}(tmem, json_todo_contents)!!;

	return (TodoContainer){
		.contents.value = marshalled_contents,
		.contents.has_value = true,
		.file = file,
	};
}

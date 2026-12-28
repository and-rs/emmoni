module read;
import err;
import emmoni;

import std::encoding::json;
import std::collections::object;
import std::io::file;
import std::io::path;

fn TodoContainer read_todo_file(Path filename) {
	File? file = file::open(filename, mode: "rb+");

	if (catch err = file) {
		if (err == io::FILE_NOT_FOUND) {
			File new_file = file::open(filename, mode: "w")!!;
			return (TodoContainer){ .file = new_file, .contents.has_value = false };
		}
		err::exit_case(err.description);
	}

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

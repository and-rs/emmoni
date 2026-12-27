module true_damage;
import std::io;
import std::os;
import std::encoding::json;

enum TodoState
{
	NOT_STARTED,
	IN_PROGRESS,
	DONE,
}

struct Todo
{
	TodoState state;
	String description;
}

fn Todo read_todo_input()
{
	String? input = io::treadline();
	if (catch err = input)
	{
		io::printfn("exited.");
		os::exit(0);
	}
	return (Todo){ .description = input, .state = TodoState.NOT_STARTED };
}

fn String render_todo(Todo todo)
{
	String result;
	switch (todo.state)
	{
		case NOT_STARTED:
			result = string::format(tmem, "- [ ] %s", todo.description);
		case IN_PROGRESS:
			result = string::format(tmem, "- [~] %s", todo.description);
		case DONE:
			result = string::format(tmem, "- [x] %s", todo.description);
	}
	return result;
}

fn void write_todo_file()
{
	File? write = io::file::open_path((Path)"todo_state.json", "w");
	if (catch err = write)
	{
		return;
	}
}

fn int main(String[] args)
{
	Todo result            = read_todo_input();
	String rendered_result = render_todo(result);
	String json_result     = json::marshal(tmem, result);
	write_todo_file();

	io::printfn("json->\n%s\n", json_result);
	io::printfn("rendered->\n%s\n", rendered_result);
	return 0;
}

module true_damage;
import std::collections::object;
import std::io;
import std::os;
import std::encoding::json;
import std::time;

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

struct TodoContainer
{
	time::DateTime date;
	Todo[] todos;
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

fn void write_todo_file(Path path, Todo todo)
{
	File? todo_file = file::open_path(path, "w");
	defer (void)todo_file.close();
	if (catch err = todo_file)
	{
		return;
	}

	TodoContainer container = { .date = datetime::now(), .todos = { todo } };
	String json_container   = json::marshal(tmem, container);
	io::fprintf(&todo_file, json_container)!!;
}

fn void render_todo(Todo todo)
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
	io::printfn("%s", result);
}

fn void display_todo_file(Path path)
{
	char[] todo_file                = file::load(tmem, path)!!;
	object::Object* json_todo_state = json::parse(tmem, (String)todo_file)!!;
	TodoContainer typed_state       = object::unmarshal{TodoContainer}(tmem, json_todo_state)!!;

	io::printfn("%s/%s\n", typed_state.date.month, typed_state.date.day);

	foreach (i, todo : typed_state.todos)
	{
		render_todo(todo);
	}
}

fn int main(String[] args)
{
	Path state = "todo_state.json";

	if (args.len == 1)
	{
		io::printfn("Please provide the `read` or `write` flag.");
		return 1;
	}

	switch (args[1])
	{
		case "write":
			Todo result = read_todo_input();
			write_todo_file(state, result);
		case "read":
			display_todo_file(state);
	}

	return 0;
}

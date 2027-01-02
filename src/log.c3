module log;
import emmoni;
import std::io;
import std::os;

fn void exit_case(String msg) @noreturn {
	io::eprintfn(
		"%sx> Emmoni has failed: %s%s",
		emmoni::RED,
		msg,
		emmoni::RESET,
	);
	os::exit(1);
}

fn void notify(String msg, args...) {
	io::eprintfn(
		"%s>> Notify: %s%s",
		emmoni::BLUE,
		string::format(tmem, msg, ...args),
		emmoni::RESET,
	);
}

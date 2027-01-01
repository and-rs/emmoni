module err;
import std::io;
import std::os;

fn void exit_case(String msg) @noreturn {
	io::eprintfn("-> Emmoni has failed: %s", msg);
	os::exit(1);
}

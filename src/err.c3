module err;
import std::io;
import std::os;

fn void exit_case(String msg) {
	io::eprintfn("True Damage has failed: %s", msg);
	os::exit(1);
}

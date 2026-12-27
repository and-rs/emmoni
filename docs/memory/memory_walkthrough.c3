module memory_walkthrough;

import std::io;
import std::core::mem;

fn void set_first(int[] borrowed)
{
    borrowed[0] = 99;
}

fn void main()
{
    int original = 10;
    int copy = original;
    int* original_ref = &original;
    *original_ref = 20;
    io::printn(original);
    io::printn(copy);

    int[3] numbers = { 1, 2, 3 };
    set_first(numbers[..]);
    io::printn(numbers[0]);

    int* owned = mem::new(int);
    defer free(owned);
    *owned = 42;
    io::printn(*owned);

    @pool()
    {
        int* scratch = mem::tnew(int);
        *scratch = 7;
        io::printn(*scratch);
    };
}

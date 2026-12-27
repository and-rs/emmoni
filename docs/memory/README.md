# Memory field guide

## Read in this order

1. **[Pointers and Memory](pointers-and-memory.pdf)** — Nick Parlante's illustrated Stanford guide. Start with pointers and local memory; come back to reference parameters and heap ownership when a function needs to modify or return data. The examples are mostly C, but the diagrams transfer. ([PDF mirror](https://fizalihsan.github.io/technology/PointersAndMemory.pdf))
2. **[OSTEP: Memory API](memory-api.pdf)** — the short practical chapter on allocating and freeing memory. The common-errors section is useful when tracking down leaks, invalid frees, or reads from uninitialized storage. ([Source](https://pages.cs.wisc.edu/~remzi/OSTEP/vm-api.pdf))
3. **[OSTEP: Free-Space Management](free-space-management.pdf)** — read when you want to understand the allocator itself: splitting blocks, merging neighbors, and fragmentation. ([Source](https://pages.cs.wisc.edu/~remzi/OSTEP/vm-freespace.pdf))

For exact C3 behavior, see the local manual on [arrays and slices](../c3/language-common/arrays/index.html), [memory management](../c3/language-common/memory/index.html), and [defer](../c3/language-common/defer/index.html).

## Desk reference

| Ask | Look for |
| --- | --- |
| **Where does this live?** | A local, caller-provided storage, a heap allocation, or a temporary pool. A local pointer can refer to heap memory; the pointer and its target have separate lifetimes. |
| **Who owns it?** | The caller, the callee, a container, or a pool. An owner handles cleanup. A borrowed pointer or slice gives access for a limited time and normally has no cleanup duty. Make transfers explicit at the function boundary. |
| **Who else can access it?** | Copying a pointer or slice normally copies the reference, not the data. Writes through one alias are visible through another. A value copy can still contain pointers to shared data. |
| **What invalidates it?** | Leaving the local's scope, freeing the allocation, resetting the pool, or moving a growable buffer. After an operation that may move a buffer, reacquire pointers and slices from the owner. |

**When you need to manipulate bytes:** Use a slice or carry an explicit length. Check bounds and initialization before reading. Pointer arithmetic typically steps in elements of the pointed-to type; use a byte view for byte offsets. A cast changes how the compiler treats an address; it doesn't allocate space, realign it, or decode data. For a file or network format, decode fields from bytes using the format's byte order.

**Pick storage by lifetime:** Use a local for work that ends with the scope, a caller-provided buffer when the caller already owns suitable storage, a heap allocation when the result needs an independent lifetime, and a pool when many pieces of scratch data can expire together. Use the same allocator family for allocation and release. In C3, `defer` makes cleanup visible next to the allocation.

## Try it in C3

Before running [`memory_walkthrough.c3`](memory_walkthrough.c3), draw boxes for the data and arrows for the pointers and slices. Predict the output, then run this from the project root:

```sh
c3c compile-run docs/memory/memory_walkthrough.c3 --output-dir build --build-dir build
```

1. **Copy vs. alias.** Why does changing `original` through `original_ref` leave `copy` alone? Change `original_ref` to point to `copy` instead and predict both values.
2. **Borrow vs. own.** Why does `set_first` change the caller's array? Rewrite it to return a modified `int[3]` value. Check that the original array is untouched if you don't assign the returned value back.
3. **Lifetime.** Mark the exact point when each allocation expires. Suppose the caller needs the scratch value after the pool closes. Try copying the `int` out before the closing brace. Explain why copying the pointer would fail.

<details>
<summary>Check your reasoning</summary>

The unmodified output is `20`, `10`, `99`, `42`, `7`, one number per line. The alias points at the original variable; the value copy has its own storage. The slice passed to `set_first` points into the caller's array, whereas an `int[3]` passed and returned by value is a separate array. The heap allocation is freed when the deferred call runs on return from `main`. The scratch allocation expires when its pool closes. Copying the `int` preserves the value; copying its address leaves a dangling pointer.

</details>

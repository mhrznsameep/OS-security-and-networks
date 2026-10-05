# Lab 4 – Data Types and Process Memory Layout

This lab is about how the OS stores a program's data in memory. I checked the size of data types and looked at where different variables live in memory. All programs were written in C and run on Ubuntu.

---

## Task 1 – Sizes of Data Types

**What I did**

I wrote a program that prints `sizeof()` for common data types. These are the results on my 64-bit system:

| Type | Size |
|---|---|
| char | 1 byte |
| int | 4 bytes |
| float | 4 bytes |
| double | 8 bytes |
| long | 8 bytes |
| unsigned int | 4 bytes |
| long long | 8 bytes |

**What I learned**

- The C standard only says a `long` is at least as big as an `int`. It does not give an exact size.
- On 32-bit systems a `long` is usually 4 bytes. On 64-bit systems it is 8 bytes.
- The 8-byte size lets it hold a full 64-bit memory address. This matters for pointers and large file offsets.

---

## Task 2 – Memory Layout of a Process

**What I did**

I wrote a program with different kinds of variables and printed the address of each one:

- a global variable with a value (`global_var = 150`)
- a global variable with no value (`bss_var`)
- a local variable (`local_var`)
- a static variable (`local_static`)
- a pointer and heap memory from `malloc()`

I also fixed two compile errors along the way: a typo in the `gcc` command and a missing `()` after `main`.

**What I learned**

- Global and static variables have low addresses (Data/BSS area). Mine started with `0x6253...`.
- Local variables and pointers are on the **stack**. Their addresses are much higher (`0x7fff...`).
- Memory from `malloc()` is on the **heap**.
- Linux keeps the stack and heap far apart so they can grow toward each other without overlapping.
- Compiler errors point to the exact line, so reading them carefully makes fixing them easy.

---

## Task 3 – Heap Memory and Pointers

**What I did**

I used `malloc()` to get space for one `int` and stored the value `30` in it. I printed the address of the pointer, the heap address, and the stored value.

**What I learned**

- The pointer variable itself lives on the **stack**.
- The data it points to lives on the **heap**.
- Heap memory should be given back with `free()`.

### Knowledge Check (short answers)

**What is a data type?**
It tells the compiler and OS how many bytes to use, how to read those bytes, and which operations are allowed.

**What are the memory segments?**
Text, Data, BSS, Heap, and Stack.

**Data vs BSS?**
Data holds global/static variables that have a starting value. BSS holds ones without a value. The OS fills BSS with zeros when the program loads, which keeps the executable file smaller.

**Why is text low and stack high?**
Text at the bottom can be read-only and shared between processes. The stack at the top can grow downward toward the heap, so both have room.

**What happens to stack memory when a function returns?**
The stack pointer moves back and the memory counts as free. The old data is not erased until it is overwritten. No `free()` is needed.

**How does the OS keep processes apart?**
Each process has its own page table. The MMU uses it to turn virtual addresses into physical ones. If a process uses an address that is not mapped, a page fault happens and the OS stops the process.

---

## Summary

I learned that data types decide how much memory is used, and that the OS splits a process's memory into Text, Data, BSS, Heap, and Stack. Each part has a clear job, and virtual memory keeps every process safe from the others.

# OS Lab – Getting Started with C and GCC

This lab is about writing, compiling, and running C programs on Ubuntu. I also learned the steps GCC takes to turn C code into a program, and how a program returns an exit status to the OS.

---

## Part A – Concept Questions

**1. What does `#include` do?**
It is a preprocessor command. It copies the contents of a header file into the source code before compiling. This gives access to functions, macros, and constants from libraries.

**2. What are the four stages of compilation?**

1. **Preprocessing** – expands headers and macros.
2. **Compiling** – turns C code into assembly.
3. **Assembling** – turns assembly into machine code.
4. **Linking** – joins object files and libraries into one executable.

**3. What does the return value of `main` mean?**
`return 0` means the program ran without errors. A non-zero value means an error happened. The number can show which kind of error it was.

**4. How do I run only one stage with GCC?**

- Preprocess only: `gcc -E hello.c -o hello.i`
- Assembly only: `gcc -S hello.i -o hello.s`
- Object file only: `gcc -c hello.s -o hello.o`

**5. Why is C called a compiled language?**
All the source code is translated into machine code before the program runs, which gives a standalone executable. Compiled programs run faster. Interpreted languages like Python read and run the code line by line, so they are slower but need no compile step.

---

## Part B – Tasks

### Task 1 – Set Up GCC and Hello World

**What I did**

I installed GCC and checked it with `gcc --version`. Then I wrote `hello.c` with `nano`, compiled it with `gcc hello.c -o hello`, and ran it with `./hello`.

**What I learned**

- The basic flow is: write code, compile, run.
- `-o` sets the name of the output file.

### Task 2 – Hello World and the Newline

**What I did**

I wrote a Hello World program and ran it. I checked its exit status with `echo $?`.

**What I learned**

- I typed `/n` instead of `\n`, so the text `/n` printed on screen instead of starting a new line. The correct newline is a backslash: `\n`.
- The exit status was `0`, so the program ran fine even though the output looked wrong.

### Task 3 – Reading a Number

**What I did**

I wrote a program that asks for a number with `scanf` and prints it back with `printf`. I entered `1` and checked `echo $?`.

**What I learned**

- `scanf("%i", &number)` stores keyboard input in a variable. The `&` gives the variable's address.
- The exit status was `0` because the program ended with `return 0`.

### Task 4 – The Four Compilation Stages

**What I did**

I ran each stage by hand and used `ls -1` to check the file each one made:

```
gcc -E hello.c -o hello.i
gcc -S hello.i -o hello.s
gcc -c hello.s -o hello.o
gcc hello.o -o hello
```

**What I learned**

- Each stage makes its own file: `.i`, `.s`, `.o`, and then the final program.
- `gcc hello.c -o hello` does all four stages in one command.

### Task 5 – Custom Exit Status

**What I did**

I changed the program to `return 50;`, compiled it, ran it, and checked `echo $?`.

**What I learned**

- The shell showed `50`, so the number returned from `main` is exactly what the OS passes back.
- Exit codes let scripts and other programs know whether a program worked.

---

## Summary

I can now write, compile, and run C programs in Linux. I understand what happens at each compile stage, and how `return` values become exit codes that the OS and shell can read.

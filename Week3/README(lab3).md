# Lab 3 – OS Processes and Resources

This lab shows how a program talks to the Linux kernel. I worked with process IDs, running time, exit codes, and input/output streams. All programs were written in C and run on Ubuntu.

---

## Task 1 – A Long-Running Process

**What I did**

I wrote a C program that prints "I am starting...", waits 30 seconds using `sleep(1)` inside a loop, then prints "I am finished". I compiled it with `gcc hello.c -o hello` and ran it. I used `ps aux | grep hello` to look for the process.

**What I learned**

- `sleep()` keeps a process alive for a set time.
- Adding `&` runs the program in the background, so I can keep using the terminal.
- `ps aux` lists running processes. I must run it while the program is still running, or it will not show up.
- Real servers keep processes running for a long time in the same way.

---

## Task 2 – Process ID and Parent ID

**What I did**

I used `getpid()` and `getppid()` to print the program's own PID and its parent's PID. The program then slept for 20 seconds. I ran it in the background and checked it with `ps -p <PID> -o pid,ppid,cmd`.

**What I learned**

- Every process has its own PID.
- Every process also has a parent. For my program, the parent was the shell (terminal).
- The `ps` command lets me confirm that the kernel sees the same numbers my program printed.

---

## Task 3 – Exit Codes

**What I did**

I wrote a program that asks for a number. If the number is positive, it prints "Success" and returns 0. Otherwise it prints "Failure" and returns 1. I tested it with `5` and `-10`. After each run, I checked the result with `echo $?`.

**What I learned**

- A program gives feedback to the OS through its exit code.
- `0` means success. Any other number means an error.
- `$?` in the shell holds the exit code of the last command.
- Scripts use exit codes to decide what to do next.

---

## Task 4 – Standard Input and Output

**What I did**

I wrote a program that asks for a name using `scanf` and then prints "Hello <name>! Welcome" using `printf`. I entered the name "rob" to test it.

**What I learned**

- `scanf` reads from **stdin** (the keyboard).
- `printf` writes to **stdout** (the screen).
- The OS hides the real devices behind these streams, so my program does not need to know about the hardware.
- `%s` in `scanf` reads only one word, and stops at a space.

---

## Summary

This lab linked OS theory to real practice on Linux:

- Process management (PID and parent PID)
- Resource monitoring (`ps`, background jobs)
- Exit status (`return` and `$?`)
- Input and output abstraction (stdin and stdout)

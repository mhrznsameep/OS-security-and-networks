# Lab 5 and Lab 6 – C Functions, fork() and wait()

**Lab 5** is about the four ways to write a function in C. **Lab 6** is about making child processes with `fork()` and waiting for them with `wait()`. All programs were written in C and run on Ubuntu.

I compiled each program like this:

```
gcc -g code1.c -o code1
./code1
```

---

# Lab 5 – Four Types of C Functions

A function can take inputs or not, and it can give back a value or not. That gives four types.

## Type 1 – No arguments, no return value

```c
#include <stdio.h>

void print_something(void) {
    printf("No arguments and No return!\n");
}

int main(void) {
    print_something();
    return 0;
}
```

**Output:** `No arguments and No return!`

The function only does a job (prints a message). It takes nothing and gives nothing back.

## Type 2 – No arguments, with a return value

```c
#include <stdio.h>

int get_fixed_number(void) {
    return 42;
}

int main(void) {
    int n = get_fixed_number();
    printf("Got: %d\n", n);
    return 0;
}
```

**Output:** `Got: 42`

The function takes nothing but gives back a number. `main` saves it in `n` and prints it.

## Type 3 – With arguments, no return value

```c
#include <stdio.h>

void print_sum(int a, int b) {
    printf("Sum is: %d\n", a + b);
}

int main(void) {
    print_sum(5, 3);
    return 0;
}
```

**Output:** `Sum is: 8`

The function gets two inputs and prints the result itself. It gives nothing back.

## Type 4 – With arguments, with a return value

```c
#include <stdio.h>

int add(int a, int b) {
    return a + b;
}

int main(void) {
    int result = add(5, 3);
    printf("Result: %d\n", result);
    return 0;
}
```

**Output:** `Result: 8`

The function gets two inputs and gives back the sum. `main` decides what to do with it.

## Summary of Lab 5

| Type | Inputs | Gives back | Example | Output |
|---|---|---|---|---|
| 1 | No | No | `print_something()` | `No arguments and No return!` |
| 2 | No | Yes | `get_fixed_number()` | `Got: 42` |
| 3 | Yes | No | `print_sum(5, 3)` | `Sum is: 8` |
| 4 | Yes | Yes | `add(5, 3)` | `Result: 8` |

## What I learned in Lab 5

- **`void` return type:** the function gives nothing back. You just call it.
- **`(void)` vs `()`:** `(void)` means "no inputs". It is safer, because the compiler can check the call.
- **`return`:** it sends one value back and ends the function right there.
- **Pass by value:** in `add(5, 3)`, the numbers are copied into `a` and `b`. Changing them inside the function does not change the originals in `main`.
- **Using the result:** in Types 2 and 4, `main` saves the returned value in a variable (`n` or `result`).
- **Doing vs giving:** Types 1 and 3 only do something (print). Types 2 and 4 hand back a result that can be used again.
- **Choosing a type:** all four work. I pick one by asking if the function needs input, gives output, or both.

---

# Lab 6 – Creating Processes with fork()

## What the program does

`lab6.c` makes **three child processes**. Each child does one small sum. The parent waits for all three, then prints a final message.

| Child | Sum |
|---|---|
| Child 1 | 10 + 5 = 15 |
| Child 2 | 50 + 25 = 75 |
| Child 3 | 100 + 200 = 300 |

## The code

```c
#include <stdio.h>
#include <unistd.h>
#include <sys/wait.h>

void calculate_sum(int a, int b, int id) {
    int total = a + b;
    printf("[Child Process %d] Math: %d + %d = %d\n", id, a, b, total);
}

int main(void) {
    pid_t pid1, pid2, pid3;

    printf("[Parent Process] Forking children to perform parallel calculations...\n\n");

    /* Process 1: 10 + 5 */
    pid1 = fork();
    if (pid1 == 0) {
        calculate_sum(10, 5, 1);
        return 0;
    }

    /* Process 2: 50 + 25 */
    pid2 = fork();
    if (pid2 == 0) {
        calculate_sum(50, 25, 2);
        return 0;
    }

    /* Process 3: 100 + 200 */
    pid3 = fork();
    if (pid3 == 0) {
        calculate_sum(100, 200, 3);
        return 0;
    }

    /* Parent waits for all three children */
    wait(NULL);
    wait(NULL);
    wait(NULL);

    printf("\n[Parent Process] All children finished their work. Exiting.\n");
    return 0;
}
```

## Output

```
[Parent Process] Forking children to perform parallel calculations...

[Child Process 1] Math: 10 + 5 = 15
[Child Process 2] Math: 50 + 25 = 75
[Child Process 3] Math: 100 + 200 = 300

[Parent Process] All children finished their work. Exiting.
```

I ran it three times. The first two runs printed Child 1, 2, 3 in order. The third run printed **Child 2, Child 1, Child 3**. The parent's last message was always last.

## How it works

- **Process creation:** `fork()` makes a new child that is a copy of the parent. It returns `0` in the child. So `if (pid == 0)` tells me which process is running.
- **Why exactly 3 children:** each child does its sum and then runs `return 0`. So it never reaches the next `fork()`. Only the parent keeps forking.
- **Waiting:** the parent calls `wait(NULL)` three times, once for each child. The final message prints only after all three have finished.

## Question: does the output always come in order?

**No.** The CPU scheduler decides which process runs first, and the children run on their own. Each job is very short, so the order is *usually* 1, 2, 3. But my third run printed 2, 1, 3. The order is not guaranteed, so my code must not depend on it.

The parent's last message always comes last, because of `wait()`.

## Note on output buffering

- On a **terminal**, the first message prints once, as expected.
- If the output goes to a **file or pipe**, the first message can print **several times**. The text is still waiting in the buffer when `fork()` copies the process, so each child gets its own copy and prints it too.

I tested this with `./lab6 > out.txt`. The "Forking children" line appeared **4 times**, once for the parent and once for each child.

The fix is to flush the buffer before the first `fork()`:

```c
printf("[Parent Process] Forking children to perform parallel calculations...\n\n");
fflush(stdout);
```

## What I learned in Lab 6

- `fork()` makes a separate copy of a process.
- `wait()` lets the parent wait for its children.
- The OS decides the order the children run in, so I should not depend on it.
- Buffered output can be copied by `fork()`, so I use `fflush(stdout)` before forking when output may go to a file.

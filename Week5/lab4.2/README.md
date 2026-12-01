# Lab 4.2 – Mapping Process Memory with GDB

This lab shows where a running program keeps its data. I use GDB to find the `.bss` section, the heap, and the stack, and to read raw values from memory.

## Files

| File | What it is |
|---|---|
| `demo.c` | The program from Listing 1 (I saved mine as `lab42.c`) |
| `lab.gdb` | All the GDB commands for Tasks B to E in one script |

---

## Fix for my first run

Most of my commands did not run. Here is why.

`info files` prints a long list, and GDB pauses it with this prompt:

```
--Type <RET> for more, q to quit, c to continue without paging--
```

I typed my next commands at that prompt. GDB used them as answers to the pause, so it **never ran them**. These were lost:

- `print &bss_global_var`
- `info proc mappings`
- `print stack_local_var`
- `print &stack_local_var`
- `x/4wx $sp`
- `print heap_ptr`

Only the last command, `x/lwd heap_ptr`, ran at a real `(gdb)` prompt. It printed `99`. Note that the PDF command is `x/1wd`. That is the **number one**, not the letter `l`. They look alike, so type it as `1`.

**Two ways to avoid this**

- Type `set pagination off` before `info files`. The list then prints in one go.
- Or press `c` at the `--Type <RET>` prompt to skip the pauses.

Also, `readelf -l` is a normal terminal command. Run it **outside** GDB, or inside GDB as `(gdb) shell readelf -l lab42`.

---

## How to run

**Task A – compile with debug symbols**

```
gcc -g lab42.c -o lab42
```

**Tasks B to E – by hand (best for screenshots)**

Start fresh, because the program already finished last time.

```
gdb ./lab42
(gdb) set pagination off
(gdb) break 23
(gdb) run
(gdb) info files
(gdb) print &bss_global_var
(gdb) info proc mappings
(gdb) print stack_local_var
(gdb) print &stack_local_var
(gdb) print $sp
(gdb) x/4wx $sp
(gdb) print heap_ptr
(gdb) x/1wd heap_ptr
(gdb) continue
(gdb) quit
```

I added `print $sp`. It shows where the `x/4wx $sp` dump starts, which makes the dump easy to read.

**The `readelf` step (normal terminal)**

```
readelf -l lab42
```

**Or run the GDB part all at once**

Put `lab.gdb` in the same folder as `lab42.c`, then run:

```
gdb -q -x lab.gdb ./lab42
```

To save a log for the report:

```
gdb -q -x lab.gdb ./lab42 > lab4_2_log.txt
```

---

## What the program does

- `bss_global_var` is a global with no starting value, so it goes in **`.bss`**.
- `stack_local_var = 42` is a local variable, so it goes on the **stack**.
- `malloc()` gives a block on the **heap**. `heap_ptr` points to it, and the block holds `99`.
- The program prints all three addresses, then reaches the breakpoint.

Line 23 is only a comment, so GDB moves the breakpoint to line 24. My GDB said: `Breakpoint 1 at 0x1277: file lab42.c, line 24.`

---

## My results

### Already captured in my first run

**Program output**

| Item | Address |
|---|---|
| BSS (global) | `0x555555558014` |
| Stack (local) | `0x7fffffffdcfc` |
| Heap (dynamic) | `0x555555559010` |

**Task C – `.bss` bounds from `info files`**

- `.bss`: `0x555555558010` – `0x555555558018`
- `&bss_global_var` = `0x555555558014`
- Check: `8010 ≤ 8014 < 8018`, so the variable is **inside** `.bss`.

**Task E – heap value**

- `x/1wd heap_ptr` gave `0x555555559010: 99`. The heap holds the value we stored.

### Still to capture (run the commands above again)

These commands were lost last time. Their outputs should look like this:

| Command | Expected output |
|---|---|
| `print &bss_global_var` | `(int *) 0x555555558014 <bss_global_var>` |
| `print stack_local_var` | `42` |
| `print &stack_local_var` | `(int *) 0x7fffffffdcfc` |
| `print heap_ptr` | `(int *) 0x555555559010` |
| `x/1wd heap_ptr` | `0x555555559010:  99` |

Those five follow from the addresses the program printed, so they should match your screen.

Two outputs depend on your machine, so read them from your own screen:

- `print $sp` and `x/4wx $sp` (the stack pointer and four words from it)
- `info proc mappings` (the `[heap]` and `[stack]` rows)

### Reading `x/4wx $sp`

`x/4wx $sp` dumps 4 words (16 bytes) starting at the stack pointer. Word 1 is at `$sp`, word 2 is at `$sp+4`, word 3 is at `$sp+8`, and word 4 is at `$sp+0xc`.

My variable is at `0x7fffffffdcfc`. If that address falls inside the dump (from `$sp` up to `$sp+0xf`), one of the four words is `0x0000002a`. That is **42** in hex. Which word it is depends on the distance from `$sp`.

---

## Report table (start and stop addresses)

| Region | Start | Stop | Size |
|---|---|---|---|
| `.bss` | `0x555555558010` | `0x555555558018` | 8 bytes |
| `[heap]` | *from `info proc mappings`* | *from `info proc mappings`* | |
| `[stack]` | *from `info proc mappings`* | *from `info proc mappings`* | |

Fill the heap and stack rows from your own screen. Two checks help you spot a wrong row:

- `heap_ptr` (`0x555555559010`) must fall inside the `[heap]` range.
- `&stack_local_var` (`0x7fffffffdcfc`) must fall inside the `[stack]` range.

---

## Comparing with `readelf -l`

`readelf -l lab42` shows the program headers. It prints small addresses, because the program is not loaded yet. GDB adds a base address of `0x555555554000`.

Look at the last `LOAD` segment, the one marked `RW`. It holds `.data` and `.bss`. On my test machine it started at `0x3d98` and had `MemSiz 0x280`, so it ended at `0x4018`. That matches your GDB map, where `.bss` ends at `0x555555558018`:

```
0x555555558018 − 0x555555554000 = 0x4018
```

Now check the variable:

```
0x555555558014 − 0x555555554000 = 0x4014
0x3d98 ≤ 0x4014 < 0x4018   →  inside the segment
```

Both tools agree. Also note that `MemSiz` is a bit bigger than `FileSiz`. The extra bytes are the `.bss`. It takes no space in the file, but the OS gives it zeroed memory when the program loads.

---

## Explaining `x/1wd`

`x` means "examine memory". The three letters after the slash are:

- **`1`** – the **count**. Show 1 unit.
- **`w`** – the **size**. A word, which is 4 bytes.
- **`d`** – the **format**. Show it as a signed **decimal** number.

So `x/1wd heap_ptr` reads one 4-byte word at the address in `heap_ptr` and prints it as a decimal. That is why it printed `99`.

---

## Post-lab questions

**1. Prove that the stack and heap move toward each other.**

Take these two numbers from `info proc mappings`:

- Heap end = the **End Addr** of `[heap]`
- Stack start = the **Start Addr** of `[stack]`

The gap between them is:

```
gap = stack_start − heap_end
```

You can get the answer in the terminal. Put your own numbers in:

```
printf '0x%x\n' $((0x7ffffffde000 - 0x55555557a000))
```

Worked example from my test machine (use your own numbers in the report):

```
gap = 0x7ffffffde000 − 0x55555557a000 = 0x2aaaaaa64000
```

Now see how each side moves:

- The **heap grows upward**. When the program asks for more memory, the heap end gets **bigger**.
- The **stack grows downward**. When functions go deeper, the stack start gets **smaller**.

So the heap end goes up, the stack start goes down, and the gap gets smaller. For example, if each side grows by `0x21000`:

```
new gap = 0x2aaaaaa64000 − 0x21000 − 0x21000 = 0x2aaaaaa22000
```

The new gap is smaller than the old one. This shows that they move toward each other.

**2. Same program in two terminals: same addresses or different?**

Normally the addresses are **different**. Linux uses **ASLR**, which places the program, heap, and stack at random spots each time it starts. (GDB turns ASLR off for its own runs, so inside GDB the addresses repeat. That is why my addresses always look the same in GDB.)

Even if two processes did show the **same** virtual address, they would **not** share memory. Each process has its own virtual address space and its own page table. The OS maps the same virtual address to **different physical memory** for each process. One process cannot read or change another process's memory. This is called **process isolation**.

---

## Lab report checklist

1. **Screenshots or logs:** compile, `break 23`, `run`, `info files`, `info proc mappings`, and all the Task E commands.
2. **Table:** `.bss`, `[heap]`, and `[stack]` with start and stop addresses.
3. **`readelf -l` screenshot** and the comparison above.
4. **`x/1wd` explanation:** count, size, and format.
5. **Post-lab answers** for the stack and heap, and for the two terminals.

---

## What I learned

- `.bss` holds uninitialized globals, the heap holds `malloc` memory, and the stack holds local variables.
- `info files` shows static sections, and `info proc mappings` shows the live heap and stack.
- `x` reads raw memory, and its letters control the count, size, and format.
- The heap grows up and the stack grows down, so they head toward each other.
- Each process has its own private address space.
- GDB treats anything typed at the `--Type <RET>` prompt as an answer to the pause. Use `set pagination off` first.

# Lab 4.1 – Auditing Text and Initialized Data Segments with GDB

This lab looks inside a compiled program. I use GDB to find where the code (`.text`), the constant strings (`.rodata`), and the initialized global data (`.data`) sit in memory.

## Files

| File | What it is |
|---|---|
| `demo2.c` | The program from Listing 1 (I saved mine as `lab4.c`) |
| `lab.gdb` | All the GDB commands for Tasks B to E in one script |

---

## Fix for my first run

In my first run, four commands failed. The reasons are simple:

| What I typed | Why it failed | What to do |
|---|---|---|
| `print &stack_local_var` | This variable is from **Lab 4.2**. It does not exist in `demo2.c`. | Use `print &data_global_var` |
| `print heap_ptr` | Also from **Lab 4.2**. | Use `print text_string_literal` |
| `x/lwd heap_ptr` | Lab 4.2 command, and `l` should be the number `1`. | Not needed in this lab |
| `continnue` | Typing mistake. | `continue` |

`x/4wx $sp` did run, but it is a Lab 4.2 command. It only shows stack memory, so it is not part of this lab.

I also never ran the Task D commands (`x/wx`, `print text_string_literal`, `x/s`, `print &text_string_literal`). Those are the ones to run now.

---

## How to run

**Task A – compile with debug symbols**

```
gcc -g lab4.c -o lab4
```

**Tasks B to E – by hand (best for screenshots)**

Start fresh, because the program already finished last time.

```
gdb ./lab4
(gdb) set pagination off
(gdb) break 22
(gdb) run
(gdb) info files
(gdb) print &data_global_var
(gdb) x/wx &data_global_var
(gdb) x/4xb &data_global_var
(gdb) print text_string_literal
(gdb) x/s text_string_literal
(gdb) print &text_string_literal
(gdb) continue
(gdb) quit
```

`set pagination off` removes the "Type <RET> for more" pauses, so `info files` prints in one go.

**Or all at once with the script**

Put `lab.gdb` in the same folder as `lab4.c`, then run:

```
gdb -q -x lab.gdb ./lab4
```

To save a log for the report:

```
gdb -q -x lab.gdb ./lab4 > lab4_1_log.txt
```

I added `x/4xb &data_global_var`. The PDF does not have it, but you need it for the byte order question.

---

## What the program does

- `data_global_var = 0x12345678` is an initialized global, so it goes in `.data`.
- `" Text_Segment_Verification"` is a constant string, so it goes in `.rodata`.
- `check_execution()` is code, so it goes in `.text`.
- `main()` prints the address of each one, then runs `check_execution()`.

---

## My results (from my own run, x86-64)

**Program output**

| Item | Address |
|---|---|
| Data (global initialized) | `0x555555558010` |
| Text string (ROData) | `0x555555556008` |
| Text code (function) | `0x555555555169` |

**Section map from `info files`**

| Section | Start | Stop |
|---|---|---|
| `.text` | `0x555555555080` | `0x55555555520f` |
| `.rodata` | `0x555555556000` | `0x5555555560e8` |
| `.data` | `0x555555558000` | `0x555555558020` |
| `.bss` | `0x555555558020` | `0x555555558028` |

**Task D output**

Your screen must show these. My test run on the same addresses gave:

```
(gdb) print &data_global_var
$1 = (int *) 0x555555558010 <data_global_var>
(gdb) x/wx &data_global_var
0x555555558010 <data_global_var>:	0x12345678
(gdb) x/4xb &data_global_var
0x555555558010 <data_global_var>:	0x78	0x56	0x34	0x12
(gdb) print text_string_literal
$2 = 0x555555556008 " Text_Segment_Verification"
(gdb) x/s text_string_literal
0x555555556008:	" Text_Segment_Verification"
(gdb) print &text_string_literal
$3 = (const char **) 0x555555558018 <text_string_literal>
```

Your first three addresses matched mine exactly, so these should match. Check them against your own screen before you paste them into the report.

---

## Answers to the verification questions

### Task B

1. **Architecture:** x86-64 (64-bit Intel/AMD). The clue is the library path `/usr/lib/x86_64-linux-gnu/libthread_db.so.1`, and GDB says it was built for `x86_64-linux-gnu`.
2. **Global data address:** `0x555555558010`.
3. **Which is lower?** The function is at `0x555555555169`. The data is at `0x555555558010`. So the **Text (code) block sits lower**.
4. **Why line 23?** Line 22 is only a comment, so it has no code. GDB moves the breakpoint to the next line with code. It said: `Breakpoint 1 at 0x11f9: file lab4.c, line 23.`

### Task C

1. **`elf64-x86-64`:** `64` means a 64-bit file with 8-byte addresses. `x86-64` is the Intel/AMD 64-bit platform. The name does not say "little", but x86-64 always stores bytes in little-endian order. (The ARM sample in the PDF says `littleaarch64`, which spells it out.)
2. **`.text`:** `0x555555555080` to `0x55555555520f`. The function is at `0x555555555169`. Since `5080 ≤ 5169 < 520f`, it is **inside**.
3. **`.rodata`:** `0x555555556000` to `0x5555555560e8`. The string is at `0x555555556008`. Since `6000 ≤ 6008 < 60e8`, it is **inside**.
4. **`.data`:** `0x555555558000` to `0x555555558020`. The variable is at `0x555555558010`. Since `8000 ≤ 8010 < 8020`, it is **inside**.
5. **`.data` vs `.bss`:** `.data` is `…8000–8020` and `.bss` is `…8020–8028`. So **`.data` is lower**, and `.bss` comes right after it.

### Task D

1. `x/wx &data_global_var` prints `0x12345678`. That looks the same as the source code. This is because `x/wx` reads the 4 bytes as **one word**, and GDB joins them using the machine's byte order. So this command alone does not show the real byte order.

   `x/4xb &data_global_var` prints the bytes one by one:

   ```
   0x78  0x56  0x34  0x12
   ```

   The lowest address holds the **smallest** byte (`0x78`). That is **little-endian**.

2. Another thing to notice: `&text_string_literal` is `0x555555558018`, which is inside `.data`. The **pointer** lives in `.data`, but the **text it points to** (`0x555555556008`) lives in `.rodata`.

### Task E

`continue` lets the program finish. It prints "Ready for Text/Data segment inspection!" and then `[Inferior 1 (process …) exited normally]`. `quit` leaves GDB.

---

## Lab report checklist

1. **Screenshots or logs:** compile, `break 22`, `run`, `info files`, and all the Task D commands.
2. **Section table:** the table above (`.text`, `.rodata`, `.data`).
3. **Byte order:** the source says `0x12345678`. `x/wx` also shows `0x12345678`. `x/4xb` shows `78 56 34 12`. This is the reverse order, so the system is little-endian.

---

## Post-lab questions

**1. Little-endian or big-endian?**
Little-endian. The source code says `0x12345678`, but memory holds the bytes as `78 56 34 12`, with the smallest byte first.

**2. Why keep `.text` and `.rodata` apart if both are read-only?**
They look the same, but they are used differently.

- **Different permissions.** `.text` pages are *read + execute*. `.rodata` pages are *read only*, with no execute. If constants were next to code, a data page could become runnable. That is a security risk. Keeping them apart lets the OS block running code from data pages.
- **Different caches.** The CPU fetches instructions through the **I-cache** and reads data through the **D-cache**. Code is read in a straight line, while constants are read at random. Keeping them in separate pages keeps each cache cleaner and faster.
- **Different paging.** Each memory page has one set of permission bits. Code and constants need different bits, so they must be on different pages.

---

## What I learned

- Code, constants, and global data live in different sections, each with its own address range.
- `info files` shows the section map, and `print` and `x` let me check that each address falls inside the right section.
- `x/wx` shows a value, but `x/4xb` shows the real byte order in memory.
- GDB moves a breakpoint from a comment line to the next line of code.
- Each lab has its own variable names. Commands from Lab 4.2 do not work on the Lab 4.1 program.

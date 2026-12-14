# Lab 2.1 – The C Standard Library, Linking, readelf and ldd

This lab shows how a C program connects to the C Standard Library. I wrote a small program, looked at the headers and library files, built a static and a dynamic version, and inspected both with `readelf` and `ldd`.

## Setup

```
mkdir lab2 && cd lab2
mkdir screenshots
sudo apt update && sudo apt install -y gcc libc6-dev binutils
```

---

## 1. The program (`procinfo.c`)

**What I did**

I wrote a program that prints its own process ID, its parent's process ID, and the current time. I compiled it with `gcc -g procinfo.c -o procinfo` and ran it with `./procinfo`.

**Library functions used**

| Function | Header |
|---|---|
| `getpid()`, `getppid()` | `<unistd.h>` |
| `time()`, `localtime()`, `asctime()` | `<time.h>` |
| `printf()` | `<stdio.h>` |

All of these are code from the C library (libc).

**Output**

```
=== Process Information ===
My Process ID (PID): 54771
Parent Process ID: 54734
Current Time: Mon Dec 14 05:52:16 2026
Executable Path: /proc/self/exe
```

The last line is only text that the program prints. It does not look the path up.

---

## 2. The C Standard Library has two halves

**Headers (declarations only)**

I found the header files in `/usr/include/`:

```
ls /usr/include/stdio.h /usr/include/unistd.h
grep "getpid" /usr/include/unistd.h | head -2
```

The `grep` showed the line `extern __pid_t getpid (void) __THROW;`. A header only says **that** a function exists and what it looks like. It does not hold the code.

**Precompiled libraries (the real code)**

```
ls /lib/x86_64-linux-gnu/libc.so*
ls /usr/lib/x86_64-linux-gnu/libc.a
```

- `libc.so.6` is the **shared** library (`.so`).
- `libc.a` is the **static** library (`.a`).

**Summary**

| Part | Contains | Location |
|---|---|---|
| Headers (`.h`) | Declarations, prototypes, macros | `/usr/include/` |
| Static library (`.a`) | Precompiled object code in an archive | `/usr/lib/` |
| Shared library (`.so`) | Precompiled position-independent code | `/lib/` |

---

## 3. Static vs dynamic linking

**What I did**

```
gcc -static procinfo.c -o procinfo_static
gcc procinfo.c -o procinfo_dynamic
ls -lh procinfo_static procinfo_dynamic
```

**Result**

| Build | Size |
|---|---|
| `procinfo_dynamic` | 16K |
| `procinfo_static` | 961K |

**What I learned**

- **Static linking** copies the library code into the program. The file is much bigger, but it carries everything it needs.
- **Dynamic linking** only keeps a reference to `libc.so.6`. The file is small, and the library is loaded when the program runs.
- Shared libraries can be used by many programs at once, so memory is saved.

---

## 4. Inspecting with `readelf`

### 4.1 ELF header: `readelf -h procinfo_dynamic`

| Field | Value | Meaning |
|---|---|---|
| Magic | `7f 45 4c 46 ...` | Starts with `ELF`, so it is an ELF file |
| Class | ELF64 | 64-bit program |
| Data | 2's complement, little endian | Byte order of the CPU |
| Type | DYN (Position-Independent Executable) | Can be loaded at any address |
| Machine | Advanced Micro Devices X86-64 | Built for an x86-64 CPU |
| Entry point | `0x1140` | Where execution starts |
| Program headers | 14 | |
| Section headers | 31 | |

### 4.2 Program headers: `readelf -l procinfo_dynamic`

- **INTERP:** `/lib64/ld-linux-x86-64.so.2`. This is the **dynamic linker**. It must run first to load the shared libraries.
- **LOAD segments:** four of them.
  - `R` (read only), for headers and similar data
  - `R E` (read and execute), for the **code**
  - `R` (read only), for constants
  - `RW` (read and write), for the **data**
- **GNU_STACK:** flags `RW`. The stack is readable and writable but **not executable**. This is the safe setting. `RWE` would be a risk.

### 4.3 Dynamic section: `readelf -d procinfo_dynamic`

- **NEEDED:** `Shared library: [libc.so.6]`. This library is loaded before `main()` runs.
- **FLAGS:** `BIND_NOW`, and `FLAGS_1` shows `NOW PIE`. This means all symbols are resolved at start, and the program is position independent.

---

## 5. Tracing dependencies with `ldd`

```
ldd procinfo_dynamic
ldd procinfo_static
```

**Dynamic build**

```
linux-vdso.so.1
libc.so.6 => /usr/lib/x86_64-linux-gnu/libc.so.6
/lib64/ld-linux-x86-64.so.2
```

**Static build**

```
not a dynamic executable
```

The dynamic program needs `libc.so.6` and the dynamic linker. The static program needs no shared libraries, so `ldd` says it is not a dynamic executable.

---

## 6. Command reference

| Command | Look for | Meaning |
|---|---|---|
| `readelf -h <file>` | Type, Machine | Is it a valid program for this CPU? |
| `readelf -l <file>` | INTERP | The dynamic linker that must run first |
| `readelf -l <file>` | GNU_STACK | `RW` = secure stack, `RWE` = executable stack |
| `readelf -l <file>` | LOAD flags | `R E` = code, `R` = read-only data, `RW` = data |
| `readelf -d <file>` | NEEDED | Shared libraries loaded before `main()` |
| `ldd <file>` | Full output | Paths of the required `.so` files |
| `ldd <file>` | "not a dynamic executable" | The program is statically linked |

---

## 7. Knowledge check

**1. What is the difference between a header file and a shared library?**
A header file (`.h`) holds only declarations (prototypes, macros, types), and the compiler uses it. A shared library (`.so`) holds the compiled machine code and is loaded when the program runs.

**2. What are static and dynamic linking?**
Static linking copies the needed code from `.a` files into the program at compile time. The result is a large, self-contained file. Dynamic linking keeps only references to `.so` files. The dynamic linker loads them at run time. The result is a small file that shares libraries in memory.

**3. What is the ELF header, and which commands check headers?**
The ELF header is the first structure in an ELF file. It stores the magic number, the class (32 or 64-bit), the byte order, the type (EXEC or DYN), the target machine, and the entry point.

```
readelf -h <file>   # ELF header
readelf -l <file>   # program headers
readelf -d <file>   # dynamic section
```

---

## Conclusion

A C program that uses `printf`, `getpid` and `time` links to the C Standard Library. The library has two parts: headers in `/usr/include/` that declare the functions, and precompiled code in `/lib/` and `/usr/lib/` that runs them.

The static build was much larger (961K against 16K) because it carries libc inside it. The dynamic build depends on `libc.so.6` at run time. `readelf` showed the ELF header, program headers and dynamic section. `ldd` showed where each shared library is loaded from.

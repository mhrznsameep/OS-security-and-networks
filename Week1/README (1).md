# Lab 1 – Linux Basics

This lab is my first step into Linux. I worked in an Ubuntu virtual machine (VirtualBox on Windows). I practised file commands, installed software with APT, and wrote and ran a small C program.

---

## Task 1 – Essential File Commands

**What I did**

- Moved around the filesystem with `cd`, `pwd`, and `ls`.
- Made a working folder with `mkdir linux_lab`.
- Created `greeting.txt` with `nano` and read it with `cat`.
- Copied a file with `cp`, renamed it with `mv`, and deleted it with `rm`.
- Made a folder and removed it with `mkdir` and `rmdir`.
- Checked file permissions with `ls -l`.

**What I learned**

- These few commands are enough to manage files from the terminal.
- `cp` makes a copy, while `mv` moves or renames the same file.
- `rm` deletes a file for good. There is no recycle bin.
- `ls -l` shows who can read, write, or run each file.

---

## Task 2 – APT Package Management

**What I did**

- Updated the package list with `sudo apt update`.
- Installed the GCC compiler and build tools with `sudo apt install build-essential`.
- Checked the install with `gcc --version`.
- Looked for packages with `apt search python3`.

**What I learned**

- APT is the tool Ubuntu uses to install and update software.
- `apt update` refreshes the list of available packages. It does not install anything.
- `sudo` gives the admin rights that installing software needs.
- `gcc --version` is a quick way to confirm a tool is installed.

---

## Task 3 – Compile and Run a C Program

**What I did**

- Wrote `hello.c` with `nano`. It prints a greeting and adds two numbers.
- Compiled it with `gcc hello.c -o hello_program`.
- Ran it with `./hello_program`.
- Compiled again with `gcc -Wall` to turn on warnings.
- Changed `a = 10` to `a = 20`, recompiled, and ran it again. The output changed to "Sum of 20 and 5 is 25".

**What I learned**

- The basic flow is: write, compile, run.
- `-o` chooses the name of the program.
- `./` tells the shell to run a program from the current folder.
- `-Wall` shows warnings that can catch mistakes early.
- After any change to the source code, I must compile again to see the new result.

---

## Task 4 – Cleanup and Check

**What I did**

- Listed the final files with `ls -lh`.
- Showed the final C code with `cat`.
- Deleted the whole lab folder with `rm -rf ~/linux_lab`.
- Ran `ls` again to confirm it was gone.

**What I learned**

- `ls -lh` shows file sizes in an easy-to-read form.
- `rm -rf` removes a folder and everything inside it without asking, so I must use it carefully.
- It is good practice to check the result after a cleanup.

---

## Skills Summary

| Skill | Commands used |
|---|---|
| Moving around and managing files | `cd`, `ls`, `mkdir`, `cp`, `mv`, `rm`, `rmdir` |
| Viewing and editing files | `cat`, `nano` |
| Checking permissions | `ls -l` |
| Installing software | `apt update`, `apt install`, `apt search` |
| Compiling C | `gcc`, `-o`, `-Wall` |
| Running programs | `./hello_program` |
| Cleaning up | `rm -rf` |

---

## Summary

I set up a Linux workspace, worked with files and folders, installed the GCC compiler, and wrote, compiled, changed, and ran a C program. Then I cleaned everything up. This gave me a solid base in the Linux command line.

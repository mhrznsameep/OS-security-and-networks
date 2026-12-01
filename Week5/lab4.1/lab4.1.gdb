# Lab 4.1 - run with:  gdb -q -x lab.gdb ./demo2      (use your own program name)
# Works with the Lab 4.1 program only (demo2.c).

# Stop the "Type <RET> for more" pauses and the debuginfod question
set pagination off
set debuginfod enabled off

# Task B: breakpoint at line 22 (a comment, so GDB moves it to line 23)
break 22
run

# Task C: section map (look for .text, .rodata, .data, .bss)
info files

# Task D: initialized data and the string literal
print &data_global_var
x/wx &data_global_var
print text_string_literal
x/s text_string_literal
print &text_string_literal

# Extra, for the byte order question: the 4 raw bytes in memory order
x/4xb &data_global_var

# Task E: clean exit
continue
quit

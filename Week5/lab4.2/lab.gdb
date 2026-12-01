# Lab 4.2 - run with:  gdb -q -x lab.gdb ./demo      (use your own program name)
# Works with the Lab 4.2 program only (demo.c).

# Stop the "Type <RET> for more" pauses and the debuginfod question
set pagination off
set debuginfod enabled off

# Task B: breakpoint at line 23 (a comment, so GDB moves it to line 24)
break 23
run

# Task C: static section map (look for .bss), then the address of the global
info files
print &bss_global_var

# Task D: live kernel mappings (look for [heap] and [stack])
info proc mappings

# Task E: stack values
print stack_local_var
print &stack_local_var
print $sp
x/4wx $sp

# Task E: heap values
print heap_ptr
x/1wd heap_ptr

continue
quit

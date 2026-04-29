## Overview

This project implements a preemptive kernel for the STM32F401RET6 microcontroller, built in three progressive stages. It demonstrates task scheduling, memory management, and real-time task scheduling with deadlines.

## What's Implemented

The kernel was built up in three stages. Each stage builds on the previous one.

### Stage 1 — Cooperative Multitasking

- A fixed-capacity Task Control Block (TCB) table with up to MAX_TASKS entries. Each TCB carries the entry function, stack high address, stack size, TID, and state (DORMANT / READY / RUNNING / SLEEPING).
- `osKernelInit` sets up the TCB table and reserves TID 0 for a null task that runs whenever there is nothing else to do.
- `osCreateTask` registers a new task and assigns the lowest free TID. `osTaskExit` returns the task's TID/stack to the kernel for reuse.
- `osKernelStart` switches to unprivileged mode on the PSP and jumps into the first task.
- `osYield` triggers a context switch through PendSV. The currently-running task's registers are pushed to its own stack, the scheduler picks the next task, and the next task's context is popped off its stack.
- All kernel entry points go through SVC. Application code traps into the kernel; the SVC handler dispatches based on the SVC number. This keeps kernel state isolated from a future timer interrupt.
- Context-switch core is in Core/Startup/pendsv_handler.s (assembly) so that saving/restoring registers does not get clobbered by the C ABI. The scheduler itself is a regular C function called via BL from the handler.

### Stage 2 — Dynamic Memory Management

- The heap lives between `_img_end` (defined in the linker script) and `_estack - _Min_Stack_Size`. `k_mem_init` walks that range and writes the initial free-block header.
- `k_mem_alloc(size)` does a first-fit search over the free list, splits the block if there is leftover space, and returns a pointer past the metadata. All allocations are 4-byte aligned, with an 8-byte header per block storing size, free/allocated flag, owner TID, and freelist links.
- `k_mem_dealloc(ptr)` validates the header, refuses to free a block owned by a different task, and immediately coalesces with adjacent free neighbours (both directions) so the free list stays compact.
- `k_mem_count_extfrag(size)` reports how many free blocks are strictly smaller than size — a quick way to measure external fragmentation from a test program.

### Stage 3 — Preemptive EDF Scheduling

- TCBs gained a deadline field (in ms) and a per-task remaining-time counter. SysTick fires every 1 ms and decrements the running task's remaining time; when it hits zero the kernel pends a PendSV to re-schedule.
- The scheduler picks the READY task with the earliest deadline, breaking ties by lowest TID.
- Stacks are now allocated with `k_mem_alloc` instead of a fixed pool, so `osCreateDeadlineTask` honours the caller's stack_size request and the stack is owned by the new task (so it gets freed on `osTaskExit`).
- `osSleep(ms)` puts a task into the SLEEPING state with a wake-up tick; SysTick wakes it when the timer expires.
- `osPeriodYield()` is the periodic-task variant — the kernel computes the remaining time in the current period and sleeps the task until the next release.
- `osSetDeadline(deadline, tid)` reassigns another task's deadline and, if the new deadline is sooner than the caller's, immediately pre-empts the caller.
- The `osSetDeadline` and `osCreateDeadlineTask` paths mask interrupts while touching scheduler state to avoid races with SysTick.

## API Summary

### Task Management (k_task.h)

```c
void    osKernelInit(void);
int     osKernelStart(void);
int     osCreateTask(TCB *task);
int     osCreateDeadlineTask(int deadline, TCB *task);
void    osYield(void);
void    osSleep(int ms);
void    osPeriodYield(void);
int     osSetDeadline(int deadline, task_t tid);
int     osTaskInfo(task_t tid, TCB *out);
task_t  osGetTID(void);
int     osTaskExit(void);
```

### Memory Management (k_mem.h)

```c
int     k_mem_init(void);
void   *k_mem_alloc(size_t size);
int     k_mem_dealloc(void *ptr);
int     k_mem_count_extfrag(size_t size);
```

## Project Structure

```
code/
├── Core/
│   ├── Inc/          # Header files (kernel, task, memory, main)
│   ├── Src/          # Implementation (kernel, scheduler, memory manager)
│   └── Startup/      # Startup and exception handlers (SVC, PendSV)
├── Drivers/          # STM32 HAL and CMSIS libraries
└── Debug/            # Build artifacts and configuration
```

## Building & Running

1. Open STM32CubeIDE and import the project folder as an existing project.
2. Connect a Nucleo-F401RE or F411RE board over USB.
3. Build the project (IDE will generate Debug/ directory on first build).
4. Run/debug through the IDE. Open a serial console at 115200-8-N-1 to see output.



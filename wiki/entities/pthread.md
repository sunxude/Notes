---
type: entity
created: 2026-10-20
updated: 2026-10-20
generation_complete: true
sources:
  - "[[sources/性能优化技术详解_f209ab]]"
tags:
  - "product"
aliases:
  - "POSIX线程"
  - "POSIX线程库"
  - "POSIX Threads"
---

# pthread

## 描述

pthread（POSIX Threads，POSIX 线程）是 C 语言中实现多线程编程的标准库/编程接口，源文档称"在C语言中，我们可以使用POSIX线程（pthread）库来实现多线程"。使用该库的典型流程包括：声明 `pthread_t` 类型的线程句柄，调用线程创建函数并绑定具体的执行函数（如 `thread_function`），最后通过 `pthread_join` 等待线程结束并检查返回值以判定是否出错。作者借此说明，[[多线程]]可用于执行可以并行化的任务，从而提高程序性能，属于[[并行编程]]的常见手段之一。

需要注意的是，笔记中的示例代码在细节上尚未校对：创建线程的函数名被写作 `pthread_creat`（正确拼写应为 `pthread_create`）；此外，与 [[多进程]] 对比的示例只包含了 `<pthread.h>`，遗漏了 `fork` 所需的 `<unistd.h>` 头文件。这些瑕疵属于笔记层面的笔误，不影响 pthread 本身作为 POSIX 线程标准接口的定位。

在 C 语言中，pthread 是实现多线程并行编程最常用的手段之一。它同时也是并行编程的两条基本路径之一：pthread 多线程在同一个进程内运行，多个线程共享进程地址空间；而 `fork()` 多进程则创建彼此独立的进程。二者在地址空间共享与进程独立性上的这一本质区别，构成了选择线程模型还是进程模型时的核心考量。
## 相关实体

- [[entities/sse指令集|SSE指令集]]

## 相关概念

- [[concepts/多线程|多线程]]
- [[concepts/并行编程|并行编程]]
- [[concepts/多进程|多进程]]
- [[concepts/fork|fork() 系统调用]]

## 来源提及

- "多线程是并行编程的一种形式，它允许在单个程序中同时运行多个线程。在C语言中，我们可以使用POSIX线程（pthread）库来实现多线程。" — [[Notes/C语言/性能优化技术详解|性能优化技术详解]]
- "在上面的代码中，我们创建了一个线程，并执行了一个简单的线程函数。多线程可以用于执行可以并行化的任务，从而提高程序的性能。" — [[Notes/C语言/性能优化技术详解|性能优化技术详解]]
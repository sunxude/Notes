---
type: concept
created: 2026-10-20
updated: 2026-10-20
generation_complete: true
sources:
  - "[[sources/函数参数_ad9f0a]]"
tags:
  - "term"
aliases:
  - "va_end 宏"
  - "va_end macro"
---

# va_end

## 定义

`va_end` 是 C 标准库头文件 `stdarg.h` 提供的宏，用于在可变参数使用完毕后清理 [[concepts/va_list|va_list]]，释放或复位与之相关的内部状态。它与 [[concepts/va_start|va_start]]、[[concepts/va_arg|va_arg]] 共同构成访问 [[concepts/可变参数列表|可变参数列表]] 的三步流程，`va_end` 是该流程的收尾环节。

这三者常被合称为 C 语言可变参数处理的"标准三部曲"：`va_start` 初始化 `va_list`，`va_arg` 逐个访问下一个参数，`va_end` 负责清理。可变参数能力正是通过 `va_list`、`va_start`、`va_arg`、`va_end` 这一组宏实现的。

## 关键特征

- **成对使用**：必须与同一函数中的 `va_start` 配对出现，构成完整的资源生命周期。
- **必须在同一次调用中配对**：`va_end` 需与同一次调用中的 `va_start` 相对应；若缺失配对，在某些实现上可能造成状态残留或未定义行为。
- **清理性质**：不参与取参，只负责在参数读取结束后释放或复位 `va_list` 的内部状态。
- **调用缺失导致未定义行为**：省略 `va_end` 会使程序行为未定义，即便在某些具体实现上不会立即报错或出错。
- **终止有效性**：`va_end` 调用之后，同一个 `va_list` 对象不应再被使用，除非对其重新执行 `va_start`。
- **手动资源管理惯例**：体现了 C 语言中资源需要由程序员显式成对书写（申请/释放）的编程惯例。
- **宏而非函数**：由实现以宏的形式提供，具体内部行为依赖编译器与平台。
- **命名与职责的差异**：虽然名称暗示释放资源，但 `va_end` 的主要职责是保证可变参数机制的状态被正确收尾，使函数能够安全返回。

## 应用

在需要处理数量不定的实参时，典型写法是在函数体内先声明 `va_list`，用 `va_start` 初始化，循环调用 `va_arg` 逐个取出参数，处理完成后调用 `va_end` 清理，之后才返回计算结果。

例如计算平均值的 `average` 函数：在循环取参结束、结果已算出后执行 `va_end(args)`，随后返回该结果。笔记中对这一行的说明是"用于清理 va_list"。

其他常见场景包括自定义格式化输出函数、日志封装、以及将可变参数转发给 `vprintf` 系列函数的包装层——这些函数同样需要在转发结束后调用 `va_end`。

## 相关概念

- [[concepts/va_list|va_list]]
- [[concepts/va_start|va_start]]
- [[concepts/va_arg|va_arg]]
- [[concepts/可变参数列表|可变参数列表]]

## 相关实体

- [[entities/c语言|C语言]]

## 来源提及

- "允许函数接受可变数量的参数。这通过va_list,va_start,va_arg,va_end等宏来实现。" — [[Notes/C语言/函数参数|函数参数]]
- "va_start宏初始化va_list，va_arg宏用于访问下一个参数，va_end用于清理va_list。" — [[Notes/C语言/函数参数|函数参数]]
- "va_end(args);" — [[Notes/C语言/函数参数|函数参数]]
- "这通过va_list,va_start,va_arg,va_end等宏来实现。" — [[Notes/C语言/函数参数|函数参数]]
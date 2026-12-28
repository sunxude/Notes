---
type: source
created: 2026-10-20
updated: 2026-10-20
sources:
  - "[[entities/c语言]]"
  - "[[concepts/函数参数]]"
  - "[[concepts/值传递]]"
  - "[[concepts/地址传递]]"
  - "[[concepts/默认参数]]"
  - "[[concepts/可变参数列表]]"
  - "[[concepts/指针]]"
  - "[[concepts/va_list]]"
  - "[[concepts/va_arg]]"
  - "[[concepts/va_end]]"
tags: [other]
aliases:
  - "C 语言函数参数"
  - "C Function Parameters"
  - "函数参数.md"
contentHash: 556-d43f29ac
source_file: "[[Notes/C语言/函数参数.md]]"
generation_complete: true
---

# 函数参数 - 摘要

## 来源

- 原始文件: [[Notes/C语言/函数参数.md]]
- 已摄入: 2026-10-20

## 核心内容

本文是一篇关于 [[entities/c语言|C语言]] 函数参数机制的入门笔记，围绕 **参数传递方式**、**默认参数** 与 **可变参数列表** 三条线索展开。文章首先区分 [[concepts/值传递|值传递]] 与 [[concepts/地址传递|地址传递]]：前者把 [[concepts/实参|实参]] 的值复制进 [[concepts/形参|形参]]，函数内将 `a = 42` 后 `x` 仍为 7；后者把地址复制进形参，通过 [[concepts/指针|指针]] 解引用写入 `*a = 42`，`x` 被真正改为 42。由此可归纳：函数据以修改外部变量的前提是持有其地址，而非值本身。

其次，文章指出 C 语言**不支持默认参数**，需借助少参数的包装函数并以 `INT_MIN` 作为占位值（参见 [[concepts/int_min|int_min]]）来模拟默认值语义，这属于 [[concepts/默认参数|默认参数]] 的变通实现。

最后介绍 [[concepts/可变参数列表|可变参数列表]]：经由 `stdarg.h` 的 [[concepts/宏|宏]] 体系——[[concepts/va_list|va_list]]、[[concepts/va_start|va_start]]、[[concepts/va_arg|va_arg]]、[[concepts/va_end|va_end]]——函数可接受数量不定的参数，`average(int count, ...)` 示例用 `count` 显式指明后续参数个数，遍历累加后求平均值。全文以代码示例为主、文字说明为辅，适合作为参数机制的入门参考。

## 关键实体

- [[entities/c语言|C语言]] — 本文讨论的主体语言，示例代码、默认参数缺失与 `stdarg.h` 宏机制均以其为背景。

## 关键概念

- [[concepts/函数参数|函数参数]] — 全文核心主题，串联传递方式、默认参数与可变参数三条线索。
- [[concepts/值传递|值传递]] — 复制实参值，函数内修改不影响调用方。
- [[concepts/地址传递|地址传递]] — 复制地址（指针），可经解引用改写调用方变量。
- [[concepts/形参|形参]] — 函数定义中接收数据的变量，其内容是值的副本或地址的副本。
- [[concepts/实参|实参]] — 调用时实际传入的表达式或变量。
- [[concepts/指针|指针]] — 实现地址传递与参数列表遍历的关键工具。
- [[concepts/默认参数|默认参数]] — C 不原生支持，需包装函数加哨兵值模拟。
- [[concepts/int_min|int_min]] — 被用作模拟默认参数时的最小整数占位值。
- [[concepts/可变参数列表|可变参数列表]] — 通过 `stdarg.h` 宏接受不定数量参数。
- [[concepts/va_list|va_list]] — 保存可变参数遍历状态的对象。
- [[concepts/va_start|va_start]] — 初始化 `va_list`，指向第一个可变参数。
- [[concepts/va_arg|va_arg]] — 按指定类型取出下一个参数并推进状态。
- [[concepts/va_end|va_end]] — 遍历结束后清理 `va_list`。
- [[concepts/宏|宏]] — 预处理文本替换机制，是可变参数实现的底层手段。

## 要点

- **值传递不产生外部副作用**：`modify(x)` 内 `a = 42` 只改副本，输出 `x = 7`。
- **地址传递才可改写实参**：`modify_by_address(&x)` 须显式取地址，函数内 `*a = 42` 使 `x = 42`。
- **C 语言严格说来只有值传递**：地址传递是「复制指针值」的特例，区别在于副本指向何物。
- **默认参数需模拟**：定义参数完整的真函数，再以少参数包装函数补入 `INT_MIN` 等占位值。
- **可变参数要有终止依据**：如 `count` 这类显式数量参数，否则遍历易越界。
- **宏的三段式用法固定**：`va_start` 初始化 → `va_arg` 逐个取值 → `va_end` 清理，成对配对。
- **类型安全靠调用者自律**：`va_arg` 手工指定类型，类型不符或次数超限将导致未定义行为。

## 来源提及

- "C不支持函数的默认参数，但是可以通过一些技巧实现类似默认参数的效果。" — [[Notes/C语言/函数参数|函数参数]]
- "允许函数接受可变数量的参数。这通过va_list,va_start,va_arg,va_end等宏来实现。" — [[Notes/C语言/函数参数|函数参数]]
- "double average(int count,...)" — [[Notes/C语言/函数参数|函数参数]]
- "### 函数参数的传递方法（值传递和地址传递）" — [[Notes/C语言/函数参数|函数参数]]
- "值传递是将实参的值复制到函数的形参中，在这种情况下，对形参的修改不会影响到实参的值。" — [[Notes/C语言/函数参数|函数参数]]
- "地址传递，是将参数的地址（指针）复制到函数的形参中。这种情况对形参的修改将会影响到实参。" — [[Notes/C语言/函数参数|函数参数]]
- "average函数接收了一个int类型的参数count，表示后续可变参数的数量，然后通过va_list来访问这些参数。" — [[Notes/C语言/函数参数|函数参数]]
- "在函数内部将x的值修改为42，但x的原始值不变。" — [[Notes/C语言/函数参数|函数参数]]
- "modify(x);" — [[Notes/C语言/函数参数|函数参数]]
- "modify_by_address函数接收x的地址，并在函数内部通过[[指针]]修改x的值为42，x的原始值被修改。" — [[Notes/C语言/函数参数|函数参数]]
- "modify_by_address(&x);" — [[Notes/C语言/函数参数|函数参数]]
- "print_max(a, b, INT_MIN); // 使用最小整数值作为默认参数" — [[Notes/C语言/函数参数|函数参数]]
- "int x = 10, y = 20;" — [[Notes/C语言/函数参数|函数参数]]
- "void modify_by_address(int *a)" — [[Notes/C语言/函数参数|函数参数]]
- "double avg = average(4,1,2,3,4);" — [[Notes/C语言/函数参数|函数参数]]
- "va_start宏初始化va_list，va_arg宏用于访问下一个参数，va_end用于清理va_list。" — [[Notes/C语言/函数参数|函数参数]]
- "va_start(args,count);" — [[Notes/C语言/函数参数|函数参数]]
- "这通过va_list,va_start,va_arg,va_end等宏来实现。" — [[Notes/C语言/函数参数|函数参数]]
- "sum += va_arg(args,int);" — [[Notes/C语言/函数参数|函数参数]]
- "va_end(args);" — [[Notes/C语言/函数参数|函数参数]]
- "average函数接收了一个int类型的参数count，表示后续可变参数的数量，然后通过va_list来访问这些参数。va_start宏初始化va_list，va_arg宏用于访问下一个参数，va_end用于清理va_list。" — [[Notes/C语言/函数参数|函数参数]]
- "#include <stdarg.h>" — [[Notes/C语言/函数参数|函数参数]]
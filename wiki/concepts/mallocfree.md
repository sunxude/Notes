---
type: concept
created: 2026-10-20
updated: 2026-10-20
generation_complete: true
sources:
  - "[[sources/指针_092fed]]"
  - "[[sources/栈溢出_4802a7]]"
tags:
  - "method"
aliases:
  - "动态内存分配"
  - "堆内存管理"
  - "malloc 与 free"
---

# malloc/free

## 定义

malloc 与 free 是 C 标准库中用于在堆（heap）上动态申请与释放内存的一对配套函数。malloc 按字节数向系统申请一块连续内存并返回指向其首地址的 `void *` 指针，free 则将此前由 malloc 获得的内存归还给系统。二者成对使用，是 C 语言中管理指针所指向内存生命周期的基本手段。

## 关键特征

- **显式字节计算**：malloc 接受的是字节数而非元素个数，需自行书写 `n * sizeof(类型)` 之类的表达式，如 `malloc(5 * sizeof(int))` 才得到可容纳 5 个整数的连续空间。
- **强制类型转换**：malloc 返回 `void *`，赋给具体类型的指针时需要显式转换，如 `(int *)malloc(...)`。
- **堆上分配**：所申请的空间位于堆区，生命周期不受函数作用域限制，可在函数返回后继续存在。
- **必须手动释放**：使用完毕后须调用 `free(p)` 归还内存；遗漏释放会导致内存泄漏，反复泄漏会持续消耗可用内存。
- **谁申请谁释放**：释放责任归于申请方或由申请方明确约定的调用方，跨函数传递时需在接口约定中说明归属。
- **释放后置空**：`free` 之后应将指针赋值为 `NULL`，避免指针仍指向已回收空间而形成悬空引用，与避免[[野指针]]的做法配合使用。
- **分配失败检查**：需要检查 malloc 的返回值，`arr == NULL` 时应处理内存分配失败的情况，而不能直接使用返回的指针。
## 应用

- **动态数组**：在编译期无法确定元素数量时，按运行时确定的规模申请连续空间，例如申请可容纳 5 个整数的数组。
- **函数返回多个值**：在堆上用 `malloc(sizeof(ReturnValues))` 创建结构体，把多个结果打包返回，由调用方 `main` 负责 `free(result)`，以「谁申请谁释放」的约定划清责任边界，参见[[用结构体返回多个值]]。
- **跨作用域数据**：需要让数据在创建它的函数返回后依然有效时，将数据放在堆上而非栈上，并通过[[指针]]向外传递。
- **资源受限场景的内存复用**：及时 `free` 不再使用的块，避免长时间运行的程序因泄漏而内存耗尽。
- **规避栈溢出**：需要大数组时，用动态内存（如 `malloc`、`calloc`）分配，而不是使用静态数组，避免数组超出栈空间而触发栈溢出。
- **栈溢出治理建议之一**：动态内存分配与「限制递归的深度」「设置栈空间大小」并列为三条避免栈溢出的建议，共同构成控制栈增长的手段。
## 相关概念

- [[concepts/指针|指针]]
- [[concepts/野指针|野指针]]
- [[concepts/用结构体返回多个值|用结构体返回多个值]]

## 相关实体

## 来源

- "int *p = (int *)malloc(5 * sizeof(int))" — [[sources/指针_092fed|指针]]
- "free(p)" — [[sources/指针_092fed|指针]]
- "malloc(sizeof(ReturnValues))" — [[sources/指针_092fed|指针]]
- "free(result)" — [[sources/指针_092fed|指针]]

## 来源提及

- "int *p = (int *)malloc(5 * sizeof(int));//分配5个整数的内存空间" — [[Notes/C语言/指针|指针]]
- "free(p);//释放内存" — [[Notes/C语言/指针|指针]]
- "ReturnValues *values = malloc(sizeof(ReturnValues));" — [[Notes/C语言/指针|指针]]
- "ReturnValues *result = getvalues(10);" — [[Notes/C语言/指针|指针]]
- "2. 使用动态内存分配:需要大数组的时候，使用动态内存（如malloc、calloc等）分配，而不是用静态数组。" — [[Notes/C语言/栈溢出|栈溢出]]
- "malloc函数动态分配内存，free函数释放内存。" — [[Notes/C语言/栈溢出|栈溢出]]
- "int *arr = malloc(n * sizeof(int));" — [[Notes/C语言/栈溢出|栈溢出]]
- "	ReturnValues *values = malloc(sizeof(ReturnValues));" — [[Notes/C语言/指针|指针]]
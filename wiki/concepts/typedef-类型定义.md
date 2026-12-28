---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "类型别名"
  - "typedef"
  - "类型定义"
sources:
  - "[[sources/指针_092fed]]"

generation_complete: true
---

# typedef 类型定义

## 定义

`typedef` 是 C 语言中的关键字，用于为已有类型（包括基本类型、结构体、共用体、枚举以及函数指针等派生类型）声明一个新的类型别名。它并不创建新的数据类型，而只是为某个类型引入一个便于书写的同义词，使后续的变量、参数与返回值声明更简短、更可读。

## 关键特征

- **声明而非定义**：`typedef` 只引入别名，不分配内存，也不改变原有类型的兼容性与语义。
- **简化复杂声明**：对函数指针、嵌套结构体等复杂声明尤其有效，可将难读的声明一次性"封装"成名称。
- **可读性与复用性**：把 `int (*func)(int)` 之类写法抽象为 `print_func`，使函数签名自解释并可在多处复用。
- **抽象接口**：常用于为回调类型（如 `callback`）建立统一命名，从而把"函数指针作为参数"这一机制以可读的方式表达出来。
- **位置惯例**：别名位于类型声明的位置，例如 `typedef void (*print_func)(int);` 中别名 `print_func` 出现在原本写变量名的位置，这本身就是[[C 语言复杂声明解析]]的典型练习。

## 应用

- **函数指针别名**：`typedef void (*print_func)(int);` 定义接收 `int` 且无返回值的函数指针类型，此后 `process_number` 的参数只需写 `print_func func`，不必重复完整的 `int (*func)(int)` 形式。
- **结构体别名与指针别名**：`typedef struct{...}ReturnValues;` 使结构体变量与结构体指针的声明变得简短，配合[[用结构体返回多个值]]的写法可显著降低样板代码量。
- **回调机制**：源文件在回调函数示例中使用 `typedef void (*callback)(int);` 作为回调类型，说明 `typedef` 是[[回调函数]]与[[函数指针作为参数]]得以可读实现的前提。
- **接口抽象与可移植性**：为平台相关类型建立统一别名，便于跨平台替换底层类型。

## 相关概念

- [[concepts/函数指针作为参数|函数指针作为参数]]
- [[concepts/回调函数|回调函数]]
- [[concepts/c-语言复杂声明解析|C 语言复杂声明解析]]
- [[concepts/结构体指针|结构体指针]]
- [[concepts/用结构体返回多个值|用结构体返回多个值]]

## 相关实体

## 来源提及

- "//函数指针类型定义
typedef void (*print_func)(int);" — [[Notes/C语言/指针|指针]]
- "// 回调函数类型定义
typedef void (*callback)(int);" — [[Notes/C语言/指针|指针]]
- "typedef struct{
	int value;
	float resullt;
}ReturnValues;" — [[Notes/C语言/指针|指针]]
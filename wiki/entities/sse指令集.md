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
  - "SSE"
  - "Streaming SIMD Extensions"
  - "xmmintrin.h"
---

# SSE指令集

## 描述

SSE（Streaming SIMD Extensions，流式单指令多数据扩展）是 x86 处理器上的 [[concepts/simd-单指令多数据|SIMD（单指令多数据）]] 扩展指令集，属于 [[concepts/指令集架构|指令集架构]] 中面向数据并行的一类扩展。在 C/C++ 中通过引入头文件 `<xmmintrin.h>` 即可调用其内建函数（intrinsic）。笔记给出的 [[concepts/向量化|向量化]] 示例中，先用 `_mm_set1_epi32` 创建一个全为 `value` 的向量，再用 `_mm_storeu_si128` 将该向量一次性写入数组的四个 `int` 位置，从而把普通循环改造成每次处理 4 个元素的向量化循环。作者指出，使用 SSE 指令集实现向量化可以显著提高性能，尤其是在处理大型数据集时效果明显。该示例与 [[concepts/循环展开|循环展开]] 同属 [[concepts/指令集优化|指令集优化]] 的具体落地手段，构成从概念到代码的完整优化路径。

示例代码具体使用 `__m128i` 类型承载向量，配合 `_mm_set1_epi32`、`_mm_storeu_si128` 等内建函数，一次把 4 个 32 位整数写入数组。
## 相关实体

- [[entities/pthread|pthread]]

## 相关概念

- [[concepts/向量化|向量化]]
- [[concepts/循环展开|循环展开]]
- [[concepts/simd单指令多数据|SIMD（单指令多数据）]]
- [[concepts/指令集架构|指令集架构]]
- [[concepts/指令集优化|指令集优化]]

## 来源提及

- "#include <xmmintrin.h> // SSE指令集" — [[Notes/C语言/性能优化技术详解|性能优化技术详解]]
- "在上面的代码中，我们使用了SSE指令集来实现向量化。这种方法可以显著提高性能，尤其是在处理大型数据集时。" — [[Notes/C语言/性能优化技术详解|性能优化技术详解]]
- "__m128i vec = _mm_set1_epi32(value); // 创建一个包含value的向量" — [[Notes/C语言/性能优化技术详解|性能优化技术详解]]
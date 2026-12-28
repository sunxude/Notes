---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "System Clock Mux"
  - "系统时钟Mux"
  - "系统时钟多路选择器"
sources:
  - "[[sources/时钟树详解_74d192]]"

generation_complete: true
---

# System Clock Mux（系统时钟多路选择器）

## 定义

System Clock Mux 是 STM32 时钟树中用于选择 [[SYSCLK]] 最终来源的硬件多路选择器（[[Mux]]）。它位于时钟树的末端汇聚位置，从多个候选输入中选定一路作为系统时钟，其选择结果直接决定 CPU 内核、内存以及绝大多数外设的工作频率，因此被视为时钟树中影响最大的一个配置点。在 [[STM32CubeMX]] 的 [[Clock Configuration]] 界面中，用户正是通过该系统时钟多路选择器来切换 SYSCLK 来源。

## 关键特征

- **"总开关"式作用**：处于时钟树的最终汇聚环节，其输出即为整个系统的基准频率，牵动内核、内存与多数外设。
- **多路候选输入**：可在 [[HSI]]、[[HSE]]、[[PLL]] 输出（PLLCLK）等候选源之间进行选择。
- **配置影响面最大**：由于直接决定系统主频，它是时钟树配置中权重最高的一处选择。
- **与其他 Mux 级联**：与 [[PLL Source Mux]] 前后配合，共同构成"时钟源 → PLL → 系统时钟"的关键通路。
- **图形化可配置**：在 STM32CubeMX 的 Clock Configuration 界面中以图形化方式直接切换。

## 应用

- **确定系统主频**：在芯片选型与性能评估阶段，通过切换 System Clock Mux 的输入来设定 CPU 与总线的运行频率。
- **启动阶段时钟切换**：上电后先由内部 [[HSI]] 提供时钟，随后切换至 [[HSE]] 或 [[PLL]] 输出以获得更高的稳定频率。
- **低功耗与降频场景**：在对功耗敏感或需要降低主频的场合，改选较低频率的时钟源。
- **配合 PLL 调频**：先由 [[PLL Source Mux]] 选定 PLL 输入源，再经 [[PLL]] 倍频，最后由 System Clock Mux 选定 PLLCLK 作为 SYSCLK。

源文给出的实践建议是：默认优先使用 PLLCLK 作为该系统时钟多路选择器的输入，因为此时频率最高、性能最优；该器件与 [[PLL Source Mux]] 一起被源文列为"两个最主要的 Mux"。

## 相关概念

- [[concepts/pll|PLL]]
- [[concepts/sysclk|SYSCLK]]
- [[concepts/hse|HSE]]
- [[concepts/hsi|HSI]]
- [[concepts/pll-source-muxpll源多路选择器|PLL Source Mux（PLL源多路选择器）]]
- [[concepts/clock-configuration|Clock Configuration]]
- [[concepts/mux|Mux]]

## 相关实体

- [[entities/stm32cubemx|STM32CubeMX]]

## 来源提及

- "System clock Mux（系统时钟多路选择器） 是STM32时钟树的"总开关"，用于选择系统时钟（SYSCLK）的最终来源，直接决定CPU内核、内存和大多数外设的工作频率。" — [[stm32/时钟树详解|时钟树详解]]
- "这里以两个最主要的Mux为例，它们的功能介绍大约如下，PLL Source Mux（PLL源多路选择器） 是一个硬件开关，用于选择PLL的输入时钟源（即"喂给"PLL的原始时钟）。" — [[stm32/时钟树详解|时钟树详解]]
- "即在CubeMX中，通过 Clock Configuration 界面的 System Clock Mux（系统时钟多路选择器）选择SYSCLK的来源，默认优先使用PLLCLK，此时频率最高，性能最优。" — [[stm32/时钟树详解|时钟树详解]]
---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "Multiplexer"
  - "多路复用器"
  - "多路选择器"
sources:
  - "[[sources/时钟树详解_74d192]]"

generation_complete: true
---

# Mux

## 定义

Mux 是 Multiplexer（多路复用器）的缩写，可理解为一种电子选通开关电路，能够从多个输入信号中选择一路输出到单一通道。在 STM32 时钟树语境中，Mux 承担的是"路径选择"角色，而非"频率变换"——它只决定信号从哪里来，不改变信号本身的频率。

## 关键特征

- **选择而非变换**：Mux 只是在多个候选输入中选通一路，不对被选通信号做分频、倍频等处理，因此不改变时钟频率。
- **硬件开关属性**：由寄存器位控制，属于纯硬件通路切换，切换后立即生效。
- **可级联构成时钟树**：多个 Mux 与分频器、倍频器（PLL）级联，形成完整的时钟分配网络。
- **输入互斥**：同一时刻仅有一路输入被连接到输出端，其余输入处于断开状态。

文中重点介绍两个最主要的 Mux：

- **PLL Source Mux**：一个硬件开关，用于选择 PLL 的输入时钟源，即决定"喂给"PLL 的原始时钟（如 HSI、HSE）。
- **System Clock Mux**：STM32 时钟树的"总开关"，用于选择系统时钟 SYSCLK 的最终来源，直接决定 CPU 内核、内存和大多数外设的工作频率。

## 应用

- **时钟源切换**：在 HSI、HSE 等振荡器之间选择 PLL 的参考时钟，实现不同精度与启动速度的权衡。
- **系统时钟配置**：通过 System Clock Mux 选定 SYSCLK 来源（HSI、HSE 或 PLLCLK），确定芯片的运行主频。
- **运行时动态切换**：可用于低功耗模式切换、时钟失效备份切换等场景，在运行中改变时钟路径。
- **CubeMX 图形化配置**：在 [[STM32CubeMX]] 的 Clock Configuration 界面中，正是通过 System Clock Mux 选择 SYSCLK 来源，默认优先使用 PLLCLK 以获得最高频率与最优性能。

## 相关概念

- [[concepts/pll|PLL]]
- [[concepts/sysclk|SYSCLK]]
- [[concepts/prescaler预分频器|Prescaler（预分频器）]]
- [[concepts/时钟树|时钟树]]
- [[concepts/rcc|RCC]]

## 相关实体

- [[entities/stm32cubemx|STM32CubeMX]]

## 来源提及

- "Mux 是 Multiplexer（多路复用器） 的缩写，可以认为它是一种电子选通开关电路，可从多个输入信号中选择一个，并将其输出到单一通道。" — [[stm32/时钟树详解|时钟树详解]]
- "这里以两个最主要的Mux为例，它们的功能介绍大约如下，PLL Source Mux（PLL源多路选择器） 是一个硬件开关，用于选择PLL的输入时钟源（即"喂给"PLL的原始时钟）。" — [[stm32/时钟树详解|时钟树详解]]
- "System clock Mux（系统时钟多路选择器） 是STM32时钟树的"总开关"，用于选择系统时钟（SYSCLK）的最终来源，直接决定CPU内核、内存和大多数外设的工作频率。" — [[stm32/时钟树详解|时钟树详解]]
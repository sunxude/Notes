---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "System Clock"
  - "系统时钟"
sources:
  - "[[sources/时钟树详解_74d192]]"

generation_complete: true
---

# SYSCLK

## 定义

SYSCLK是STM32的主时钟源，是CPU（Cortex-M内核）运行的基准时钟，也是[[HCLK]]、[[PCLK]]等其他所有时钟的源头。其频率直接决定CPU的运算速度，是整个[[时钟树]]性能指标的直接体现。作者将其类比为通常所说的“主频”，强调该时钟驱动CPU的指令执行。

## 关键特征

- **CPU运行基准**：SYSCLK直接驱动Cortex-M内核的指令执行，频率决定运算速度。文中以168MHz SYSCLK对应CPU最大168MIPS处理能力为例说明。
- **时钟树源头**：HCLK、PCLK等下游时钟均由SYSCLK经[[Prescaler（预分频器）]]分频得到，因此SYSCLK的取值约束着整棵[[时钟树]]的频率上限。
- **来源可选择**：SYSCLK的来源由STM32CubeMX的[[Clock Configuration]]界面中的[[Mux|System Clock Mux]]选择。
- **默认优先PLLCLK**：配置时默认优先使用[[PLL]]输出的PLLCLK，因为此时频率最高、性能最优。
- **性能体现**：SYSCLK频率是评估整个系统时钟配置性能的最直接指标。

## 应用

- **STM32时钟树配置**：在[[STM32CubeMX]]的Clock Configuration界面中，先通过System Clock Mux确定SYSCLK来源，再配置[[AHB]]、[[APB]]总线的分频系数，从而得到各外设所需的工作频率。
- **性能规划**：根据应用对算力的需求选择SYSCLK频率（如168MHz对应168MIPS），在功耗与性能之间取得平衡。
- **时钟源切换**：在外部晶振、内部RC振荡器与[[PLL]]输出之间进行选择，以兼顾精度、启动时间与最高频率。

## 相关概念

- [[concepts/hclk|HCLK]]
- [[concepts/pll|PLL]]
- [[concepts/mux|Mux]]
- [[concepts/prescaler预分频器|Prescaler（预分频器）]]
- [[concepts/ahb|AHB]]
- [[concepts/apb|APB]]
- [[concepts/时钟树|时钟树]]

## 相关实体

- [[entities/stm32cubemx|STM32CubeMX]]

## 来源提及

- "它是STM32的主时钟源，是CPU（Cortex-M内核）运行的基准时钟，也是其他所有时钟（如HCLK、PCLK）的源头。其频率直接决定了CPU的运算速度，如168MHz SYSCLK对应CPU最大168MIPS的处理能力。" — [[stm32/时钟树详解|时钟树详解]]
- "事实上SYSCLK类似于我们常说的主频的意思，该时钟驱动CPU的指令执行。即在CubeMX中，通过 Clock Configuration 界面的 System Clock Mux（系统时钟多路选择器）选择SYSCLK的来源，默认优先使用PLLCLK，此时频率最高，性能最优。" — [[stm32/时钟树详解|时钟树详解]]
- "System clock Mux（系统时钟多路选择器） 是STM32时钟树的"总开关"，用于选择系统时钟（SYSCLK）的最终来源，直接决定CPU内核、内存和大多数外设的工作频率。" — [[stm32/时钟树详解|时钟树详解]]
---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "时钟配置界面"
  - "Clock Configuration 界面"
  - "时钟树配置"
sources:
  - "[[sources/时钟树详解_74d192]]"

generation_complete: true
---

# Clock Configuration

## 定义

Clock Configuration 是 [[STM32CubeMX]] 中用于图形化配置整棵时钟树的界面。用户在该界面内完成时钟源选择、[[PLL]] 参数设定以及各路预分频系数的分配，最终确定 [[SYSCLK]] 及各外设时钟的实际频率。

## 关键特征

- **以时钟树为组织骨架**：界面按信号流向从时钟源逐级展开至各外设分支，而非以平铺的参数表单呈现。
- **配置入口集中**：时钟源选择（通过 [[System Clock Mux|系统时钟多路选择器]]）、PLL 倍频/分频参数、[[Prescaler|预分频器]]系数均在此界面完成。
- **联动约束可视化**：界面会根据使能状态动态表现为可编辑或不可编辑。例如未启用 Master Clock Output 时，对应的时钟输出分支（[[MCO]]）在树中不可编辑；未启用 [[SAI]] 时，其音频时钟分支同样不可配置。
- **参数相互制约**：某一级的分频/倍频改变会沿树向下传播，影响下游所有分支的可用频率范围。
- **面向目标频率配置**：其核心用途是把高速的系统时钟逐级降到各外设可接受的频率。

## 应用

- 为 MCU 工程设定系统主频，并在多个候选时钟源（内部/外部振荡器、PLL 输出）之间做取舍。
- 通过 [[Prescaler|预分频器]]把系统时钟分频后分配给总线与外设，使其工作在允许的频率上限内。
- 在启用音频外设（如 [[SAI]]）或时钟输出功能（如 [[MCO]]）时，确认对应分支的时钟可用性与频率约束。
- 在低功耗或外设兼容性调整中，快速评估某一时钟参数变更对整棵时钟树的影响。

## 相关概念

- [[concepts/sysclk|SYSCLK]]
- [[concepts/pll|PLL]]
- [[concepts/mco|MCO]]
- [[concepts/sai|SAI]]
- [[concepts/system-clock-mux系统时钟多路选择器|System Clock Mux（系统时钟多路选择器）]]
- [[concepts/prescaler预分频器|Prescaler]]

## 相关实体

- [[entities/stm32cubemx|STM32CubeMX]]

## 来源提及

- "在STM32CubeMX的"Clock Configuration"（时钟配置）界面中，预分频器（Prescaler） 是降低时钟频率的核心组件，通过对输入时钟进行"分频"（除以某个整数），为不同外设提供匹配其最高工作频率的时钟信号。" — [[stm32/时钟树详解|时钟树详解]]
- "即在CubeMX中，通过 Clock Configuration 界面的 System Clock Mux（系统时钟多路选择器）选择SYSCLK的来源，默认优先使用PLLCLK，此时频率最高，性能最优。" — [[stm32/时钟树详解|时钟树详解]]
- "要使能这种时钟输出功能，首先要在RCC配置界面，启用 Master Clock Output，否则对应的时钟树是不可编辑的。" — [[stm32/时钟树详解|时钟树详解]]
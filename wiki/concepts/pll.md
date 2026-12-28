---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "Phase-Locked Loop"
  - "锁相环"
sources:
  - "[[sources/时钟树详解_74d192]]"

generation_complete: true
---

# PLL

## 定义

PLL（Phase-Locked Loop，锁相环）是 STM32 时钟系统中用于时钟倍频／分频的核心硬件模块。它的作用是把较低频率的输入时钟倍频到较高频率，例如将 8MHz 的 [[HSE]] 倍频至 168MHz，供系统时钟与高速外设使用。PLL 的输出（PLLCLK）是 [[SYSCLK]] 的默认来源，因此它直接决定了系统可达到的最高主频。

PLL 的输入源并非任意可选，而必须经 [[Mux|PLL Source Mux]] 这一硬件选通开关确定——即决定"喂给"PLL 的原始时钟究竟来自 [[HSI]] 还是 [[HSE]]。

## 关键特征

- **倍频能力**：将低频参考时钟（如 8MHz）倍频为高频系统时钟（如 168MHz），是 MCU 达到最高主频的前提。
- **输入源受限**：输入不能任意指定，必须由 PLL Source Mux 在 HSI 与 HSE 之间选通。
- **同时参与倍频与分频**：内部包含倍频系数与分频系数，可组合出多种频率方案，是[[时钟树]]中调节频率最灵活的环节。
- **配置易错**：正因组合自由度大，参数配合（输入频率、倍频/分频系数、目标频率）最容易出现配置错误或超出器件规格。
- **输出为系统主时钟源**：PLLCLK 作为 [[SYSCLK]] 的默认选择，直接影响 CPU 与高速外设的运行频率。

## 应用

- **系统主频配置**：在 STM32 工程初始化时，通过配置 PLL 把外部晶振频率倍频到目标主频（如 168MHz）。
- **时钟树设计**：在[[时钟树]]规划阶段，用 PLL 配合 [[Prescaler|预分频器]] 为 AHB/APB 总线及各外设分配合适频率。
- **外部晶振方案**：以 [[HSE]] 为 PLL 输入，获得高精度、高稳定度的系统时钟；无外部晶振时则退回以 [[HSI]] 为输入。
- **工具化配置**：在 [[STM32CubeMX]] 中通过图形化时钟树设置 PLL 输入源与倍频/分频参数，并实时校验是否超频。

## 相关概念

- [[concepts/mux|Mux]]
- [[concepts/sysclk|SYSCLK]]
- [[concepts/hse|HSE]]
- [[concepts/hsi|HSI]]
- [[concepts/prescaler预分频器|Prescaler（预分频器）]]
- [[concepts/时钟树|时钟树]]

## 相关实体

- [[entities/stm32cubemx|STM32CubeMX]]

## 来源提及

- "PLL（Phase-Locked Loop，锁相环） 是STM32中用于倍频/分频时钟的核心模块，可将低频时钟（如8MHz HSE）倍频至高频（如168MHz），供系统时钟和高速外设使用。" — [[stm32/时钟树详解|时钟树详解]]
- "PLL Source Mux（PLL源多路选择器） 是一个硬件开关，用于选择PLL的输入时钟源（即"喂给"PLL的原始时钟）。" — [[stm32/时钟树详解|时钟树详解]]
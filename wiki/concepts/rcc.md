---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "Reset and Clock Control"
  - "复位与时钟控制器"
sources:
  - "[[sources/时钟树详解_74d192]]"

generation_complete: true
---

# RCC

## 定义

RCC 是 Reset and Clock Control（复位与时钟控制器）的缩写，是 STM32 中同时负责两类职责的外设：控制各外设的硬件复位，以及为 CPU 内核与外设提供稳定的时钟信号。它是整棵[[时钟树]]的控制中枢——所有时钟源的使能、Mux 选择与预分频系数设定，均通过 RCC 完成。

## 关键特征

- **双重职责**：既管理外设的硬件复位（Reset），也管理时钟信号的产生与分发（Clock）。
- **时钟树的中枢**：时钟源的开启关闭、多路选择器（Mux）的切换、各路预分频系数的设定，全部集中在 RCC 中配置。
- **可配置性的开关**：部分功能必须在 RCC 配置界面中被显式启用后，对应的时钟树节点才变为可编辑状态，否则相关分支不可操作。
- **外设级粒度控制**：可对单个外设分别进行复位与时钟使能，便于低功耗与故障恢复设计。
- **与引脚复用配置耦合**：时钟输出等引脚相关功能，需要先在 RCC 中开启对应能力，才能在引脚配置中生效。

## 应用

- **时钟源配置**：在 [[STM32CubeMX]] 中启用 [[HSI]]、[[HSE]]、[[LSE]] 等内部/外部时钟源，并设定其作为系统时钟或外设时钟的通路。
- **PLL 配置**：设置 [[PLL]] 的倍频/分频参数，以从较低频率的晶振获得高频系统时钟。
- **MCO 时钟输出**：使用 [[MCO]] 向外部器件输出时钟时，必须先在 RCC 配置界面启用 Master Clock Output，否则对应时钟树不可编辑。
- **SAI 外部音频时钟**：[[SAI]] 若使用外部音频时钟，需要在 RCC 配置中勾选 Audio Clock Input (IIS_CKIN)，否则无法选择该时钟源。
- **外设复位与功耗管理**：在初始化失败或需要重新配置外设时，通过 RCC 触发对应外设复位；在不使用某外设时关闭其时钟以降低功耗。

## 相关概念

- [[concepts/时钟树|时钟树]]
- [[concepts/hsi|HSI]]
- [[concepts/hse|HSE]]
- [[concepts/lse|LSE]]
- [[concepts/mco|MCO]]
- [[concepts/sai|SAI]]
- [[concepts/pll|PLL]]

## 相关实体

- [[entities/stm32cubemx|STM32CubeMX]]

## 来源提及

- "RCC 是 Reset and Clock Control（复位与时钟控制器） 的缩写，控制外设的硬件复位，为CPU内核、外设提供稳定的时钟信号。" — [[stm32/时钟树详解|时钟树详解]]
- "要使能这种时钟输出功能，首先要在RCC配置界面，启用 Master Clock Output，否则对应的时钟树是不可编辑的。" — [[stm32/时钟树详解|时钟树详解]]
- "SAI接口的时钟，可以从 HSE 获得，当然也可以使用独立的定时器，此时需要勾选RCC配置中的 Audio Clock Input (IIS_CKIN)选项。" — [[stm32/时钟树详解|时钟树详解]]
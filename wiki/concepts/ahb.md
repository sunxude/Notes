---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "Advanced High-performance Bus"
  - "高级高性能总线"
sources:
  - "[[sources/时钟树详解_74d192]]"

generation_complete: true
---

# AHB

## 定义

AHB（Advanced High-performance Bus，高级高性能总线）是 STM32 片上总线架构的核心组成部分之一，用于连接中央处理器（CPU）、内存与外设，实现数据传输。在 STM32 中，AHB 通常作为系统主干总线，连接 CPU、内存（SRAM/Flash）以及高带宽外设，设计目标是提供高吞吐率与低延迟。

## 关键特征

- 高性能、低延迟、高吞吐率，适合处理器与高速内存、外设之间的数据传输。
- 支持突发传输（Burst Transfer）与流水线操作，提高总线利用效率。
- 连接 CPU、SRAM/Flash、DMA 及高带宽外设，是系统主干总线之一。
- 由 AHB 总线时钟 HCLK 驱动，HCLK 通常由系统时钟 SYSCLK 经预分频器（Prescaler）分频得到。
- 与 APB 形成分工：AHB 侧重高带宽与低延迟，APB 侧重低功耗与外设兼容性。
- 具体时序、仲裁与配置细节需要结合时钟图和数据手册进一步理解。

## 应用

- 用于理解 STM32 时钟树中 SYSCLK、HCLK 与 APB 时钟之间的层级关系。
- 用于分析 CPU、内存和高速外设之间的数据通路与性能瓶颈。
- 在系统架构设计与固件开发中，帮助判断外设所挂接的总线类型及其时钟来源。
- 作为学习 STM32 总线架构的基础概念，为理解 APB、预分频器和时钟树提供支撑。

## 相关概念

- [[concepts/apb|APB]]
- [[concepts/hclk|HCLK]]
- [[concepts/sysclk|SYSCLK]]
- [[concepts/prescaler预分频器|Prescaler（预分频器）]]
- [[concepts/时钟树|时钟树]]

## 相关实体

## 来源

- “AHB（Advanced High-performance Bus，高级高性能总线）是STM32片上总线架构的核心组成部分之一，用于连接CPU、内存与外设，实现数据传输。” — [[时钟树详解_74d192|时钟树详解]]
- “它与APB形成分工：AHB专注高带宽低延迟，APB专注低功耗与外设兼容性。” — [[时钟树详解_74d192|时钟树详解]]

## 来源提及

- "在STM32微控制器中，AHB（**Advanced High-performance Bus** ，高级高性能总线） 和 APB（**Advanced Peripheral Bus** ，高级外设总线） 是 片上总线架构 的核心组成部分，用于连接 CPU、内存和外设，实现数据传输。AHB专注于高带宽、低延迟，APB专注于低功耗、外设兼容性。" — [[stm32/时钟树详解|时钟树详解]]
- "AHB是STM32的系统主干总线，连接CPU、内存（SRAM/Flash）和高带宽外设，设计目标是高吞吐率、低延迟，支持突发传输（Burst Transfer）和流水线操作。仔细观察是时钟图和阅读数据手册。" — [[stm32/时钟树详解|时钟树详解]]
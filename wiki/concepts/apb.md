---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "Advanced Peripheral Bus"
  - "高级外设总线"
  - "APB总线"
sources:
  - "[[sources/时钟树详解_74d192]]"

generation_complete: true
---

# APB

## 定义

APB（Advanced Peripheral Bus，高级外设总线）是 STM32 片上总线架构的核心组成部分之一，与 [[AHB]] 共同构成连接 CPU、内存与外设并完成数据传输的总线体系。在定位上，AHB 面向高带宽、低延迟的访问需求，而 APB 面向低功耗与外设兼容性，二者形成"性能—功耗"的分层设计。APB 主要承担相对低速外设的挂载任务。

## 关键特征

- **面向低速外设**：APB 挂载的是对带宽与时序要求不高的外设，不承担高性能主干的传输职责。
- **低功耗与兼容性优先**：与追求高带宽、低延迟的 [[AHB]] 形成互补，其设计取舍偏向简化协议、降低动态功耗并保持广泛的外设兼容性。
- **时钟由系统时钟派生**：APB 的工作时钟 PCLK 并非独立时钟源，而是由 [[SYSCLK]] 经 [[Prescaler|APB 预分频器]]分频得到，属于 [[SYSCLK]] 的下级时钟，与 [[HCLK]] 同处一条派生链路。
- **分频系数影响外设可用性**：APB 预分频系数直接决定挂在 APB 上的外设（如 UART）所获时钟频率，配置时钟树时必须保证该频率不超过外设的最高工作频率。
- **总线分层结构中的一环**：与 [[AHB]]、[[HCLK]]、[[SYSCLK]] 一同构成 [[时钟树]] 的时钟分发与总线拓扑骨架。

## 应用

- **低速外设挂载**：用于连接 UART、定时器、GPIO、I²C、SPI 等对时钟频率要求较低的外设。
- **时钟树配置**：在配置 [[时钟树]] 时，通过设定 APB 预分频器（[[Prescaler]]）的值，确定 PCLK 频率，从而在系统性能与功耗之间取得平衡，并校验各外设时钟是否越限。
- **功耗优化**：在对功耗敏感的场景中，利用 APB 的低功耗特性与分频机制降低外设域的动态功耗。
- **外设兼容性设计**：借助 APB 的简化协议与广泛兼容性，接入第三方或跨系列的成熟外设 IP。

## 相关概念

- [[concepts/ahb|AHB]]
- [[concepts/sysclk|SYSCLK]]
- [[concepts/hclk|HCLK]]
- [[concepts/prescaler预分频器|Prescaler（预分频器）]]
- [[concepts/时钟树|时钟树]]

## 相关实体

## 来源提及

- "在STM32微控制器中，AHB（**Advanced High-performance Bus** ，高级高性能总线） 和 APB（**Advanced Peripheral Bus** ，高级外设总线） 是 片上总线架构 的核心组成部分，用于连接 CPU、内存和外设，实现数据传输。AHB专注于高带宽、低延迟，APB专注于低功耗、外设兼容性。" — [[stm32/时钟树详解|时钟树详解]]
- "它是STM32的主时钟源，是CPU（Cortex-M内核）运行的基准时钟，也是其他所有时钟（如HCLK、PCLK）的源头。" — [[stm32/时钟树详解|时钟树详解]]
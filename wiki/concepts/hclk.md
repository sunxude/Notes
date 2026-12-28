---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "AHB Clock"
  - "高速总线时钟"
  - "AHB时钟"
sources:
  - "[[sources/时钟树详解_74d192]]"

generation_complete: true
---

# HCLK

## 定义

HCLK 是高速总线（AHB 总线）的时钟，由 [[SYSCLK]] 经过 [[Prescaler|AHB Prescaler（AHB 分频器）]]分频得到。其分频系数可配置为 1、2、4、8、16、64、128、256、512，默认采用 1 分频，即 HCLK = SYSCLK。

HCLK 既为连接在 [[AHB]] 总线上的高带宽外设提供时钟，同时也是 CPU 的"总线接口时钟"——CPU 通过 AHB 总线访问内存和外设时所依赖的时钟。

## 关键特征

- **来源明确**：唯一来源为 [[SYSCLK]]，经由 AHB Prescaler 分频产生，本身不是独立振荡源。
- **分频系数离散可配**：可选值为 1、2、4、8、16、64、128、256、512，覆盖从 1:1 到 1:512 的宽范围。
- **默认 1 分频**：复位或默认配置下 HCLK = SYSCLK，即总线与系统同频运行。
- **总线接口时钟属性**：决定 CPU 经 AHB 访问内存与外设的时序节奏，而不只是某个外设的工作频率。
- **驱动高带宽负载**：服务于 SRAM、Flash、DMA 控制器、SDIO、ETH、Timer 等对带宽敏感的对象。
- **性能调节点**：是 SYSCLK 性能与总线负载之间的折中点，分频过大会拖慢内存访问速度与外设吞吐能力。

## 应用

- **内存访问时序设定**：配置 SRAM、Flash 的读写时序参数时，需以 HCLK 频率为基准计算等待周期。
- **DMA 传输带宽规划**：DMA 控制器挂载于 AHB，其搬运速率受 HCLK 约束，高吞吐场景通常保持高分频比（即接近 1 分频）。
- **高速外设时钟供给**：为 SDIO、ETH 等需要大带宽的外设提供工作时钟。
- **功耗与性能权衡**：在不需要满速总线时增大分频系数，以降低总线侧动态功耗；在性能优先时保持默认 1 分频。
- **时钟树设计**：作为 [[时钟树]] 中 SYSCLK 到 [[APB]] 域之间的中间节点，衔接高速域与低速外设域。

## 相关概念

- [[concepts/sysclk|SYSCLK]]
- [[concepts/ahb|AHB]]
- [[concepts/prescaler预分频器|Prescaler（预分频器）]]
- [[concepts/apb|APB]]
- [[concepts/pll|PLL]]
- [[concepts/时钟树|时钟树]]

## 相关实体

## 来源提及

- "HCLK高速总线的时钟，由SYSCLK经过 AHB Prescaler（AHB分频器） 分频得到，分频系数可配置为1、2、4、8、16、64、128、256、512（默认1分频，即HCLK = SYSCLK）。" — [[stm32/时钟树详解|时钟树详解]]
- "该时钟**为连接在AHB总线上的高带宽外设提供时钟**，同时也是CPU的"总线接口时钟"（CPU通过AHB总线访问内存和外设）。再直白点说就是，驱动AHB总线及外设：如SRAM、Flash、DMA控制器、SDIO、ETH、Timer等需要高带宽的外设。" — [[stm32/时钟树详解|时钟树详解]]
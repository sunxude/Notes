---
type: concept
created: 2026-12-15
updated: 2026-12-15
generation_complete: true
sources:
  - "[[sources/项目所遇到的问题_321c70]]"
tags:
  - "term"
aliases:
  - "模数转换器"
  - "Analog-to-Digital Converter"
  - "模数转换"
---

# ADC

## 定义

ADC（Analog-to-Digital Converter，模数转换器）是嵌入式项目中用于将模拟信号转换为数字量的外设。在本项目的笔记中，ADC 是"关于 ADC"小节的讨论对象，其重点并非转换原理本身，而是 ADC 与 [[DMA]] 配合工作时的配置方式。

## 关键特征

- **与 DMA 协同工作**：ADC 的连续采样通常依赖 [[DMA]] 搬运转换结果，避免 CPU 频繁介入。
- **DMA 需配置为循环模式**：笔记明确指出，配置 ADC 时如果使用 DMA，必须把 DMA 配置成 [[circular|circular（循环）模式]]；否则只会读取一次数值，之后程序就会卡住。
- **需使能 DMA Continuous Requests**：除循环模式外，还必须使能 [[DMA Continuous Requests]] 选项，才能保证连续转换请求被正确响应。
- **配置项耦合性强**：上述两项设置缺一不可，共同决定了 ADC 能否持续、稳定地产生转换数据。
- **使用前必须校准**：ADC 在开始使用之前必须先执行 `HAL_ADCEx_Calibration_Start(&hadc1, ADC_SINGLE_ENDED);` 进行校准，这是与 DMA 配置并列的前置配置要求。
## 应用

- 需要连续采集模拟量的嵌入式外设场景（如传感器采样、电压/电流监测）。
- 任何希望通过 DMA 自动搬运 ADC 转换结果、减少 CPU 干预并避免单次读取后程序阻塞的实现中。
- 作为排查"ADC 只采样一次即卡死"类问题的配置检查要点。

## 相关概念

- [[concepts/dma|DMA]]
- [[concepts/circular|circular]]
- [[concepts/dma-continuous-requests|DMA Continuous Requests]]
- [[concepts/校准|校准]]

## 相关实体

## 来源提及

- "### 关于[[ADC]]" — [[stm32/项目所遇到的问题|项目所遇到的问题]]
- "配置的时候用DMA一定要用circular，不然只会读取一次值就会卡着，**DMA Continuous Requests**也要使能" — [[stm32/项目所遇到的问题|项目所遇到的问题]]
- "使用之前一定要校准" — [[stm32/项目所遇到的问题|项目所遇到的问题]]
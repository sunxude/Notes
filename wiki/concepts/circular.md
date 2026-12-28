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
  - "循环模式"
  - "DMA 循环模式"
  - "Circular Mode"
---

# circular

## 定义

circular 指 DMA（直接存储器访问）的循环传输模式（Circular Mode），即 DMA 在完成一轮传输后自动将传输计数器复位并重新开始搬运数据，而不是在单次传输完成后停止。在 STM32 中，它是 DMA 传输模式的一种配置取值，用于设置 DMA 通道的工作方式。在笔记中，它是“关于 ADC”小节列出的关键配置项之一，与 [[concepts/dma-continuous-requests|DMA Continuous Requests]] 一同构成 ADC 连续采样场景下必须满足的配置条件。

## 关键特征

- **自动重复传输**：一轮数据传输结束后 DMA 自动重置并继续下一轮，无需软件重新触发。
- **持续数据流**：适用于需要不间断搬运数据的场景，避免采样流程因单次传输结束而中断。
- **配置强制项**：笔记明确指出，配置 DMA 时一定要使用 circular；若使用单次传输模式，程序只会读取一次数值之后就卡住，无法持续采集。
- **与其他配置项配套**：必须与 [[concepts/dma-continuous-requests|DMA Continuous Requests]] 一起设置，才能保证 ADC 连续采样链路正常工作；仅使能 circular 而不同时使能 DMA Continuous Requests，无法形成连续的转换请求。
- **容易被忽略的关键设置点**：circular 属于低功耗与 ADC 采集配置中容易被忽略、但影响显著的设置项，遗漏后会直接表现为采集只进行一次便停滞。

## 应用

- **ADC 连续采样**：ADC 周期性产生转换结果，由 DMA 在循环模式下持续将结果搬运至内存缓冲区，供程序随时读取。
- **多通道数据采集**：需要在后台不间断记录传感器数据时，循环模式可减少 CPU 干预。
- **实时信号处理**：配合双缓冲区或半传输中断，实现采集与处理的流水线作业。
- **低功耗采集场景**：在低功耗设计中，通过 circular 配合 DMA Continuous Requests，可在少占用 CPU 的情况下维持 ADC 连续采样。

## 相关概念

- [[concepts/adc|ADC]]
- [[concepts/dma|DMA]]
- [[concepts/dma-continuous-requests|DMA Continuous Requests]]
- [[concepts/校准|ADC 校准]]
- [[concepts/校准|校准]]

## 相关实体

- [[entities/hal_adcex_calibration_start|HAL_ADCEx_Calibration_Start]]

## 来源

- 笔记在“关于 ADC”小节中强调配置 DMA 时一定要用 circular，否则只会读取一次数值之后程序就会卡着 — 项目所遇到的问题
- 在该节中补充：HAL_ADCEx_Calibration_Start 是 circular 配置同一流程中的关联实体 — [[entities/hal_adcex_calibration_start|HAL_ADCEx_Calibration_Start]]
- ADC 配合 DMA 采集的完整配置流程中，须先调用 HAL_ADCEx_Calibration_Start(&hadc1, ADC_SINGLE_ENDED) 完成校准，随后将 DMA 配置为 circular 并同时使能 DMA Continuous Requests，三者共同构成 ADC 连续采样的前置条件 — 项目所遇到的问题
- 原文引述：“配置的时候用DMA一定要用circular，不然只会读取一次值就会卡着，**DMA Continuous Requests**也要使能”，出自“关于 ADC”小节 — 项目所遇到的问题

## 来源提及

- "配置的时候用DMA一定要用circular，不然只会读取一次值就会卡着，**DMA Continuous Requests**也要使能" — [[stm32/项目所遇到的问题|项目所遇到的问题]]
- "### 关于[[ADC]]" — [[stm32/项目所遇到的问题|项目所遇到的问题]]
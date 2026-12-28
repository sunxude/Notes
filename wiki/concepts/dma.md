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
  - "直接存储器访问"
  - "Direct Memory Access"
  - "DMA 模式"
---

# DMA

## 定义

DMA（Direct Memory Access，直接存储器访问）是用于在外设与存储器之间直接搬运数据、无需 CPU 逐次干预的数据传输机制。在本知识库的来源笔记中，DMA 是 [[ADC]] 配置场景下唯一被点名的数据传输手段，用于支撑 ADC 的连续采样流程。

## 关键特征

- **循环模式要求**：配置时必须使用 [[circular]]（循环）模式，否则只能读取一次值便会卡住，无法持续搬运后续转换结果。
- **连续请求使能**：必须使能 [[DMA Continuous Requests|DMA 连续请求]]，使 ADC 在每次转换完成后都能持续发起传输请求。
- **保障连续性**：上述两条配置要点共同保证 ADC 的连续采样流程不会在首次转换后停滞。
- **非独立小节**：来源笔记未为 DMA 单独设节，其配置要求附着于 ADC 小节中说明。
- **「现象—对策」对应关系**：在来源笔记《项目所遇到的问题》中，DMA 配置是唯一明确给出「错误现象—配置对策」对应关系的外设配置细节——不使用 circular 模式时，现象为只读取一次值便卡住，对策为改用 circular 模式并使能 DMA Continuous Requests。
## 应用

- **ADC 连续采样**：在 ADC 需要反复采样并持续输出数据的场景中，配合循环模式 DMA 与连续请求使能，将转换结果自动搬运至内存，避免 CPU 轮询或中断处理造成的流程中断。
- **一次性读取之外的场景**：任何需要多次、连续获取外设数据的场合，都应优先检查 DMA 是否已置于循环模式而非单次模式。

## 相关概念

- [[concepts/adc|ADC]]
- [[concepts/circular|circular]]
- [[concepts/dma-continuous-requests|DMA Continuous Requests]]

## 相关实体

## 来源提及

- "配置的时候用DMA一定要用circular，不然只会读取一次值就会卡着，**DMA Continuous Requests**也要使能" — [[stm32/项目所遇到的问题|项目所遇到的问题]]
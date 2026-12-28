---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "波特率预分频器"
  - "Baud Rate Prescaler"
  - "BRP寄存器"
sources:
  - "[[sources/stm32各外设计算方法_453dbc]]"

generation_complete: true
---

# BRP

## 定义

BRP（Baud Rate Prescaler，波特率预分频器）是 CAN 控制器中用于对总线时钟进行分频、从而产生[[时间量子]]的寄存器字段。源文件给出的关系为：

> TQ = 时间量子 = (BRP + 1) / APB1时钟

即单个时间量子的长度由 (BRP + 1) 与 [[APB1时钟]]频率的比值决定。

## 关键特征

- **分频属性**：BRP 是对 [[APB1时钟]] 的分频系数，实际分频比为 (BRP + 1)，因此 BRP 取值从 0 开始计数。
- **决定时间量子尺度**：BRP 越小，单个时间量子越短；BRP 越大，单个时间量子越长。
- **与波特率成反比关系**：在每位包含的 TQ 总数固定的前提下，BRP 越小则[[波特率]]越高，反之亦然。
- **位时序自由度的组成部分**：BRP 与 TSEG1、TSEG2 共同构成 CAN [[位时间]]配置的全部可调参数。
- **与 FDCAN 公式的对应**：BRP 对应 FDCAN 位时序计算公式中的 Prescaler 项。
- **受时钟约束**：其有效取值受 APB1 总线频率与目标波特率的联合约束，不能独立任意选取。

## 应用

- **CAN 波特率配置**：配置 CAN 通信时，必须先根据 [[APB1时钟]] 频率与目标[[波特率]]反推出合适的 BRP，再在 BRP 确定的时间量子基础上分配各时间段（TSEG1、TSEG2）的长度。
- **位时序参数整定**：在采样点位置需要微调时，通过调整 BRP 与各时间段的比例，可在保持目标波特率的同时满足采样点要求。
- **跨时钟域移植**：当系统主频或 APB1 分频改变时，需重新计算 BRP 以维持原有波特率。
- **波特率误差评估**：通过比较由 BRP 推导出的实际波特率与标称波特率的偏差，判断配置是否满足通信容差。

## 相关概念

- [[concepts/can|CAN]]
- [[concepts/apb1时钟|APB1时钟]]
- [[concepts/时间量子|时间量子]]
- [[concepts/baudrate|波特率]]
- [[concepts/位时间|位时间]]

## 相关实体

## 来源提及

- "TQ = 时间量子 = (BRP + 1) / APB1时钟" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "BaudRate = FDCAN_CLK / ((1+TSEG1+TSEG2) * Prescaler)" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
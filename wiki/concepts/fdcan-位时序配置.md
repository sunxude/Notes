---
type: concept
created: 2026-10-21
updated: 2026-10-21
generation_complete: true
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"
  - "[[sources/can_b94ddd]]"
tags:
  - "method"
  - "term"
aliases:
  - "Bit Timing"
  - "波特率计算"
  - "FDCAN 位定时配置"
  - "位时序"
---

# FDCAN 位时序配置

## 定义

FDCAN 位时序配置是指通过标称段（仲裁段）与数据段各自的分频系数和时间段参数，把 FDCAN 内核时钟分配到位时间的同步段、时间段 1 与时间段 2，从而确定通信比特率与采样点位置的过程。其核心参数为 `NominalPrescaler`、`NominalTimeSeg1`、`NominalTimeSeg2` 以及 `DataPrescaler`、`DataTimeSeg1`、`DataTimeSeg2`。

比特率与采样点可分别按以下关系估算：

- 比特率 = 内核时钟 /（分频系数 ×（1 + TimeSeg1 + TimeSeg2））
- 采样点 =（1 + TimeSeg1）/（1 + TimeSeg1 + TimeSeg2）
在 CAN 标准中，一个位由 4 段组成：同步段（SS）、传播时间段（PTS）、相位缓冲段 1（PBS1）和相位缓冲段 2（PSB2）；这四段共同确定一个位的时间长度。采样点落在 PTS 与 PBS1 之后、PSB2 之前；它应位于位周期的 75%~90%，高速 CAN（ISO 11898-2）推荐 87.5%，容错 CAN（ISO 11898-3）推荐 80%。位速率是指发送单元在非同步情况下每秒发送的位数；一个位的时间长度即位速率的倒数。
## 关键特征

- **双段独立配置**：仲裁段与数据段使用各自的分频系数和时间段参数，因此 CAN FD 可以在同一帧内采用不同的比特率。
- **参数成组出现**：每组包含一个分频系数和两个时间段参数，共同决定一个相位内的位时间长度。
- **直接决定比特率**：分频系数与时间段总和构成位时间对内核时钟周期的分频比。
- **直接决定采样点**：TimeSeg1 与 TimeSeg2 的比例决定采样点在位时间中的位置，影响抗干扰能力与同步余量。
- **高速段需与 TDC 配合**：数据段比特率较高时，仅配置位时序不足以补偿收发器环路延迟，还需设置 [[TDC（Transmit Delay Compensation）]] 的 TDCO 值。
- **可复核性**：配置结果可通过公式计算，并借助示波器、回环测试或通信误码统计进行验证。
- **标准分段与 MCU 字段的映射待确认**：笔记留下疑问“stm32将PTS和PBS1合到一起了？”——暗示 STM32 FDCAN 的寄存器/HAL 字段中传播时间段与相位缓冲段 1 可能被合并为同一参数（对应 TimeSeg1），该映射关系决定如何把 CAN 标准分段参数换算为 STM32 实际配置值。
## 应用

在 [[STM32G474VET6]] 的 FDCAN 初始化中，位时序配置用于设定 CAN FD 的仲裁段与数据段速率。本记录中的典型配置为：

| 参数组 | 分频系数 | TimeSeg1 | TimeSeg2 | 结果 |
|---|---|---|---|---|
| 仲裁段 | 2 | 59 | 20 | 1 Mbps，采样点 75% |
| 数据段 | 1 | 27 | 4 | 5 Mbps，采样点 87.5% |

内核时钟为 160 MHz 时，上述参数分别得到 1 Mbps 与 5 Mbps 的比特率。作者核对后写下“波特率计算正确”的结论，从而把问题范围从“速率配置错误”排除，转而指向 TDC 缺失、帧尾错误与对端时序兼容性等方向。该配置方法常用于：

- CAN FD 节点初始化与波特率参数生成；
- 仲裁段低速、数据段高速的非对称速率设计；
- 通信异常时对位时序与采样点进行复核；
- 评估位时序参数与 TDCO 取值对高速 CAN FD 链路稳定性的共同影响。
在 [[STM32G474VET6]] 等 STM32 器件上使用 HAL 库编写程序时，[[HAL_FDCAN_Init]]() 内部已对相关成员变量执行了 -1 操作，因此配置分频系数、数据时间段等参数时无需再自行减 1，参数该是 3 就填 3。
## 相关概念

- [[concepts/仲裁段|仲裁段]]
- [[concepts/数据段|数据段]]
- [[concepts/采样点|Sample Point]]
- [[concepts/tdctransmit-delay-compensation|TDC（Transmit Delay Compensation）]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]

## 来源提及

- "NominalPrescaler = 2;" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "FDCAN Kernel Clock：" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "波特率计算正确。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "同步段(SS) | 传播时间段(PTS) |相位缓冲段1(PBS1) | 相位缓冲段2(PSB2) ==stm32将PTS和PBS1合到一起了？==" — [[通信/CAN|CAN]]
- "发送单元在非同步的情况下发送的每秒钟的位数称为位速率。一个位可分为 4 段" — [[通信/CAN|CAN]]
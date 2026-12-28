---
type: entity
created: 2026-10-21
updated: 2026-10-21
tags: [event]
aliases:
  - "STM32G474 CANFD 调试记录"
  - "JH11 CAN FD 调试"
  - "FDCAN 控制 JH11 调试记录"
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"

generation_complete: true
---

# STM32G474_CANFD_JH11_调试记录

## 描述

本页记录一次嵌入式现场调试事件：使用 [[STM32G474VET6]] 的 FDCAN 外设，以 CAN FD 方式（仲裁段 1 Mbps、数据段 5 Mbps）控制 [[达妙 JH11 电机]] 时出现的总线异常及排查过程。逻辑分析仪波形显示，STM32 发出控制帧、JH11 回复 MASTERID 与状态数据之后，在 ACK 位之前约 200 ns，总线被拉到显性位又恢复隐性位，随后分析仪报 Error。

作者判断这更可能是总线上真实发生了 CAN 错误，而非逻辑分析仪误判：200 ns 恰好等于 5 Mbps 数据段的一个位时间，符合节点检测到协议错误后主动发送 Error Flag 的行为，出错点大致在 CRC Delimiter / ACK / ACK Delimiter / EOF 附近。文中核对了位时序参数——160 MHz 内核时钟下，仲裁段预分频 2、TimeSeg1=59、TimeSeg2=20 得到 1 Mbps、采样点 75%；数据段预分频 1、TimeSeg1=27、TimeSeg2=4 得到 5 Mbps、采样点 87.5%，波特率计算无误；收发器 [[TCAN1642]] 支持 CAN FD，因此未被列为主要怀疑对象。

调试记录给出的主要排查手段有两条：一是在 `HAL_FDCAN_Start` 之前开启 TDC（发送延迟补偿），二是读取 FDCAN Protocol Status 中的 LEC/DLEC 错误码，据此判断错误类型属于 ACK、Form、Bit、CRC 还是 Stuff 错误。

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]
- [[entities/达妙-jh11-电机|达妙 JH11 电机]]
- [[entities/tcan1642|TCAN1642]]

## 相关概念
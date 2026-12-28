---
type: entity
created: 2026-10-21
updated: 2026-10-21
generation_complete: true
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"
  - "[[sources/can_b94ddd]]"
tags:
  - "product"
aliases:
  - "HAL 库"
  - "HAL_FDCAN"
  - "STM32Cube HAL"
  - "HAL库"
---

# STM32 HAL 库

## 描述

STM32 HAL 库（Hardware Abstraction Layer）是 ST 随 STM32Cube 体系提供的硬件抽象层固件库，为 [[STM32G474VET6]] 等 MCU 的外设提供统一的高层 API。在本页对应的调试记录中，用户完全通过其 FDCAN 系列 API 完成 CAN FD 控制器的初始化、启动与状态读取：`HAL_FDCAN_Start()` 启动控制器，`HAL_FDCAN_ConfigTxDelayCompensation()` 与 `HAL_FDCAN_EnableTxDelayCompensation()` 开启发送延迟补偿，`HAL_FDCAN_GetProtocolStatus()` 读取 [[协议状态读取（FDCAN Protocol Status）|协议状态]] 结构体 `FDCAN_ProtocolStatusTypeDef`。作者建议把 TDC 相关配置放进 `MX_FDCAN1_Init()` 的 `USER CODE BEGIN FDCAN1_Init 2` 区域，或在 `MX_FDCAN1_Init()` 之后、`HAL_FDCAN_Start()` 之前调用，以保证 [[TDC（Transmit Delay Compensation）|TDC]] 在通信开始前生效。这套 API 是排查本次 [[TCAN1642]] 收发器中 [[达妙 JH11 电机]] 通信所出现的 ACK 前异常显性位与 Error 现象的主要软件抓手，配合读取 [[LEC]] 与 [[DLEC]] 可判断错误来源。

在工程实践中，使用 HAL 库编写程序时 `HAL_FDCAN_Init()` 内部已经对相关成员变量做了减一处理，因此配置分频、数据时间段等参数时无需再自行减一，该填 3 就填 3。笔记同时提出待确认疑问：“同步段(SS) | 传播时间段(PTS) | 相位缓冲段1(PBS1) | 相位缓冲段2(PSB2) ==stm32将PTS和PBS1合到一起了？==”，暗示 HAL 库的时序字段划分可能与 CAN 标准四段式位时序并非一一对应。
## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]
- [[entities/tcan1642|TCAN1642]]
- [[entities/达妙-jh11-电机|达妙 JH11 电机]]

## 相关概念

- [[concepts/协议状态读取fdcan-protocol-status|协议状态读取（FDCAN Protocol Status）]]
- [[concepts/tdctransmit-delay-compensation|TDC（Transmit Delay Compensation）]]
- [[concepts/lec|LEC]]
- [[concepts/dlec|DLEC]]

## 来源提及

- "在 `HAL_FDCAN_Start()` 前配置：" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "HAL_FDCAN_ConfigTxDelayCompensation(&hfdcan1, 0, 7);
HAL_FDCAN_EnableTxDelayCompensation(&hfdcan1);" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "HAL_FDCAN_GetProtocolStatus(&hfdcan1, &ps);" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
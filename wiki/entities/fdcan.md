---
type: entity
created: 2026-10-21
updated: 2026-10-21
sources:
  - "[[sources/can_fd与stm32_jh11问答整理_16ab3b]]"
tags:
aliases:
  - "FDCAN 外设"
  - "CAN FD 控制器"
  - "Flexible Data Rate CAN"
generation_complete: true
---

# FDCAN

## 描述

FDCAN（Flexible Data Rate CAN）是 [[STM32G474VET6|STM32G474VET6]] 内部集成的可变速率 CAN 控制器外设，在本文所述的调试场景中，它是 STM32 侧全部总线行为的执行者：位时序配置、帧收发、错误管理与 FIFO 调度均由该外设完成，而非外部独立 CAN 控制器。

在配置层面，FDCAN 支持两套彼此独立的位时序参数——仲裁段与数据段各一套，从而在单帧内实现速率切换：文中采用的设置为仲裁段 1 Mbit/s、数据段 5 Mbit/s，即典型的 [[CAN FD|CAN FD]] 高速数据相位。数据段的速率切换依赖 [[BRS|BRS]] 位，其采样点与相位缓冲需与 [[位时序|位时序]] 参数一并核算，否则会引入采样错误。

在可靠性机制层面，FDCAN 提供自动重传（Automatic Retransmission）控制、错误计数与状态迁移（Error Active / Error Passive / Bus Off）以及发送 FIFO 管理。当发送 FIFO 被塞满时，相应的 HAL 调用可能直接返回 `HAL_ERROR`，此时帧并未真正发出，需要在应用层检查返回值并等待 FIFO 空位。

调试中有一个容易误判的现象：若分析仪只单独解码 FDCAN 的 TX 引脚，会观察到 NAK/Error 之类的异常，因为该引脚上看不到接收节点经收发器回传到 RX 的显性 ACK 位。换言之，[[ACK Error|ACK Error]] 的判定必须以总线（收发器后端）波形为准，而不能仅凭 TX 引脚判断。

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]
- [[entities/达妙-jh11-电机|JH11 电机]]

## 相关概念

- [[concepts/can-fd|CAN FD]]
- [[concepts/位时序|位时序]]
- [[concepts/发送错误计数tec|发送错误计数（TEC）]]
- [[concepts/ack-error|ACK Error]]
- [[concepts/brs|BRS]]

## 来源

- [[sources/can_fd与stm32_jh11问答整理_16ab3b|CAN FD 与 STM32 / JH11 问答整理]] —— 本页事实依据的原始问答记录。

## 来源提及

- "STM32 FDCAN 启用自动重传时，未成功的报文会在总线重新空闲后再次发送，例如：" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "STM32 FDCAN_TX是否真正连接到收发器TXD，是否存在焊接、引脚复用、断线或接错型号管脚的问题。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
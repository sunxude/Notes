---
type: concept
created: 2026-10-21
updated: 2026-10-21
tags: [term]
aliases:
  - "ACK 错误"
  - "应答错误"
  - "Acknowledge Error"
sources:
  - "[[sources/can_fd与stm32_jh11问答整理_16ab3b]]"

generation_complete: true
---

# ACK Error

## 定义

ACK Error（应答错误）是 CAN/CAN FD 发送节点在 ACK Slot 输出隐性位后，回读总线仍为隐性时检测到的发送错误。它表示报文未被至少一个其他节点以显性位正确应答。

## 关键特征

- 检测条件：发送节点在 ACK Slot 发送隐性位，回读结果仍为隐性。
- 正常应答：ACK Slot 中 TX 为隐性、RX 为显性，属于正常 ACK，不触发错误帧，也不增加错误计数。
- 错误方向：属于发送侧错误，主要增加 [[发送错误计数（TEC）]]，而不是对等增加接收侧计数。
- 错误处理：检测到 ACK Error 后通常触发 [[错误帧]]，并使 TEC 累积。
- 重传行为：若启用自动重传，节点会反复发送同一报文；持续失败会使 TEC 继续增加。
- 状态演进：持续 ACK Error 可使节点从 Error Active 经 Error Passive 最终进入 [[Bus-Off]]。
- 与 [[位错误]] 的区别：ACK Error 发生在 ACK Slot 的应答检查阶段，而不是普通数据位的位电平比较阶段。

## 应用

- 诊断单节点 CAN 总线或对端断电：发送节点始终收不到显性 ACK，会持续检测 ACK Error、TEC 增加并重传。
- 解释 JH11 断电现象：[[STM32G474VET6]] 与 [[JH11 电机]] 通信时，电机侧不上电导致无节点应答，发送端表现为 ACK Error 累积，最终可能进入 Bus-Off。
- 区分正常应答与错误：ACK Slot 中 TX 隐性、RX 显性为正常 ACK；TX 隐性、RX 隐性才对应 ACK Error。
- 分析错误计数与恢复策略：结合 TEC、自动重传和 Bus-Off 恢复机制定位通信故障。

## 相关概念

- [[concepts/发送错误计数tec|发送错误计数（TEC）]]
- [[concepts/bus-off|Bus-Off]]
- [[concepts/error-flag|错误帧]]
- [[concepts/位错误|位错误]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]
- [[entities/达妙-jh11-电机|JH11 电机]]

## 来源提及

- "真正的 ACK Error 属于发送错误，TEC通常增加，控制器在启用自动重传时反复重发。持续失败可能使节点经历 Error Active、Error Passive，最终进入 Bus-Off。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "**ACK Slot：正常 ACK。**发送节点在 ACK Slot 主动发送隐性位，正确接收该帧的接收节点发送显性位。此处 TX 隐性、RX 显性是协议规定的正常现象。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
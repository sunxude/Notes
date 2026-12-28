---
type: concept
created: 2026-10-21
updated: 2026-10-21
tags: [term]
aliases:
  - "TEC"
  - "Transmit Error Counter"
  - "发送错误计数器"
sources:
  - "[[sources/can_fd与stm32_jh11问答整理_16ab3b]]"

generation_complete: true
---

# 发送错误计数（TEC）

## 定义

发送错误计数（TEC，Transmit Error Counter）是 CAN 控制器内部维护的发送错误计数器，通常为 8 位，用于累计节点在发送报文过程中检测到的错误事件。TEC 与 [[接收错误计数（REC）]] 共同构成 CAN 节点错误状态的量化依据，其数值直接决定节点处于 Error Active、[[Error Passive]] 还是 [[Bus-Off]] 状态。

## 关键特征

- 位于 CAN 控制器内部，按发送侧错误事件累加，反映节点发送通道的可靠性。
- 状态阈值明确：在 REC 同样低于 128 的前提下，TEC 小于 128 时通常处于 Error Active；TEC 达到或超过 128 后可进入 [[Error Passive]]；TEC 大于 255 时进入 [[Bus-Off]]。
- 按 CAN 错误界定规则，发送器检测到错误时 TEC 通常增加 8，成功发送一帧后减 1，因此持续发送故障会使其快速累积。
- 发送侧错误是 TEC 增长的主要来源，典型包括 [[ACK Error]] 与数据字段中的 [[位错误]]。
- TEC 与 [[接收错误计数（REC）]] 独立计数，诊断时需同时观察两者变化趋势，以区分故障位于发送路径还是接收路径。
- 进入 [[Bus-Off]] 后，节点需按 CAN 规范完成恢复流程（检测 128 次连续 11 个隐性位）才能重新接入总线。

## 应用

- **发送错误归因**：当总线出现 [[ACK Error]] 或数据字段 [[位错误]] 时，这些错误属于发送侧错误，应优先观察 TEC 的增长，而不是只关注 [[接收错误计数（REC）]]。
- **纠正诊断误区**：文中特别纠正“断电时主要增加 REC”的误解，指出 [[ACK Error]] 与数据字段 [[位错误]] 主要推动 TEC 增长，因此不能仅凭 REC 判断故障来源。
- **链路层通信诊断**：若 RX 显示正常 ACK，且 TEC、REC 均不增长，可判定链路层通信成功；反之，TEC 持续增长则提示发送路径存在持续性错误。
- **同 ID 冲突分析**：当同 ID 冲突持续存在时，错误计数会不断累积，达到阈值后节点进入 [[Error Passive]] 或 [[Bus-Off]]，可据此判断冲突的严重程度。
- **控制器调试**：在 [[STM32G474VET6]] 等 CAN 控制器的开发与现场排查中，TEC 可作为错误状态监控和故障定位的关键寄存器指标。

## 相关概念

- [[concepts/接收错误计数rec|接收错误计数（REC）]]
- [[concepts/ack-error|ACK Error]]
- [[concepts/bus-off|Bus-Off]]
- [[concepts/error-passive|Error Passive]]
- [[concepts/位错误|位错误]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]

## 来源

- “错误计数小于 128 时通常处于 Error Active；TEC 达到或超过 128 后可进入 Error Passive；TEC 大于 255 时进入 Bus-Off”  
  “断电时主要增加 REC”  
  “RX 显示正常 ACK 且 TEC、REC 均不增长，可判定链路层通信成功”  
  “同 ID 冲突持续时，也是错误计数累积到阈值才导致节点进入 Error Passive 或 Bus-Off” — [[sources/can_fd与stm32_jh11问答整理_16ab3b|CAN FD 与 STM32 JH11 问答整理]]

## 来源提及

- "主要增加 **TEC**。STM32是发送节点，因 ACK Slot 没有其他节点拉成显性而检测到 ACK Error，属于发送错误。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "常见状态阈值可概括为：错误计数小于 128 时通常处于 Error Active；TEC 达到或超过 128 后可进入 Error Passive；TEC 大于 255 时进入 Bus-Off。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
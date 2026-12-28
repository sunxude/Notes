---
type: source
created: 2026-10-21
updated: 2026-10-21
sources:
  - "[[entities/stm32g474vet6]]"
  - "[[entities/达妙-jh11-电机]]"
  - "[[entities/tcan1642]]"
  - "[[entities/逻辑分析仪]]"
  - "[[concepts/can-fd]]"
  - "[[concepts/tdctransmit-delay-compensation]]"
  - "[[concepts/lec]]"
  - "[[concepts/dlec]]"
tags: [other]
aliases:
  - "STM32G474 CAN FD 达妙 JH11 调试记录"
  - "CAN FD 帧尾 Error 排查记录"
contentHash: 895-ce0e44ee
source_file: "[[通信/STM32G474_CANFD_JH11_调试记录.md]]"
generation_complete: true
---

# STM32G474 + CAN FD + 达妙 JH11 电机调试记录 - 摘要

## 来源

- 原始文件: [[通信/STM32G474_CANFD_JH11_调试记录.md]]
- 已摄入: 2026-10-21

## 核心内容

本记录描述一次嵌入式现场调试：以 [[entities/stm32g474vet6|STM32G474VET6]] 的片上 FDCAN 外设，通过 [[concepts/can-fd|CAN FD]]（仲裁段 1 Mbps / 数据段 5 Mbps）控制 [[entities/达妙-jh11-电机|达妙 JH11 电机]]。[[entities/逻辑分析仪|逻辑分析仪]] 捕捉到：STM32 发出控制帧、电机回复 MASTERID 与状态数据后，在 ACK 位之前约 **200 ns** 总线被拉至显性位又恢复隐性位，随后报 Error。作者判断这**更可能是总线上真实发生的 CAN 错误**，而非仪器误判——因为 200 ns 恰好等于 5 Mbps 数据段的一个位时间，符合节点检测到协议错误后主动发送 [[concepts/error-flag|Error Flag]] 的行为，出错点大致在 [[concepts/crc-delimiter-ack-ack-delimiter-eof|CRC Delimiter / ACK / ACK Delimiter / EOF]] 附近。

文中核对了 [[concepts/fdcan-位时序配置|FDCAN 位时序配置]]：160 MHz 内核时钟下，仲裁段 2/59/20 得 1 Mbps、采样点 75%，数据段 1/27/4 得 5 Mbps、采样点 87.5%，波特率计算无误；[[entities/tcan1642|TCAN1642]] 支持 CAN FD，故非主要怀疑对象。给出的两个排查手段为：在 `HAL_FDCAN_Start()` 前开启 [[concepts/tdctransmit-delay-compensation|TDC 发送延迟补偿]]，以及通过 [[concepts/协议状态读取fdcan-protocol-status|协议状态读取]] 取得 [[concepts/lec|LEC]] 与 [[concepts/dlec|DLEC]] 错误码。

## 关键实体

- [[entities/stm32g474vet6|STM32G474VET6]] — 主控 MCU，负责按 CAN FD 发送控制帧
- [[entities/达妙-jh11-电机|达妙 JH11 电机]] — 总线对端节点，问题出现在其回复帧
- [[entities/tcan1642|TCAN1642]] — CAN FD 收发器，支持 CAN FD 故被排除为主要故障源
- [[entities/stm32-hal-库|STM32 HAL 库]] — 开启 TDC、读取协议状态的 API 载体
- [[entities/逻辑分析仪|逻辑分析仪]] — 波形观测工具，其"Error"判读是讨论起点

## 关键概念

- [[concepts/can-fd|CAN FD]] — 双速率总线标准，本例为 1 Mbps / 5 Mbps
- [[concepts/仲裁段|仲裁段]] / [[concepts/数据段|数据段]] — 前者的时序容忍度远高于后者
- [[concepts/采样点|Sample Point]] — 仲裁段 75%、数据段 87.5%
- [[concepts/显性位与隐性位|显性位与隐性位]] — 200 ns 显性脉冲是分析的核心证据
- [[concepts/error-flag|Error Flag]] — 作者认定该脉冲是控制器主动发出的错误帧
- [[concepts/crc-delimiter-ack-ack-delimiter-eof|CRC Delimiter / ACK / ACK Delimiter / EOF]] — 最可疑的出错区域
- [[concepts/传播延迟|传播延迟]] — 决定 TDCO 取值的硬件参数
- [[concepts/can-错误类型ack-error-form-error-bit-error-crc-error-stuff-error|CAN 错误类型]] — LEC/DLEC 可区分的五类错误

## 要点

- **现象**：ACK 位之前约 200 ns 出现显性脉冲，随后逻辑分析仪报 Error。
- **结论**：倾向真实 CAN Error，200 ns 恰为 5 Mbps 一个位时间，属控制器主动发 Error Flag；疑似点在帧尾格式字段。
- **时序核对**：160 MHz 下仲裁段 1 Mbps/75%、数据段 5 Mbps/87.5%，波特率计算正确，问题不在速率配置。
- **怀疑顺序**：未开 TDC 导致高速数据段采样问题 > 帧尾 Bit/Form Error > 与 JH11 的采样点兼容性 > 分析仪误判。
- **手段一**：`HAL_FDCAN_Start()` 前调用 `HAL_FDCAN_ConfigTxDelayCompensation(&hfdcan1, 0, 7)` 与 `HAL_FDCAN_EnableTxDelayCompensation(&hfdcan1)`；TDCO=7 仅为验证起始值，最终应按收发器传播延迟计算。
- **手段二（最重要）**：`HAL_FDCAN_GetProtocolStatus()` 读取 `LastErrorCode`(LEC)、`DataLastErrorCode`(DLEC)、`Activity`、`BusOff`，据错误类型定性，勿只依赖波形。

## 来源提及

- "用户使用 **STM32G474VET6** 通过 **CAN FD（1 Mbps 仲裁段 / 5 Mbps 数据段）** 控制达妙 JH11 电机。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "在 ACK 位之前约 **200 ns**，STM32 将总线拉到显性位，再恢复隐性位；" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "200 ns 正好等于 **5 Mbps 数据段一个 Bit 时间**，更像是 STM32 检测到协议错误后主动发送 Error Flag。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "最终建议：优先读取 **LEC / DLEC**，再根据结果继续分析，而不是仅依赖逻辑分析仪波形。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "JH11 电机回复 MASTERID 和状态数据；" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "3.  与 JH11 的时序兼容性问题（Sample Point）；" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "TCAN1642（支持 CAN FD）" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "因此收发器本身不是主要怀疑对象。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "> 注意：TDCO=7 仅作为验证用起始值，最终应根据收发器传播延迟和数据段时序进行计算。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "在 `HAL_FDCAN_Start()` 前配置：" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "HAL_FDCAN_ConfigTxDelayCompensation(&hfdcan1, 0, 7);
HAL_FDCAN_EnableTxDelayCompensation(&hfdcan1);" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "HAL_FDCAN_GetProtocolStatus(&hfdcan1, &ps);" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "逻辑分析仪抓到的现象：" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "随后逻辑分析仪显示 **Error**。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "这是逻辑分析仪误判，还是总线上真的发生了 Error？" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "优先读取 **LEC / DLEC**，再根据结果继续分析，而不是仅依赖逻辑分析仪波形。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "更倾向于 **真实发生了 CAN Error**，而不是逻辑分析仪误判。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "NominalPrescaler = 2;" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "NominalTimeSeg1 = 59;" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
---
type: entity
created: 2026-10-21
updated: 2026-10-21
generation_complete: true
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"
  - "[[sources/can_fd与stm32_jh11问答整理_16ab3b]]"
tags:
  - "product"
aliases:
  - "STM32G474"
  - "STM32G474VE"
  - "STM32G4"
---

# STM32G474VET6

## 描述

STM32G474VET6 是意法半导体（STMicroelectronics）STM32G4 系列的一款微控制器，在本记录中担任控制 [[达妙 JH11 电机|达妙 JH11 电机]]的主控芯片，并通过外接的 [[TCAN1642]] 收发器接入总线。它使用片上 FDCAN 外设以 [[CAN FD]] 协议向电机发送控制帧，仲裁段速率为 1 Mbps、数据段速率为 5 Mbps。源文件给出的位时序参数为：FDCAN 内核时钟 160 MHz，仲裁段预分频 2、TimeSeg1=59、TimeSeg2=20（1 Mbps，[[Sample Point|采样点]] 75%）；数据段预分频 1、TimeSeg1=27、TimeSeg2=4（5 Mbps，采样点 87.5%）。

逻辑分析仪在其发出的帧上观察到：ACK 位之前约 200 ns 总线被拉至显性位、随后恢复隐性位，作者判断这是 MCU 检测到协议错误后主动发出 [[Error Flag]] 的典型动作，并据此排查 [[LEC]]、[[DLEC]] 等协议状态寄存器。调试建议均围绕该芯片的 HAL_FDCAN 接口展开，包括开启 [[TDC（Transmit Delay Compensation）|TDC]] 以补偿收发器环路延迟、以及读取协议状态寄存器定位错误类型。需要注意的是，5 Mbps 数据段下的采样点与环路延迟裕量较小，收发器与布线特性会直接影响通信可靠性。

仲裁阶段，STM32 在仲裁字段发送隐性位却从 RX 读到显性位，说明有其他优先级更高的节点同时在发送；此时 STM32 判定自身仲裁失败，立即停止驱动后续报文、转为接收状态并继续接收获胜节点的完整报文。仲裁失败不属于通信错误，不发送 [[Error Frame]]，也不增加 TEC 或 REC；需等获胜帧的 ACK、EOF 与 3 个隐性位 Intermission 结束、总线重新空闲后，STM32 才可再次参与仲裁。在 ACK Slot 上，STM32 的 TX 仍输出隐性位，接收节点产生的显性 ACK 只通过收发器反映到 RX，因此单独解码 TX 时逻辑分析仪看不到总线 ACK、容易报告 NAK，后续解码也可能连带显示 Error。

当 JH11 断电、STM32 始终收不到 ACK 时，STM32 作为发送节点因 ACK Slot 没有其他节点拉成显性而检测到 ACK Error，属于发送错误，主要增加 TEC；第一次 ACK Error 只增加发送错误计数，持续错误才会逐步经历 Error Active、Error Passive，最终进入 Bus-Off，而 Bus-Off 节点不再发送任何报文、ACK 或 Error Frame。STM32 FDCAN 启用自动重传时，未成功的报文会在总线重新空闲后再次发送；Bus-Off 后程序若持续向发送 FIFO 加入控制帧，报文无法真正发出而逐渐塞满 FIFO，后续 HAL 发送调用可能返回 HAL_ERROR，若程序不检查返回值就会表现为“程序仍在运行，但电机没有反应”。电机重新上电并不会让 STM32 立即退出 Bus-Off，需完成协议与控制器配置要求的恢复过程（自动恢复，或软件检测到 Bus-Off 后停止、重新初始化并启动 FDCAN）。
## 相关实体

- [[entities/达妙-jh11-电机|达妙 JH11 电机]]
- [[entities/tcan1642|TCAN1642]]

## 相关概念

- [[concepts/can-fd|CAN FD]]
- [[concepts/tdctransmit-delay-compensation|TDC（Transmit Delay Compensation）]]
- [[concepts/lec|LEC]]
- [[concepts/dlec|DLEC]]
- [[concepts/采样点|Sample Point]]
- [[concepts/error-flag|Error Flag]]
- [[concepts/发送错误计数|发送错误计数（TEC）]]
- [[concepts/ack-error|ACK Error]]
- [[concepts/bus-off|Bus-Off]]
- [[concepts/位仲裁|仲裁失败/位仲裁]]
- [[concepts/fdcan-自动重传|FDCAN 自动重传]]

## 应用

- "STM32G474VET6 是意法半导体 STM32G4 系列的微控制器，在本记录中担任控制达妙 JH11 电机的主控芯片。" — [[sources/stm32g474_canfd_jh11_调试记录_de6cd8|STM32G474 CAN FD 调试记录]]
- "源文件给出其 FDCAN 内核时钟为 160 MHz，仲裁段预分频 2、TimeSeg1=59、TimeSeg2=20（1 Mbps、采样点 75%），数据段预分频 1、TimeSeg1=27、TimeSeg2=4（5 Mbps、采样点 87.5%）。" — [[sources/stm32g474_canfd_jh11_调试记录_de6cd8|STM32G474 CAN FD 调试记录]]
- "逻辑分析仪在其发送的帧上观察到 ACK 位之前约 200 ns 总线被拉至显性位再恢复隐性位，作者判断这是 MCU 检测到协议错误后主动发出 Error Flag 的典型动作。" — [[sources/stm32g474_canfd_jh11_调试记录_de6cd8|STM32G474 CAN FD 调试记录]]

## 来源提及

- "用户使用 **STM32G474VET6** 通过 **CAN FD（1 Mbps 仲裁段 / 5 Mbps 数据段）** 控制达妙 JH11 电机。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "在 ACK 位之前约 **200 ns**，STM32 将总线拉到显性位，再恢复隐性位；" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "200 ns 正好等于 **5 Mbps 数据段一个 Bit 时间**，更像是 STM32 检测到协议错误后主动发送 Error Flag。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "适用背景：STM32G474VET6 使用 FDCAN 与达妙 JH11 电机通信，仲裁段速率 1 Mbit/s、数据段速率 5 Mbit/s。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "STM32是发送节点，因 ACK Slot 没有其他节点拉成显性而检测到 ACK Error，属于发送错误。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "STM32 在 ACK Slot 的 TX 仍输出隐性位，接收节点产生的显性 ACK 只通过收发器反映到 RX。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
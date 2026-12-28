---
type: concept
created: 2026-10-21
updated: 2026-10-21
generation_complete: true
contradictions:
  - "通信/CAN_FD与STM32_JH11问答整理.md"
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"
  - "[[sources/can_fd与stm32_jh11问答整理_16ab3b]]"
  - "[[sources/can_b94ddd]]"
tags:
  - "term"
aliases:
  - "错误帧"
  - "错误标志"
  - "Error Frame"
---

# Error Flag

## 定义

Error Flag（错误标志）是 CAN / CAN FD 节点在检测到协议错误后，主动向总线发送的一段显性位序列，用于打断当前正在传输的帧、宣告错误状态并通知其他节点丢弃该帧。它是错误帧（Error Frame）的核心组成部分：错误帧由 Error Flag 与随后的 Error Delimiter（错误界定符，8 个隐性位）构成。

在本次调试案例中，逻辑分析仪在 ACK 位之前约 200 ns 处观测到总线被拉至显性位后又恢复为隐性位。作者判断这并非仪器误判，而是 [[STM32G474VET6]] 在检测到错误后发出的 Error Flag——因为 200 ns 恰好等于 5 Mbps 数据段一个位时间。

在协议层面，错误帧有两种形态：Error Active 节点发送的是 Active Error Flag，由 6 个连续显性位组成；Error Passive 节点发送的是 Passive Error Flag，由 6 个连续隐性位组成，并且在主动发送错误帧之前还需额外等待一段时间（ suspend transmission）。这两种形态决定了错误帧在总线上对当前传输的打断强度与时机。

在 CAN 协议的帧类型体系中，错误帧是五种帧类型之一：数据帧用于发送单元向接收单元传送数据，遥控帧用于接收单元向具有相同 ID 的发送单元请求数据，错误帧用于在检测出错误时向其它单元通知错误，过载帧用于接收单元通知其尚未做好接收准备，帧间隔则用于将数据帧及遥控帧与前面的帧分离开来。
## 关键特征

- **显性驱动**：由节点主动发送显性位（dominant），强制覆盖总线上的隐性电平，从而在所有节点范围内可被观测。
- **及时打断**：一旦检测到错误即发出，使当前帧提前终止，避免错误数据继续传播。
- **时序可辨识**：在示波器/逻辑分析仪上表现为一段宽度为若干位时间的显性电平突发；本案例中约 200 ns，对应 [[数据段]] 5 Mbps 下的一个位时间。
- **位置指示性但非确证性**：错误标志出现的位置可提示错误发生区间。本案例据此判断错误更可能发生在 CRC Delimiter、ACK、ACK Delimiter 或 EOF 附近，属于帧尾的位错误（Bit Error）或格式错误（Form Error）。
- **类型需寄存器确认**：仅凭波形无法确定具体错误类型，必须结合 [[LEC]]（Last Error Code）与 [[DLEC]]（Data Phase Last Error Code）寄存器值判断。
- 与 [[TDC]]（Transmit Delay Compensation）等 CAN FD 时序配置相关：位时间与采样点设置不当会诱发此类帧尾错误。
- **仲裁失败不触发**：仲裁字段中 TX 隐性、RX 显性属于正常竞争机制，不发送错误帧，也不增加 [[TEC]] 或 [[REC]]；总线经 ACK、EOF 和 3 个隐性位 Intermission 后重新空闲方可再次参与仲裁。
- **ACK Slot 属正常例外**：发送节点发隐性位、正确接收节点发显性位，是协议规定行为，不是错误，不发送错误帧。
- **触发条件清单**：仅在数据字段等非例外位置出现位不一致（Bit Error），或检测到 Stuff Error、CRC Error、Form Error、ACK Error 等，才触发错误处理并发送错误帧。
- **Bus-Off 边界**：Bus-Off 节点退出总线，不再发送任何报文、ACK 或 Error Flag，也不参与仲裁。
- **全节点检测与同时通知**：总线上所有单元都能检测错误，检测出错误的单元会立即同时通知其他所有单元，使错误通知在全网范围内即时生效。
- **强制中止与自动重发**：正在发送消息的单元一旦检测出错误，立即强制结束当前发送，并不断重复地重新发送该消息，直到发送成功为止，构成错误帧的自动恢复能力。
- **三状态框架**：单元始终处于主动错误状态、被动错误状态、总线关闭态三者之一；处于被动错误状态的单元检测出错误时输出被动错误标志，且发送结束后不能马上再次开始发送，须在间隔帧期间插入“延迟传送”（8 个位的隐性位）。
- **故障封闭**：CAN 能判断错误来自外部噪声还是持续的数据错误；当总线上发生持续数据错误（单元内部故障、驱动器故障、断线等）时，可将引起故障的单元从总线上隔离出去。
- **被动错误标志的通知效力弱于主动错误标志**：处于被动错误状态的单元即使检测出错误，而其它处于主动错误状态的单元如果没发现错误，整个总线也被认为是没有错误的——即被动错误标志在全局错误判定上可被主动错误单元“否决”。
## 应用

- **总线故障诊断**：在 CAN / CAN FD 网络中，通过捕获 Error Flag 定位出错节点与出错时刻，是物理层调试的基本手段。
- **示波器/逻辑分析仪波形判读**：区分"仪器采样误判"与"节点真实发出的错误帧"，需要以位时间宽度作为判据。
- **协议一致性验证**：验证控制器在 CRC 校验失败、位填充违规、格式错误等场景下是否正确发出错误帧。
- **错误计数器分析**：Error Flag 的频繁出现会推高 TEC/REC，可据此判断网络健康度。
- **本案例场景**：[[STM32G474VET6]] 驱动 [[达妙 JH11 电机]] 的 CAN FD 通信中，通过识别 Error Flag 确认存在帧尾错误，并需进一步读取 LEC/DLEC 以确定错误码。
- **TEC/REC 归属判断细化**：发送节点因 ACK Slot 无其他节点拉成显性而检测到 ACK Error，属发送错误，主要增加 TEC；接收节点检测 CRC/填充/格式错误通常影响 REC。
- **多节点同 ID 冲突诊断**：两个电机在仲裁段内容相同时都认为自己赢得仲裁，进入数据字段后首次出现不同位时，发送隐性位却回读到显性位的节点检测 Bit Error 并发出 Error Flag 破坏当前帧；冲突持续时错误计数增加，节点才可能进入 Error Passive 或 Bus-Off。
- **经典 CAN 与 CAN FD 混用诊断**：经典 CAN 节点无法正确解析 CAN FD 格式，可能发送 Error Frame 或不发送 ACK；STM32 会产生 ACK Error、自动重发并增加 TEC，严重时进入 Bus-Off。
## 相关概念

- [[concepts/can-fd|CAN FD]]
- [[concepts/数据段|数据段]]
- [[concepts/lec|LEC]]
- [[concepts/dlec|DLEC]]
- [[concepts/tdctransmit-delay-compensation|TDC（Transmit Delay Compensation）]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]
- [[entities/达妙-jh11-电机|达妙 JH11 电机]]

## 应用

- "本案中逻辑分析仪在 ACK 位之前约 200 ns 看到总线被拉到显性位再恢复隐性位，作者认为这不是仪器误判，而是 STM32 在检测到错误后发出的 Error Flag，因为 200 ns 恰好等于 5 Mbps 数据段一个位时间。" — [[sources/stm32g474_canfd_jh11_调试记录_de6cd8|STM32G474 CAN FD JH11 调试记录]]
- "文档进一步判断错误更可能发生在 CRC Delimiter / ACK / ACK Delimiter / EOF 附近，属于帧尾的位错误或格式错误。要确认错误类型，仍需依赖 LEC 与 DLEC 寄存器值，而不是仅看波形。" — [[sources/stm32g474_canfd_jh11_调试记录_de6cd8|STM32G474 CAN FD JH11 调试记录]]

## 来源提及

- "错误帧：用于当检测出错误时向其它单元通知错误的帧。" — [[通信/CAN|CAN]]
- "**错误检测、通知、恢复功能**：所有单元都可以检测错误；检测出错误的单元会立即同时通知其他所有单元；正在发送消息的单元一旦检测出错误，会强制结束当前的发送。强制结束发送的单元会不断重复地重新发送此消息直到发送成功为止。" — [[通信/CAN|CAN]]
- "仲裁失败不是通信错误，不发送 Error Frame，也不会增加 TEC 或 REC；" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "正确。Bus-Off 节点不再发送任何报文、ACK 或 Error Frame。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "**Error Passive：**节点仍可收发，但错误处理受到限制；发送 6 个隐性位组成的 Passive Error Flag，主动发送前还需额外等待。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "更倾向于 **真实发生了 CAN Error**，而不是逻辑分析仪误判。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "200 ns 正好等于 **5 Mbps 数据段一个 Bit 时间**，更像是 STM32 检测到协议错误后主动发送 Error Flag。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "Error 更可能发生在 **CRC Delimiter / ACK / ACK Delimiter / EOF** 附近。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "处于主动错误状态的单元检测出错误时，输出主动错误标志。" (When a unit in the error-active state detects an error, it outputs an error-active flag.) — [[通信/CAN|CAN]]
- "处于被动错误状态的单元检测出错误时，输出被动错误标志。" (When a unit in the error-passive state detects an error, it outputs an error-passive flag.) — [[通信/CAN|CAN]]
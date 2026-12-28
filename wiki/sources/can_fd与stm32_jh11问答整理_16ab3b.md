---
type: source
created: 2026-10-21
updated: 2026-10-21
sources:
  - "[[concepts/can-fd]]"
  - "[[concepts/无损位仲裁]]"
  - "[[concepts/ack-slot]]"
  - "[[concepts/bus-off]]"
  - "[[concepts/终端电阻]]"
tags: [other]
aliases:
  - "CAN FD 与 STM32—JH11 通信问答整理"
  - "STM32 FDCAN 与达妙 JH11 通信调试问答"
  - "CAN FD & STM32-JH11 Communication FAQ"
contentHash: 26f9-c5aca021
source_file: "[[通信/CAN_FD与STM32_JH11问答整理.md]]"
generation_complete: true
---

# CAN FD 与 STM32—JH11 通信问答整理 - 摘要

## 来源

- 原始文件: [[通信/CAN_FD与STM32_JH11问答整理.md]]
- 已摄入: 2026-10-21

## 核心内容

本文是一份以问答形式整理的 CAN FD 学习笔记，背景为 [[entities/stm32g474vet6|STM32G474VET6]] 通过 [[concepts/can|FDCAN]] 外设与达妙 [[entities/达妙-jh11-电机|JH11 电机]] 通信，仲裁段 1 Mbit/s、数据段 5 Mbit/s。全文共 14 节，每节统一按“问题—原回答要点—标准答案”三层组织，逐条纠正初学者的错误理解，覆盖范围从数据链路层延伸到物理层：[[concepts/显性位与隐性位|显性位与隐性位]] 的线与逻辑与 [[concepts/无损位仲裁|无损位仲裁]]、仲裁字段与数据字段中“TX 隐性、RX 显性”的不同含义、[[concepts/ack-slot|ACK Slot]] 机制、[[concepts/位错误|位错误]] 与 [[concepts/error-flag|错误帧]]、[[concepts/发送错误计数tec|发送错误计数（TEC）]] 与 [[concepts/接收错误计数rec|接收错误计数（REC）]] 以及 Error Active/Error Passive/Bus-Off 三态迁移、[[concepts/can-fd|CAN FD]] 双套 [[concepts/位时序|位时序]] 与 [[concepts/brs|BRS]] 切换、[[concepts/终端电阻|终端电阻]] 与 60 Ω 实测、[[concepts/总线拓扑|总线拓扑]]、[[concepts/差分测量|差分测量]] 与仪器接线。结尾给出概念速查表与最易混淆的五点总结。

## 关键实体

- [[entities/stm32g474vet6|STM32G474VET6]]：总线上的发送节点，配置为仲裁段 1 Mbit/s、数据段 5 Mbit/s。
- [[entities/达妙-jh11-电机|JH11 电机]]：对端节点，接收控制命令并返回状态帧，本身也可能是故障源。
- [[concepts/can|FDCAN]]：STM32 侧变速 CAN 控制器，负责位时序、自动重传、错误计数与发送 FIFO。
- [[entities/逻辑分析仪|逻辑分析仪]]：仅解码 TX 时会误报 NAK/Error，需同步观察 TX、RX、CAN_H、CAN_L。
- [[entities/示波器|示波器]]：用于观察差分波形，注意地夹接法与探头回路面积。

## 关键概念

- 仲裁与错误机制：[[concepts/无损位仲裁|无损位仲裁]]、[[concepts/仲裁失败|仲裁失败]]、[[concepts/ack-slot|ACK Slot]]、[[concepts/ack-error|ACK Error]]、[[concepts/位错误|位错误]]、[[concepts/error-flag|错误帧]]、[[concepts/intermission|Intermission]]
- 错误计数与状态机：[[concepts/发送错误计数tec|发送错误计数（TEC）]]、[[concepts/接收错误计数rec|接收错误计数（REC）]]、[[concepts/error-active|Error Active]]、[[concepts/error-passive|Error Passive]]、[[concepts/bus-off|Bus-Off]]、[[concepts/自动重传|自动重传]]
- 帧格式与速率切换：[[concepts/can-fd|CAN FD]]、[[concepts/经典-can|经典 CAN]]、[[concepts/brs|BRS]]、[[concepts/位时序|位时序]]、[[concepts/采样点|采样点]]、[[concepts/dlc|DLC]]
- 物理层：[[concepts/终端电阻|终端电阻]]、[[concepts/特性阻抗|特性阻抗]]、[[concepts/信号反射|信号反射]]、[[concepts/总线拓扑|总线拓扑]]、[[concepts/共模干扰|共模干扰]]、[[concepts/can-收发器|CAN 收发器]]、[[concepts/差分测量|差分测量]]
- 应用层与现场冲突：[[concepts/状态帧|状态帧]]、[[concepts/应用协议层|应用协议层]]、[[concepts/同id冲突|同ID冲突]]

## 要点

- **仲裁无损**：显性 0 覆盖隐性 1，首次差异位时低优先级节点退出，获胜报文不被破坏；[[concepts/仲裁失败|仲裁失败]] 不算通信错误，不发错误帧、不增加 TEC/REC。
- **“TX 隐性、RX 显性”需分段解释**：仲裁字段是仲裁失败，数据字段是 [[concepts/位错误|位错误]]，[[concepts/ack-slot|ACK Slot]] 中则是协议规定的正常 ACK。
- **分析仪误判**：单独解码 FDCAN_TX 会报告 NAK/Error，因为接收节点的显性 ACK 只经收发器反映到 RX，不会回传到 TX。
- **ACK 的边界**：ACK 只证明至少一个节点在物理层与链路层正确接收，既不证明报文来自目标 JH11，也不证明命令被执行；需核对 [[concepts/状态帧|状态帧]] 与故障码。
- **断电故障的计数方向**：JH11 断电时主要累加 TEC（发送侧 [[concepts/ack-error|ACK Error]]）而非 REC，持续失败会沿 Error Active → [[concepts/error-passive|Error Passive]]（TEC≥128）→ [[concepts/bus-off|Bus-Off]]（TEC>255）逐级恶化。
- **Bus-Off 恢复**：节点退出总线后不再发送报文、ACK 或错误帧，电机重新上电也不会自动恢复；期间继续塞发送 FIFO 会导致 FIFO 满、HAL 返回 HAL_ERROR。
- **CAN FD 兼容性**：BRS=0 的 CAN FD 帧仍不是 [[concepts/经典-can|经典 CAN]] 帧，经典节点可能发错误帧或不发 ACK，引发 ACK Error、重发与 TEC 累积。
- **物理层前提**：两个 120 Ω 终端应位于主干线两端，断电测得 60 Ω 仅为并联结果，不能证明终端位置正确；5 Mbit/s 位时间约 200 ns，固定的传播与反射延迟占比大幅上升，要求更短主干与支线。
- **排查顺序**：物理层优先用差分探头或 CH1−CH2 观察 V_CAN_H − V_CAN_L；TX 有波形而 CAN_H/CAN_L 静止时，依次检查收发器供电、STB/EN 使能脚、TXD 连接、器件损坏、总线短路与线束。
- **同 ID 冲突**：两节点仲裁段内容相同都会自认获胜，进入数据字段后首个不同位即触发位错误并破坏该帧；若两帧完全一致，则无法仅凭 CAN 帧发现存在两个发送者。

## 来源提及

- "适用背景：STM32G474VET6 使用 FDCAN 与达妙 JH11 电机通信，仲裁段速率 1 Mbit/s、数据段速率 5 Mbit/s。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "STM32是发送节点，因 ACK Slot 没有其他节点拉成显性而检测到 ACK Error，属于发送错误。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "STM32 在 ACK Slot 的 TX 仍输出隐性位，接收节点产生的显性 ACK 只通过收发器反映到 RX。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "JH11断电，STM32始终收不到 ACK：" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "经典 CAN 节点无法正确解析 CAN FD 格式，可能发送 Error Frame 或不发送 ACK；STM32会产生 ACK Error、自动重发并增加 TEC，严重时进入 Bus-Off。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "要验证执行结果，应检查 JH11 返回的状态帧，例如位置、速度、转矩、控制模式、使能状态和故障码，并结合实际运动或编码器结果判断。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "电机重新上电并不会让 STM32 立即退出 Bus-Off。必须完成协议规定和控制器配置要求的恢复过程。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "STM32 FDCAN 启用自动重传时，未成功的报文会在总线重新空闲后再次发送，例如：" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "STM32 FDCAN_TX是否真正连接到收发器TXD，是否存在焊接、引脚复用、断线或接错型号管脚的问题。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "STM32发送控制命令时，逻辑分析仪显示：" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "单独解码 TX 时，分析仪看不到总线 ACK，因此容易报告 `NAK`，后续解码也可能连带显示 `Error`。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "它不仅会让分析仪“看不准”，严重时还会真实扰乱总线通信。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "普通示波器探头的地夹通常连接保护地，不能在不确认接地关系时把地夹直接夹到CAN_H或CAN_L，否则可能造成短路。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "两个匹配的普通探头分别测CAN_H、CAN_L，再由示波器执行 `CH1 − CH2`；" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "应使用尽量短的地弹簧或短接地线，让探头回路面积最小；测差分总线时优先使用低电容差分探头。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "CAN FD 一帧中可能存在两个速率阶段：仲裁阶段采用 Nominal Bit Timing，数据阶段在启用 BRS 时采用 Data Bit Timing。两套配置分别包含预分频、时间段和同步跳转宽度等参数。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "`BRS=1` 时，在规定位置由仲裁速率切换到数据速率，数据段结束后再切回；`BRS=0` 时整帧不切换高速率。CAN FD 帧并不必然使用高速数据段。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
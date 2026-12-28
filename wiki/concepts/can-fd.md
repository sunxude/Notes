---
type: concept
created: 2026-10-21
updated: 2026-10-21
generation_complete: true
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"
  - "[[sources/can_fd与stm32_jh11问答整理_16ab3b]]"
tags:
  - "standard"
aliases:
  - "可变速率 CAN"
---

# CAN FD

## 定义

CAN FD（CAN with Flexible Data-rate）是在经典 CAN 总线基础上演进而来的串行通信标准，核心变化是在同一帧内引入**可变数据速率**与**更长的数据场**：仲裁段沿用与经典 CAN 兼容的低速率以保证总线仲裁的确定性，数据段则切换到更高速率以提升有效载荷吞吐量。在本记录中，该标准以 1 Mbps 仲裁段加 5 Mbps 数据段的组合方式运行。

工程实例中，仲裁段速率为 1 Mbit/s、数据段速率为 5 Mbit/s，对应位时间分别约为 1 μs 与 200 ns。
## 关键特征

- **双速率结构**：一帧之内分为速率不同的两个阶段——仲裁段（含仲裁场、ACK 等）与数据段（含数据场与 CRC），两者速率可以相差数倍。
- **更长的数据场**：数据场长度可远超经典 CAN 的 8 字节上限，单帧可承载更多有效载荷。
- **位时序敏感性**：当数据段速率显著高于仲裁段（例如 5 倍关系）时，高数据段对位时序、采样点设置与收发器环路延迟极为敏感。
- **需要延迟补偿机制**：高速数据段通常依赖 [[TDC（Transmit Delay Compensation）]] 等发送延迟补偿手段，抵消收发器环路延迟带来的采样点偏移。
- **错误检测与恢复机制继承经典 CAN**：通过位填充、CRC、ACK 检查以及 [[Error Flag]] 等机制报告错误，节点在检出错误后发送错误帧。
- **对 PHY 层有要求**：收发器需支持 CAN FD 的速率与环路延迟特性，才能构成完整的 CAN FD 链路。
- **速率切换由 BRS 位控制**：BRS=1 时在规定位置由仲裁速率切换到数据速率，数据段结束后再切回；BRS=0 时整帧不切换高速率。
- **两套独立的位时序配置**：仲裁阶段采用 Nominal Bit Timing，数据阶段在启用 BRS 时采用 Data Bit Timing，两套配置分别包含预分频、时间段和同步跳转宽度等参数。
- **高速数据段并非必然**：即便 BRS=0，帧格式仍是 CAN FD，仅将 BRS 设为 0 仍不能把 CAN FD 帧变为经典 CAN 帧。
- **与经典 CAN 节点的互通失败表现**：经典 CAN 节点无法正确解析 CAN FD 格式，可能发送 Error Frame 或不发送 ACK；STM32 会产生 ACK Error、自动重发并增加 TEC，严重时进入 Bus-Off；电机对指令没有响应。
- **位时序敏感性的具体错误类型**：波特率相同但采样点差异较大时，不一定立即报错，但在传播延迟、振铃和时钟偏差作用下可能导致 Bit Error、Stuff Error、CRC Error、Form Error，以及接收节点不 ACK；发送节点通过 TX/RX 比较更容易直接检测 Bit Error，接收节点更常报告填充、CRC 或格式错误。
## 应用

- **嵌入式控制器与电机驱动之间的实时通信**：例如 [[STM32G474VET6]] 的片上 FDCAN 控制器依据该标准生成帧，与 [[达妙 JH11 电机]] 通信。
- **需要较高带宽但仍要求确定性与抗干扰能力的现场总线场景**：在保留 CAN 仲裁机制的前提下提高数据吞吐。
- **链路联调与故障定位**：当高速数据段配置不当时（如未开启 TDC），可作为分析 Bit/Form 错误与错误帧来源的标准依据。
- **收发器选型与验证**：配合 [[TCAN1642]] 等支持 CAN FD 的收发器构建物理层。

## 相关概念

- [[concepts/仲裁段|仲裁段]]
- [[concepts/数据段|数据段]]
- [[concepts/采样点|Sample Point]]
- [[concepts/tdctransmit-delay-compensation|TDC（Transmit Delay Compensation）]]
- [[concepts/error-flag|Error Flag]]
- [[concepts/brs-bit-rate-switch|BRS（Bit Rate Switch）]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]
- [[entities/达妙-jh11-电机|达妙 JH11 电机]]
- [[entities/tcan1642|TCAN1642]]

## 应用

- "未开启 TDC，导致高速数据段采样问题" — [[sources/stm32g474_canfd_jh11_调试记录_de6cd8|STM32G474 CANFD 与达妙 JH11 调试记录]]

## 来源提及

- "用户使用 **STM32G474VET6** 通过 **CAN FD（1 Mbps 仲裁段 / 5 Mbps 数据段）** 控制达妙 JH11 电机。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "TCAN1642（支持 CAN FD）" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "更倾向于 **真实发生了 CAN Error**，而不是逻辑分析仪误判。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "CAN FD 一帧中可能存在两个速率阶段：仲裁阶段采用 Nominal Bit Timing，数据阶段在启用 BRS 时采用 Data Bit Timing。两套配置分别包含预分频、时间段和同步跳转宽度等参数。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
- "`BRS=1` 时，在规定位置由仲裁速率切换到数据速率，数据段结束后再切回；`BRS=0` 时整帧不切换高速率。CAN FD 帧并不必然使用高速数据段。" — [[通信/CAN_FD与STM32_JH11问答整理|CAN_FD与STM32_JH11问答整理]]
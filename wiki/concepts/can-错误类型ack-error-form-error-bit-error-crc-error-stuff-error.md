---
type: concept
created: 2026-10-21
updated: 2026-10-21
tags: [term]
aliases:
  - "CAN 错误分类"
  - "错误码类型"
  - "CAN Error Types"
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"

generation_complete: true
---

# CAN 错误类型（ACK Error / Form Error / Bit Error / CRC Error / Stuff Error）

## 定义

CAN 错误类型指 CAN / CAN FD 控制器在收发帧过程中能够自动检测、并由硬件记录的五类协议层错误：**ACK Error（应答错误）**、**Form Error（格式错误）**、**Bit Error（位错误）**、**CRC Error（校验错误）** 与 **Stuff Error（位填充错误）**。

这五类错误并非抽象的“故障现象”，而是被控制器固化为可读的状态码：软件通过 [[LEC]]（Last Error Code，最后错误码）与 [[DLEC]]（Data Last Error Code，数据段最后错误码）两个寄存器字段即可直接判断当前或最近一次出错属于哪一类型，因此它是软件层面定位 CAN 通信问题的关键入口。

## 关键特征

- **五类固定分类**：ACK Error、Form Error、Bit Error、CRC Error、Stuff Error，覆盖仲裁段、控制段、数据段、CRC 段、ACK 段与帧尾各阶段的协议违规。
- **可由寄存器直接判读**：错误类型由控制器写入 [[LEC]] 与 [[DLEC]]，无需示波器或逻辑分析仪即可读取，DLEC 还可单独反映数据段（含 CAN FD 高速段）的错误。
- **与错误计数器联动**：每次检测到错误会累加发送错误计数器 TEC / 接收错误计数器 REC，持续错误将推动节点进入 Error Passive 乃至 Bus Off。
- **阶段相关性**：不同错误类型指向不同故障成因——ACK Error 通常意味着总线上无其他节点应答或应答位被破坏；Stuff Error / Form Error 多与位定时、采样点、波特率不匹配相关；CRC Error 多指向数据段位错误或干扰。
- **帧尾区域需重点怀疑**：帧尾的 [[CRC Delimiter / ACK / ACK Delimiter / EOF]] 属于固定格式的隐性位区域，此处出现 Bit Error 或 Form Error 时，往往反映采样点偏移或位定时配置问题，而非简单的总线短路。
- **可判读性优于波形判断**：相比用 [[逻辑分析仪]] 逐位比对波形，直接读取错误类型更省时且结论更确定。

## 应用

- **单节点/无应答调试**：上电后发送失败并报 ACK Error 时，可优先排查对端节点是否上电、终端电阻是否存在、总线是否被短接。
- **波特率与采样点验证**：反复出现 Form Error / Stuff Error 时，检查位定时参数（预分频、BS1/BS2、SJW）与采样点设置是否与总线其他节点一致。
- **CAN FD 数据段问题定位**：利用 [[DLEC]] 区分“仲裁段错误”与“数据段错误”，判断是低速段还是高速段（BRS 后）的时序问题。
- **协议状态联合判读**：与 [[协议状态读取（FDCAN Protocol Status）]] 一起读取，可同时获得当前协议状态（Error Active / Passive / Bus Off）、错误类型与计数器值。
- **替代或缩小波形分析范围**：先读错误类型锁定故障阶段，再有针对性地用逻辑分析仪抓取对应区段，显著降低调试成本。
- **典型平台**：在 [[STM32G474VET6]] 的 FDCAN 外设上，通过读取 PSR 寄存器中的 LEC / DLEC 字段即可完成上述判断。

## 相关概念

- [[concepts/lec|LEC]]
- [[concepts/dlec|DLEC]]
- [[concepts/协议状态读取fdcan-protocol-status|协议状态读取（FDCAN Protocol Status）]]
- [[concepts/crc-delimiter-ack-ack-delimiter-eof|CRC Delimiter / ACK / ACK Delimiter / EOF]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]
- [[entities/逻辑分析仪|逻辑分析仪]]

## 应用

> 待补：源文件逐字引用需在核对原文后录入，当前仅记录出处。 — [[sources/stm32g474_canfd_jh11_调试记录_de6cd8|STM32G474 CANFD JH11 调试记录]]

## 来源提及

- "它们可以直接判断：" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "-   ACK Error
-   Form Error
-   Bit Error
-   CRC Error
-   Stuff Error" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "帧尾（ACK Delimiter / EOF）附近发生 Bit/Form Error；" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
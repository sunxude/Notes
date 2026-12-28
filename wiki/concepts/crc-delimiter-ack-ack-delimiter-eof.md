---
type: concept
created: 2026-10-21
updated: 2026-10-21
tags: [term]
aliases:
  - "帧尾字段"
  - "ACK 位"
  - "帧结束段"
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"

generation_complete: true
---

# CRC Delimiter / ACK / ACK Delimiter / EOF

## 定义

CRC Delimiter（CRC 界定符）、ACK（应答位）、ACK Delimiter（应答界定符）与 EOF（帧结束）是 CAN / CAN FD 数据帧尾部的**固定格式字段**，位于 CRC 序列之后、帧间隔（Intermission）之前。它们共同构成一帧的收尾结构，也是本文（STM32G474 CAN FD 与达妙 JH11 电机通信调试）中判断错误最可能发生的位置。

- **CRC Delimiter**：1 个隐性位，标志 CRC 序列结束。
- **ACK 位（ACK Slot）**：发送节点输出隐性位；任一正确接收该帧的节点将其改写为显性位以示确认。
- **ACK Delimiter**：1 个隐性位，与 ACK 位区分。
- **EOF**：7 个隐性位，标志帧结束。

## 关键特征

- **固定格式、不做位填充**：位填充（Stuff）只作用于帧起始至 CRC 序列，从 CRC Delimiter 起的这四个字段均为固定电平格式，出现显性位即视为格式违例。
- **除 ACK 位外全为隐性**：CRC Delimiter、ACK Delimiter、EOF 必须为隐性；ACK 位的显性由接收方驱动，属正常行为，因此判断时需区分"谁在驱动显性位"。
- **典型的错误检测点**：这四个字段是 [[CAN 错误类型]] 中最易触发 [[Error Flag]] 的位置——格式不符报 Form Error，发送节点在 ACK 位未收到显性回执报 ACK Error，回读电平与发送电平不符报 Bit Error，填充规则破坏报 Stuff Error。
- **时序可精确定位**：格式字段的错误检测几乎无仲裁/填充抖动，因此异常显性位与字段边界的时间差可用于反推位速率。
- **与 LEC 强相关**：错误发生后 [[LEC]]（Last Error Code）会记录具体错误类型，可与波形上的字段位置互相印证。

## 应用

- **CAN FD 帧尾时序排查**：文中异常显性位出现在 ACK 位之前约 200 ns，恰好等于 5 Mbps 数据段的一个位时间，暗示控制器在 CRC Delimiter / ACK / ACK Delimiter / EOF 附近检测到协议违例后**立即发送 Error Flag**，而非收发器电平异常。
- **错误怀疑项排序**：作者将"帧尾（ACK Delimiter / EOF）附近发生 Bit/Form Error"列为第二怀疑项，把排查方向从"收发器硬件问题"引向"帧尾时序与节点兼容性"。
- **多节点兼容性验证**：结合 [[STM32G474VET6]] 与 [[达妙 JH11 电机]] 的 CAN FD 参数（采样点、位速率切换、SIC 收发器延时补偿）复现并对照波形。
- **测量手段**：使用 [[逻辑分析仪]] 同时抓取 CAN_H/CAN_L 与控制器 TX/RX 引脚，比对"控制器已发 Error Flag"与"总线上实际电平"的先后关系。
- **故障定位流程**：先读 LEC 判定错误类型 → 再按错误类型映射到帧尾对应字段 → 最后核对节点时序参数，是此类问题的通用排查路径。

## 相关概念

- [[concepts/error-flag|Error Flag]]
- [[concepts/显性位与隐性位|显性位与隐性位]]
- [[concepts/can-错误类型ack-error-form-error-bit-error-crc-error-stuff-error|CAN 错误类型（ACK Error / Form Error / Bit Error / CRC Error / Stuff Error）]]
- [[concepts/lec|LEC]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]
- [[entities/达妙-jh11-电机|达妙 JH11 电机]]
- [[entities/逻辑分析仪|逻辑分析仪]]

## 来源提及

- "Error 更可能发生在 **CRC Delimiter / ACK / ACK Delimiter / EOF** 附近。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "在 ACK 位之前约 **200 ns**，STM32 将总线拉到显性位，再恢复隐性位；" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "帧尾（ACK Delimiter / EOF）附近发生 Bit/Form Error；" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
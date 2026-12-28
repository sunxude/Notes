---
type: concept
created: 2026-10-21
updated: 2026-10-21
tags: [term]
aliases:
  - "DataLastErrorCode"
  - "Data Last Error Code"
  - "数据段最后错误码"
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"

generation_complete: true
---

# DLEC

## 定义

DLEC（DataLastErrorCode，数据段最后错误码）是 FDCAN 协议状态寄存器中的一个字段，专门用于记录**数据段**（即高比特率阶段，本项目中高达 5 Mbps）上一次发生的协议错误类型。它把"最后一次错误发生在数据段的哪个环节"这一信息以寄存器编码的形式保留下来，供软件读取判定。

在功能定位上，DLEC 与 [[LEC]] 互为补充：[[LEC]] 反映最近一次协议错误的总体类型，而 DLEC 把观察窗口收窄到数据段内部，因此当帧尾附近的 CRC Delimiter、ACK、ACK Delimiter、EOF 等位置出现异常时，DLEC 能帮助区分错误究竟落在数据段还是仲裁段。

## 关键特征

- **字段归属**：属于 FDCAN 协议状态（Protocol Status）结构体，读取方式与 [[LEC]] 完全一致。
- **数据段专用**：仅记录高比特率数据段（data phase）发生的错误，不覆盖仲裁段（arbitration phase）。
- **错误定位价值**：在高波特率下波形裕量小、帧尾敏感区易出错，DLEC 可把"疑似物理层波形问题"收敛为"协议错误类型问题"。
- **读取成本低**：无需额外仪器，通过软件读取寄存器即可获得，可重复、可自动化。
- **与 [[Error Flag]] 联动**：协议错误标志指示"发生了错误"，DLEC 则回答"错在数据段的哪一类"。

## 应用

- **FDCAN 高波特率调试**：在数据段速率提升至 5 Mbps 后出现通信异常时，读取 DLEC 判断错误是否发生在数据段，从而区分采样点/时序配置问题与仲裁段配置问题。
- **故障归因决策**：当帧尾 CRC Delimiter、ACK、ACK Delimiter、EOF 附近报错时，结合 DLEC 与 [[LEC]] 判断是位错误、格式错误还是应答缺失。
- **降低对逻辑分析仪的依赖**：以寄存器值作为第一手证据，只有在寄存器信息不足时才动用波形抓取，提升调试效率。
- **回归验证**：修改位时序参数后对比 DLEC 的变化，验证调整是否真正消除了数据段错误。

读取方式（与 [[LEC]] 相同）：调用 `HAL_FDCAN_GetProtocolStatus` 后打印 `ps.DataLastErrorCode`。

## 相关概念

- [[concepts/lec|LEC]]
- [[concepts/数据段|数据段]]
- [[concepts/error-flag|Error Flag]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]

## 来源提及

- "printf("DLEC=%d\r\n", ps.DataLastErrorCode);" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "-   DataLastErrorCode (DLEC)" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "最终建议：优先读取 **LEC / DLEC**，再根据结果继续分析，而不是仅依赖逻辑分析仪波形。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
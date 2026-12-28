---
type: concept
created: 2026-10-21
updated: 2026-10-21
tags: [term]
aliases:
  - "LastErrorCode"
  - "Last Error Code"
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"

generation_complete: true
---

# LEC

## 定义

LEC（Last Error Code，最后错误代码）是 FDCAN 协议状态寄存器中的字段，用于记录控制器最近一次协议错误的类型。读取该字段即可判断错误属于 ACK Error、Form Error、Bit Error、CRC Error、Stuff Error 等哪一类，从而在协议层定位问题性质。

## 关键特征

- **错误类型编码**：以枚举值形式保存上一次协议错误的类别，而非错误发生的次数或位置。
- **寄存器直读**：通过 `HAL_FDCAN_GetProtocolStatus(&hfdcan1, &ps)` 获取协议状态结构体，再读取 `ps.LastErrorCode`。
- **只反映"最近一次"**：字段随新的错误发生而更新，不保留历史序列，因此需在调试过程中及时打印。
- **协议层证据**：给出的是 CAN FD 协议状态机判定的确定性结论，不依赖对总线波形的目视解读。
- **与数据阶段错误区分**：LEC 对应仲裁/标准位时序阶段，CAN FD 数据阶段（含更高位速率）的错误由 [[DLEC]] 记录。

## 应用

- **故障初筛**：在 FDCAN 通信异常时优先读取 LEC，先确定错误性质，再决定后续排查方向（终端电阻、位时序配置、收发器供电等）。
- **替代波形猜测**：相比用逻辑分析仪观察波形并推测原因，寄存器读数能直接给出协议层的确定性证据。
- **调试流程固化**：把"打印 LEC / DLEC"作为上电或错误中断处理的固定动作，配合 [[Error Flag]] 一起判读。
- **CAN FD 场景**：在 [[CAN FD]] 高速数据段通信中，结合 LEC 与 DLEC 区分问题出在仲裁段还是数据段。

## 相关概念

- [[concepts/dlec|DLEC]]
- [[concepts/error-flag|Error Flag]]
- [[concepts/can-fd|CAN FD]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]

## 来源提及

- "HAL_FDCAN_GetProtocolStatus(&hfdcan1, &ps);" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "-   LastErrorCode (LEC)" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "最终建议：优先读取 **LEC / DLEC**，再根据结果继续分析，而不是仅依赖逻辑分析仪波形。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
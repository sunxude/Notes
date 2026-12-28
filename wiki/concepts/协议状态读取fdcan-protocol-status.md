---
type: concept
created: 2026-10-21
updated: 2026-10-21
tags: [method]
aliases:
  - "FDCAN Protocol Status"
  - "GetProtocolStatus"
  - "协议状态寄存器"
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"

generation_complete: true
---

# 协议状态读取（FDCAN Protocol Status）

## 定义

协议状态读取是一种 FDCAN 控制器排查方法：调用 HAL 库接口 `HAL_FDCAN_GetProtocolStatus()`，将控制器当前的协议层错误状态与总线活动状态一次性填充进 `FDCAN_ProtocolStatusTypeDef` 结构体，再逐字段读取判读。在该调试记录中，作者将其列为“最重要”的排查手段，认为它比观察波形更能客观地定位故障性质。

## 关键特征

- **单次读取、整体现状**：一次调用即取得控制器的完整协议状态快照，无需分多次读取不同寄存器。
- **依赖标准结构体**：结果由 `FDCAN_ProtocolStatusTypeDef` 承载，字段命名与参考手册中的状态寄存器位一一对应。
- **核心字段**：
  - `LastErrorCode`（LEC）——最近一次错误代码
  - `DataLastErrorCode`（DLEC）——数据阶段最近一次错误代码
  - `Activity`（ACT）——控制器当前活动状态
  - `BusOff`（BO）——是否处于总线关闭状态
- **可直接判定错误类别**：依据 LEC/DLEC 的取值即可区分 ACK Error、Form Error、Bit Error、CRC Error、Stuff Error 等错误类型。
- **可输出、可复现**：文中给出了逐项 `printf` 打印各字段的示例代码，便于在串口日志中留下可回溯的判据。
- **客观性强于波形推断**：作者强调，相比仅凭逻辑分析仪波形做主观判断，LEC/DLEC 给出的错误类别是确定性的。

## 应用

- **CAN/CAN FD 通信异常定位**：当节点无法正常收发、出现错误帧或反复重传时，作为第一步取证手段。
- **Bus Off 归因**：通过 `BusOff` 字段确认控制器是否进入总线关闭，并结合 LEC/DLEC 判断触发原因（如 ACK 缺失、位填充错误、CRC 校验失败）。
- **区分物理层与协议层问题**：LEC 指向 ACK/Form/Bit/CRC/Stuff 等具体错误类别，可帮助判断是收发器与布线问题，还是帧格式、波特率配置、终端电阻匹配问题。
- **调试流程收口**：该方法在本文中作为整篇调试记录的最终行动建议，用于决定后续排查方向（改硬件、改配置还是改时序）。

## 相关概念

- [[concepts/lec|LEC]]
- [[concepts/dlec|DLEC]]
- [[concepts/can-错误类型ack-error-form-error-bit-error-crc-error-stuff-error|CAN 错误类型（ACK Error / Form Error / Bit Error / CRC Error / Stuff Error）]]
- [[concepts/bus-off|Bus Off]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]
- [[entities/stm32-hal-库|STM32 HAL 库]]
- [[entities/逻辑分析仪|逻辑分析仪]]

## 来源提及

- "读取协议状态（最重要）" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "FDCAN_ProtocolStatusTypeDef ps;" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "printf("ACT=%d\r\n", ps.Activity);" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "它们可以直接判断：" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
---
type: concept
created: 2026-10-21
updated: 2026-10-21
tags: [method]
aliases:
  - "发送延迟补偿"
  - "TDC"
  - "TDCO"
sources:
  - "[[sources/stm32g474_canfd_jh11_调试记录_de6cd8]]"

generation_complete: true
---

# TDC（Transmit Delay Compensation）

## 定义

TDC（Transmit Delay Compensation，发送延迟补偿）是 CAN FD 控制器为抵消收发器环路延迟而引入的一种定时补偿机制。在 CAN FD 的高速率数据段中，发送节点会把自己发出的位流回读，将回读位流按设定的延迟量（TDCO）延迟后再与总线实际电平比较；若无此补偿，节点自身信号经收发器回环返回过晚，会被判为与总线不一致，从而误报 Bit Error。STM32 的 HAL 库通过 `HAL_FDCAN_ConfigTxDelayCompensation()` 配置偏移量、通过 `HAL_FDCAN_EnableTxDelayCompensation()` 使能该功能。

## 关键特征

- **仅对数据段有意义**：在仲裁段等低波特率阶段，位时间远大于收发器延迟，补偿无必要；随着数据段位时间缩短，收发器传播延迟占比上升，必须补偿。
- **发送端自补偿**：补偿量由发送节点依据自身回读路径的延迟确定，不改变总线上的波形本身。
- **由 TDCO 参数化**：偏移量通常以「发送器延迟补偿偏移」（TDCO）表示，与收发器传播延迟及数据段时序（如 [[Sample Point]]）共同决定。
- **必须在使用前使能**：需在 `HAL_FDCAN_Start()` 之前完成配置与使能，也可放在 `MX_FDCAN1_Init()` 的 `USER CODE BEGIN FDCAN1_Init 2` 区域。
- **未启用即故障**：未开启 TDC 是高速数据段采样异常、出现 [[Error Flag|错误帧]] 的首要怀疑项。

## 应用

- 在 STM32G474 系列（如 [[STM32G474VET6]]）上使用 FDCAN 外设搭配高速 CAN FD 收发器（如 [[TCAN1642]]）时，先配置并使能 TDC 再启动控制器。
- 波特率提升、总线较长或收发器传播延迟较大的 CAN FD 网络中，用于稳定数据段通信。
- 调试流程中的首项检查：出现数据段位错误时，先确认 TDC 是否开启，再排查 [[Sample Point]] 等时序参数。

**参考配置（验证性起始值）：**

c
HAL_FDCAN_ConfigTxDelayCompensation(&hfdcan1, 0, 7);
HAL_FDCAN_EnableTxDelayCompensation(&hfdcan1);

其中 TDCO=7 仅为验证用起始值，最终取值应根据收发器传播延迟与数据段时序计算得出。

## 相关概念

- [[concepts/数据段|数据段]]
- [[concepts/采样点|Sample Point]]
- [[concepts/error-flag|Error Flag]]
- [[concepts/can-fd|CAN FD]]

## 相关实体

- [[entities/stm32g474vet6|STM32G474VET6]]
- [[entities/tcan1642|TCAN1642]]

## 来源提及

- "HAL_FDCAN_ConfigTxDelayCompensation(&hfdcan1, 0, 7);" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "注意：TDCO=7 仅作为验证用起始值，最终应根据收发器传播延迟和数据段时序进行计算。" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
- "1.  未开启 TDC，导致高速数据段采样问题；" — [[通信/STM32G474_CANFD_JH11_调试记录|STM32G474_CANFD_JH11_调试记录]]
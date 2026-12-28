---
type: concept
created: 2026-10-26
updated: 2026-10-26
tags: [method]
aliases:
  - "In Application Programming"
  - "应用内编程"
  - "IAP"
sources:
  - "[[sources/固件升级_a592f9]]"

generation_complete: true
---

# IAP（In applicating Programing）

## 定义

IAP（In Application Programming，资料中写作 In applicating Programing）指在软件运行过程中实现对 Flash 的擦除、写入与编程，从而完成固件更新或参数存储。典型方案将程序划分为 [[Bootloader]] 与 [[APP]] 两部分：[[Bootloader]] 负责通信、下载、校验与程序切换，[[APP]] 负责业务逻辑运行。

## 关键特征

- 由运行中的程序发起 Flash 擦写与编程，而非依赖外部专用编程器。
- 常采用 [[Bootloader]] + [[APP]] 的分区结构，支持固件下载、校验和跳转。
- 需要芯片具备可用通信接口，且 ROM/RAM 空间满足 Bootloader、APP 与升级缓存需求。
- 依赖芯片 ROM 支持在线擦写；升级期间需保证供电与流程可靠性。

## 应用

- 嵌入式设备现场固件升级，减少拆机与专用烧录工具的使用。
- 通过串口、CAN、USB、以太网等通信接口接收新固件并写入 Flash。
- 保留 [[Bootloader]]，以便在 [[APP]] 异常或升级失败时恢复系统。
- 与 [[ICP（In Circuit Programing）|ICP]]、[[ISP（In System Programing）|ISP]] 相比，IAP 更强调由应用侧软件控制升级过程，常见于产品量产后的维护与远程升级场景。

## 相关概念

- [[concepts/icpin-circuit-programing|ICP（In Circuit Programing）]]
- [[concepts/ispin-system-programing|ISP（In System Programing）]]
- [[concepts/bootloader|Bootloader]]
- [[concepts/app|APP]]
- [[concepts/升级流程|升级流程]]

## 相关实体

## 来源提及

- "3)  IAP（In applicating Programing）：1. 通过软件在运行时实现 Flash 擦写与编程。" — [[固件升级|固件升级]]
- "要实现 IAP，开发者需先考虑以下条件是否满足：
- 芯片是否具备通信接口（UART / SPI / I²C / BLE / Wi-Fi）
- ROM / RAM 空间是否充足
- ROM 是否支持在线擦写" — [[固件升级|固件升级]]
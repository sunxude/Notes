---
type: concept
created: 2026-10-26
updated: 2026-10-26
sources:
  - "[[sources/固件升级_a592f9]]"
tags:
generation_complete: true
---

# ISP（In System Programing）

## 定义

ISP（In System Programing，亦常写作 In System Programming，系统内编程）是一种利用芯片出厂固化的 [[Bootloader]]（ROM Bootloader），通过 UART、SPI、I²C 等接口与上位机或编程器交互，在芯片已贴装于系统板上的情况下完成固件烧录的方法。

## 关键特征

- 依赖芯片厂商固化的 ROM [[Bootloader]]，进入条件、通信协议和烧录流程由厂商定义，开发者无法修改其逻辑。
- 通常需要将特定引脚拉高或拉低以进入 ISP 模式，再通过 UART、SPI、I²C 等接口与上位机交互。
- 无需拆卸芯片即可在系统内烧录，但灵活性和烧录速度通常不如 [[ICP（In Circuit Programing）]]。
- 功能受 ROM Bootloader 限制，适合标准化烧录流程，不适合依赖复杂调试或高频反复烧录的开发场景。

## 应用

- 量产阶段对已贴装芯片进行初始固件烧录。
- 设备无法正常启动或应用内更新机制不可用时，用于固件恢复和后期维护。
- 缺少调试接口或调试器时，通过串行接口完成系统内编程。
- 与 [[IAP（In applicating Programing）]] 相比，ISP 不依赖用户应用代码中的更新逻辑，但更新机制受芯片厂商固化实现约束。

## 相关概念

- [[concepts/icpin-circuit-programing|ICP（In Circuit Programing）]]
- [[concepts/iapin-applicating-programing|IAP（In applicating Programing）]]
- [[concepts/bootloader|Bootloader]]

## 相关实体

## 来源提及

- "2)  ISP（In System Programing）：芯片出厂前通常会自带一小段ROM Bootloader，可通过 UART/SPI/I²C 等接口与上位机交互，实现系统内烧录。" — [[固件升级|固件升级]]
- "进入方式通常需拉高或拉低特定引脚。" — [[固件升级|固件升级]]
- "特点是开发者无法修改ROM Bootloader逻辑，灵活性较差，烧录速度也比不上ICP，ISP常用于量产烧录或后期维护。" — [[固件升级|固件升级]]
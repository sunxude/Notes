---
type: concept
created: 2026-10-26
updated: 2026-10-26
tags: [standard]
aliases:
  - "SWD"
  - "JTAG"
  - "调试接口"
sources:
  - "[[sources/固件升级_a592f9]]"

generation_complete: true
---

# SWD/JTAG 接口

## 定义

SWD/JTAG 是芯片的调试与编程接口，源文件将其定位为 [[ICP（In Circuit Programing）|ICP（在线编程）]] 的物理通道：使用仿真器经 SWD/JTAG 接口直接把程序烧入芯片。与 [[ISP（In System Programing）|ISP]] 通过 UART/SPI/I²C 走 ROM Bootloader 的方式相比，SWD/JTAG 由调试硬件直接控制内核与 Flash 控制器，因此不受厂商 Bootloader 逻辑限制，烧录速度也更快。

## 关键特征

- **直接控制内核与 Flash 控制器**：不经过厂商的 ROM Bootloader，绕开了 Bootloader 的协议与逻辑约束。
- **烧录速度快**：相比经 UART/SPI/I²C 的 ISP 方式，硬件直连带来更高的编程效率。
- **完整的调试能力**：通常提供断点、单步执行、内存读写等调试功能，是研发阶段排错的重要手段。
- **依赖调试引脚与仿真器**：需要芯片引出调试引脚并连接仿真器，硬件连接是使用前提。
- **受物理接入限制**：难以用于已封装或现场部署的设备，因为这类设备通常无法再引出调试接口。

## 应用

- **研发阶段**：作为调试与程序下载的主要手段，配合断点、单步、内存访问进行开发与验证。
- **产线烧录**：作为 ICP（在线编程）的物理通道，在量产环节以较高速度完成芯片编程。
- **不适用场景**：已封装或现场部署的设备难以接入调试引脚，此类场景更多依赖 [[ISP（In System Programing）|ISP]] 或 IAP 完成升级。

## 相关概念

- [[concepts/icpin-circuit-programing|ICP（In Circuit Programing）]]
- [[concepts/ispin-system-programing|ISP（In System Programing）]]

## 相关实体

## 来源提及

- "ICP（In Circuit Programing）：使用仿真器（如 J-Link、ST-Link）经 SWD/JTAG 接口进行编程。" — [[固件升级|固件升级]]
- "ISP（In System Programing）：芯片出厂前通常会自带一小段ROM Bootloader，可通过 UART/SPI/I²C 等接口与上位机交互，实现系统内烧录。" — [[固件升级|固件升级]]
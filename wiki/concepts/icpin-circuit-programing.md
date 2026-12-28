---
type: concept
created: 2026-10-26
updated: 2026-10-26
tags: [method]
aliases:
  - "In Circuit Programming"
  - "在线编程"
  - "ICP"
sources:
  - "[[sources/固件升级_a592f9]]"

generation_complete: true
---

# ICP（In Circuit Programing）

## 定义

ICP 是 In Circuit Programing（在线编程）的缩写，指通过仿真器（如 J-Link、ST-Link）经 SWD/JTAG 接口直接对目标芯片进行在线编程的烧录方式。编程时由仿真器经调试接口控制芯片内部逻辑完成写入，通常不依赖芯片内预置的 Bootloader。

## 关键特征

- **依赖仿真器与调试接口**：通过 SWD/JTAG 等调试接口完成编程，需要 J-Link、ST-Link 等仿真器参与。
- **不依赖 Bootloader**：与需要芯片内预置引导程序的方案不同，ICP 直接经调试接口访问芯片，无需预置 Bootloader。
- **面向开发阶段**：属于开发与调试阶段常用的烧录方式，与调试器紧密配合。
- **烧录速度**：相比 [[ISP（In System Programing）]]，ICP 的烧录速度相对较慢。

## 应用

- 开发阶段的程序下载与在线调试，配合仿真器进行断点、单步等调试操作。
- 产品研发初期的固件反复烧写与验证。
- 产线或现场需要快速烧录、且对速度要求较高的场景，则更多采用 ISP 方式。

## 相关概念

- [[concepts/ispin-system-programing|ISP（In System Programing）]]
- [[concepts/iapin-applicating-programing|IAP（In applicating Programing）]]

## 相关实体

## 来源提及

- "1)  ICP（In Circuit Programing）：使用仿真器（如 J-Link、ST-Link）经 SWD/JTAG 接口进行编程。" — [[固件升级|固件升级]]
- "特点是开发者无法修改ROM Bootloader逻辑，灵活性较差，烧录速度也比不上ICP，ISP常用于量产烧录或后期维护。" — [[固件升级|固件升级]]
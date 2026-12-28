---
type: concept
created: 2026-10-26
updated: 2026-10-26
tags: [method]
aliases:
  - "RAM Bootloader"
  - "RAM-resident Bootloader"
  - "RAM 运行 Bootloader"
sources:
  - "[[sources/固件升级_a592f9]]"

generation_complete: true
---

# RAM运行bootloader

## 定义

RAM 运行 Bootloader 是一种 Bootloader 执行方式：上电后由固化在芯片内部 ROM 中的一级引导程序（或最小启动代码）将 Bootloader 从 Flash 搬运到 RAM，并在 RAM 中执行。由于此时 CPU 不再从 Flash 取指运行 Bootloader，Flash 控制器与整个 Flash 地址空间（包括 Bootloader 自身所占区域）都处于可擦写状态。

## 关键特征

- **全 Flash 可写**：Bootloader 自身不在 Flash 中执行，因此无需保留不可擦除区域，可对包含 Bootloader 在内的整个 Flash 进行擦除与重编程。
- **无需双 Bootloader**：不需要 [[双bootloader]] 那样的 A/B 分区与跳转逻辑，仅用一份 Bootloader 即可完成其自升级，节省 Flash 空间。
- **依赖足够 RAM**：需要一片能够完整容纳 Bootloader 代码及运行栈、数据的 RAM 区域，RAM 容量与可用连续性是该方案的前提。
- **升级期间无保护伞**：Bootloader 在 RAM 中运行，若运行过程中出现异常（供电跌落、复位、RAM 数据被破坏、跳转错误），将没有可回退的 Flash 内 Bootloader，系统可能彻底无法启动，风险高于普通"变砖"。
- **单次上电内完成**：RAM 内容掉电即失，Bootloader 每次上电都需重新搬运，因此自升级必须在同一次上电周期内完成写入与校验。

## 应用

- Flash 容量紧张、无法承担双份 Bootloader 或双分区镜像的嵌入式设备。
- 需要现场升级 Bootloader 自身（修复引导缺陷、更换升级协议或密钥）的固件升级流程。
- 由 ROM 引导程序或安全启动 ROM 支持"从 RAM 启动"的 MCU/SoC 平台。
- 作为 [[Bootloader]] 升级策略的一种备选方案，与 [[双bootloader]] 方案在空间、可靠性与复杂度之间进行权衡；实际设计中常配合掉电检测、写入校验与升级流程的原子性保障来降低风险。

## 相关概念

- [[concepts/bootloader|Bootloader]]
- [[concepts/双bootloader|双bootloader]]

## 相关实体

## 来源提及

- "把Bootloader 加载到 RAM 中运行，从而可以自由擦写整个 Flash（包括自身所在区域）。" — [[固件升级|固件升级]]
- "允许完全自由地重写Flash布局（包括Bootloader区）；" — [[固件升级|固件升级]]
- "一旦RAM运行异常（如掉电），可能导致系统不可启动，比前面提及的变砖更加严重；" — [[固件升级|固件升级]]
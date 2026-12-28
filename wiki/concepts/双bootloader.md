---
type: concept
created: 2026-10-26
updated: 2026-10-26
sources:
  - "[[sources/固件升级_a592f9]]"
tags:
generation_complete: true
---

# 双bootloader

## 定义

双 Bootloader（双引导程序）是一种固件引导架构方案：在设备 Flash 中同时部署主 Bootloader 与子 Bootloader 两级引导程序。正常运行时由主 Bootloader 负责系统启动与 APP 升级；当主 Bootloader 需要升级、升级失败或被破坏时，由子 Bootloader 接管引导与恢复工作。该方案的核心目的是解决 Bootloader 自身无法自我升级（自举更新）的固有难题。

## 关键特征

- **两级引导结构**：主 Bootloader 与子 Bootloader 相互独立存放，职责分离、互为备份。
- **自升级能力**：主 Bootloader 可由子 Bootloader 擦写更新，突破"Bootloader 不能升级自己"的限制。
- **故障兜底**：主 Bootloader 校验失败或跳转异常时，控制权移交子 Bootloader，避免设备变砖。
- **安全性提升**：升级入口收敛于子 Bootloader，可集中实施校验、签名验证与回滚保护。
- **资源开销**：需额外占用一段 Flash 空间，对存储受限的 MCU 需权衡。
- **流程复杂度高**：启动判定、状态标志维护、两次 [[跳转]] 链路以及 [[RAM运行bootloader]] 等变体，使调试与验证门槛明显提高。

## 应用

- 对可用性要求高、不允许因升级失败而返修的嵌入式设备（工业控制、汽车电子、医疗设备）。
- 需要远程或现场反复升级 Bootloader 本身的 OTA 场景。
- 需要可靠回滚与安全启动链的多阶段升级系统。
- 存储空间较充裕、且能承受较高开发与测试成本的平台。

## 相关概念

- [[concepts/bootloader|Bootloader]]
- [[concepts/app|APP]]
- [[concepts/ram运行bootloader|RAM运行bootloader]]
- [[concepts/跳转|跳转]]

## 相关实体

## 来源提及

- "在一些高可靠性或多阶段升级场景中，会使用两个 Bootloader：主Bootloader 和 子Bootloader。" — [[固件升级|固件升级]]
- "正常情况下，主Bootloader 负责设备启动与APP升级，当主Bootloader需要升级或者被破坏时，子Bootloader进行接管。" — [[固件升级|固件升级]]
- "解决“Bootloader自身无法自升级”的问题；" — [[固件升级|固件升级]]
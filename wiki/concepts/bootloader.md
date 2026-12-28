---
type: concept
created: 2026-10-26
updated: 2026-10-26
tags: [term]
aliases:
  - "引导程序"
  - "引导加载程序"
  - "Boot Loader"
sources:
  - "[[sources/固件升级_a592f9]]"

generation_complete: true
---

# Bootloader

## 定义

Bootloader（引导程序）是系统复位或上电后首先运行的引导代码。在 IAP 架构中，它根据[[升级标志位]]、[[超时等待]]结果或外部命令，决定停留在升级模式，还是[[跳转]]到 [[APP]] 执行用户程序。它负责升级过程中的通信、固件下载、校验与程序切换，是 [[IAP]]（In-Application Programming，应用内编程）方案的核心组件。

## 关键特征

- **上电首执行**：系统启动后最先运行，负责初始化基础运行环境并接管启动流程。
- **启动决策**：依据[[升级标志位]]、[[超时等待]]或外部触发条件，选择进入升级模式或跳转到 [[APP]]。
- **升级管理**：承担与上位机或升级源的通信、固件下载、完整性校验和程序切换等职责。
- **可靠性与可恢复性**：校验失败或升级中断时，通常保留重试或恢复机制，避免设备无法启动。
- **自身升级受限**：单个 Bootloader 难以在运行中安全覆盖自身，需借助[[双bootloader]]或[[RAM运行bootloader]]等方案扩展。

## 应用

- 嵌入式设备的 IAP 固件升级与现场更新。
- 设备启动时的程序选择与模式切换。
- 升级失败后的恢复与回滚。
- Bootloader 自身维护场景，如[[双bootloader]]和[[RAM运行bootloader]]方案。

## 相关概念

- [[concepts/app|APP]]
- [[concepts/iapin-applicating-programing|IAP（In applicating Programing）]]
- [[concepts/跳转|跳转]]
- [[concepts/升级标志位|升级标志位]]
- [[concepts/超时等待|超时等待]]
- [[concepts/双bootloader|双bootloader]]
- [[concepts/ram运行bootloader|RAM运行bootloader]]

## 相关实体

## 来源提及

- "程序通常分为两部分：
- Bootloader（引导程序）：负责通信、下载、校验与切换；" — [[固件升级|固件升级]]
- "系统启动后首先运行 Bootloader。" — [[固件升级|固件升级]]
- "Bootloader 决定：
- 是否进入升级模式；
- 还是直接跳转到 APP。" — [[固件升级|固件升级]]
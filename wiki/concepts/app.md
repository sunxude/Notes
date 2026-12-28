---
type: concept
created: 2026-10-26
updated: 2026-10-26
tags: [term]
aliases:
  - "应用程序"
  - "Application"
sources:
  - "[[sources/固件升级_a592f9]]"

generation_complete: true
---

# APP

## 定义

APP（Application，应用程序）是 [[IAP]]（In Application Programming，在应用中编程）架构中的应用程序部分，承载产品的实际业务逻辑。在典型的 IAP 双区结构中，存储器被划分为 [[Bootloader]] 区与 APP 区：系统上电后先运行 Bootloader，由其判断是否需要升级固件；若不升级，则通过 [[跳转]] 进入 APP 执行用户功能。

## 关键特征

- **业务逻辑载体**：APP 是最终运行用户功能的代码映像，Bootloader 只负责启动决策与固件搬运。
- **由 Bootloader 引导启动**：是否进入 APP 由 Bootloader 判断（通常依据升级标志、固件有效性校验结果）决定，而非直接复位运行。
- **跳转需严格初始化**：跳转前必须关闭全局中断，避免跳转过程中被中断打断；随后重设主栈指针 MSP（通常取自 APP 向量表首字），再跳转到 APP 的 `Reset_Handler` 开始执行。
- **向量表需正确映射**：APP 使用自身的向量表，跳转后需保证异常向量指向 APP 的中断服务程序，否则中断会进入错误的入口。
- **异常风险**：若未关闭中断、未重设 MSP 或直接以函数调用方式进入 APP，可能出现启动异常、HardFault 或程序跑飞。

## 应用

- **带在线升级功能的嵌入式产品**：MCU/SoC 固件通过 Bootloader + APP 分区实现现场升级，升级失败时可由 Bootloader 重试或回滚。
- **双区（A/B 区）固件方案**：一个区作为 Bootloader，另一区或另两区存放 APP，用于安全升级与版本切换。
- **调试与生产烧录**：可单独烧写或替换 APP 镜像而不改动 Bootloader，便于量产与维护。

## 相关概念

- [[concepts/bootloader|Bootloader]]
- [[concepts/iapin-applicating-programing|IAP（In applicating Programing）]]
- [[concepts/跳转|跳转]]

## 相关实体

## 来源提及

- "程序通常分为两部分：
- Bootloader（引导程序）：负责通信、下载、校验与切换；
- APP（应用程序）：正常业务逻辑运行部分。" — [[固件升级|固件升级]]
- "Bootloader 决定：
- 是否进入升级模式；
- 还是直接跳转到 APP。" — [[固件升级|固件升级]]
- "注意：跳转时应先关闭中断、重设堆栈指针（MSP）、并跳转至 APP 的 Reset_Handler，否则可能导致启动异常。" — [[固件升级|固件升级]]
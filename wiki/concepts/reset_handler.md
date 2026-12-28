---
type: concept
created: 2026-10-26
updated: 2026-10-26
tags: [term]
aliases:
  - "Reset Handler"
  - "复位处理函数"
  - "复位向量"
sources:
  - "[[sources/固件升级_a592f9]]"

generation_complete: true
---

# Reset_Handler

## 定义

Reset_Handler 是 [[APP]] 固件复位后真正开始执行的处理函数入口。其入口地址存放在 APP 向量表的第二个 32 位字中，即 `APP_ADDRESS + 4`。向量表首字 `APP_ADDRESS` 保存的是初始主栈指针 MSP，而不是可执行指令。

因此，[[Bootloader]] 跳转到 APP 时必须跳转到 Reset_Handler，而不能直接跳转到 APP 起始地址；否则会把初始 MSP 值当作指令执行，导致启动异常。

## 关键特征

- **位于 APP 向量表第二字**：Reset_Handler 的地址为 `APP_ADDRESS + 4`，紧随保存初始 MSP 的首字之后。
- **与栈顶初始化配套使用**：合法启动 APP 时，需要先用 `APP_ADDRESS` 处的值设置 MSP，再跳转到 Reset_Handler。
- **不能与 APP 起始地址混淆**：`APP_ADDRESS` 处存放的是初始栈顶值，不是代码入口。
- **通过函数指针调用**：典型实现先取出 `APP_ADDRESS + 4` 处的地址并转换为函数指针，再执行调用。

## 应用

在 [[Bootloader]] 跳转到 [[APP]] 的场景中，常见代码模式如下：

c
typedef void (*pFunction)(void);

pFunction JumpToApplication;
uint32_t JumpAddress;

JumpAddress = *(__IO uint32_t*)(APP_ADDRESS + 4);
JumpToApplication = (pFunction)JumpAddress;

__set_MSP(*(__IO uint32_t*)APP_ADDRESS);
JumpToApplication();

该流程与 [[中断关闭与堆栈重设]] 配合完成一次合法的固件启动：先关闭中断并重设 MSP，再通过 Reset_Handler 进入 APP。理解 Reset_Handler 与向量表首字的区别，是手写 Bootloader [[跳转]] 代码时最常见的正确性要点。

## 相关概念

- [[concepts/app|APP]]
- [[concepts/bootloader|Bootloader]]
- [[concepts/跳转|跳转]]
- [[concepts/中断关闭与堆栈重设|中断关闭与堆栈重设]]

## 相关实体

## 来源提及

- "==注意：跳转时应先关闭中断、重设堆栈指针（MSP）、并跳转至 APP 的 Reset_Handler，否则可能导致启动异常。==" — [[固件升级|固件升级]]
- "    JumpAddress = *(__IO uint32_t*) (APP_ADDRESS + 4);//获取Reset_Handler指针" — [[固件升级|固件升级]]
---
type: entity
created: 2026-10-21
updated: 2026-10-21
tags: [product]
aliases:
  - "STM32 微控制器"
  - "STM32 MCU"
  - "意法半导体 STM32"
sources:
  - "[[sources/can_b94ddd]]"
generation_complete: true
---

# STM32

## 描述

STM32 是意法半导体（ST）推出的 32 位微控制器系列，在本笔记中作为 CAN 通信的软硬件落地平台出现，即把 CAN 协议的位时序、采样点等理论参数映射到具体寄存器与库函数上的载体。笔记记录了一个实测细节：在 STM32 上使用 [[HAL库]] 编写 CAN 程序时，调用 `HAL_FDCAN_Init()` 时库内部已经对成员变量执行过“−1”操作，因此配置分频、数据时间段等参数时不必再自行减一。这一发现属于典型的“库已代劳”类陷阱，直接影响 [[位速率]] 与 [[采样点]] 的实际计算结果。笔记同时留下一个待确认的疑问：STM32 是否把位时序中的传播时间段（PTS）与相位缓冲段 1（PBS1）合并到了一起。由此可见，本文并非纯理论综述，而是一份面向 STM32 FDCAN 实操的 [[can]] 学习记录，协议概念与 STM32 寄存器/库配置在这里被直接对应起来。

## 相关实体

- [[entities/stm32-hal-库|HAL库]]

## 相关概念

- [[concepts/fdcan-位时序配置|位时序]]
- [[concepts/采样点|采样点]]
- [[concepts/can|can]]
- [[concepts/baudrate|位速率]]

## 来源提及

- "在stm32使用HAL库写程序时==HAL_FDCAN_Init()==已经将成员变量进行了==-1==操作所以配置分频、数据时间段之类的不需要-1，该是3就是3。" — [[通信/CAN|CAN]]
- "同步段(SS) | 传播时间段(PTS) |相位缓冲段1(PBS1) | 相位缓冲段2(PSB2) ==stm32将PTS和PBS1合到一起了？==" — [[通信/CAN|CAN]]
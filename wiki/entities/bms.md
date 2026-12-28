---
type: entity
created: 2026-11-02
updated: 2026-11-02
tags: [other]
aliases:
  - "电池管理系统"
  - "Battery Management System"
  - "Bms_Manager"
sources:
  - "[[sources/框架写法_040c02]]"

generation_complete: true
---

# BMS

## 描述

BMS 是本文工程管理中的电池管理系统（Battery Management System），按电池组划分为 A、B 两组，分别由 `Bms_Manager.Bms_A_Info` 与 `Bms_Manager.Bms_B_Info` 两个结构体描述，并通过 RS485 总线与 MCU 通信。它是[[事件队列]]与[[故障管理]]的主要数据源：USART1 空闲中断接收到一帧后，向队列投递 `EVT_BMS_A_FRAME` 或 `EVT_BMS_B_FRAME`，再由任务层的 `Bms_ParseFrame` 完成帧解析。当解析出的电量等级发生跳变时，系统会产生 `EVT_BAT_LEVEL_CHANGED` 事件，用于驱动蜂鸣器提示。与此同时，BMS 也是[[表驱动状态机]]治理的对象：A/B 电池的健康、低电与拔出状态分别映射为 `PWR_EV_BAT_A_OK`、`PWR_EV_BAT_A_LOW`、`PWR_EV_BAT_A_GONE` 等电源事件，并驱动状态机进入 `PWR_ST_RUN_A`、`PWR_ST_RUN_B`、`PWR_ST_RUN_AB` 等运行状态。在通信可靠性方面，心跳超时被要求从「隐式断连」改为显式记录 `Fault_Record(FAULT_BMS_A_COMM)`，使通信异常进入统一的故障管理流程，而非静默失效。

## 相关实体

## 相关概念

- [[concepts/事件队列|事件队列]]
- [[concepts/表驱动状态机|表驱动状态机]]
- [[concepts/故障管理|故障管理]]
- [[concepts/事件分发器|事件分发器]]

## 来源提及

- "case EVT_BMS_A_FRAME:
        Bms_ParseFrame(&Bms_Manager.Bms_A_Info, e->payload, e->len);" — [[stm32/框架写法|框架写法]]
- "2. **BMS 心跳超时从“隐式断连”变成显式故障**——你 `Get_BmsA_Check` 里 `dis_connect_time++ > 2000` 的地方顺手 `Fault_Record(FAULT_BMS_A_COMM)`，现场排查 485 断连问题时不用猜。" — [[stm32/框架写法|框架写法]]
- "> 关键手法：**“什么时候切”的判断逻辑产生事件，"怎么切"的动作全在状态机里**。" — [[stm32/框架写法|框架写法]]
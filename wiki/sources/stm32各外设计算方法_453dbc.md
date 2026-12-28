---
type: source
created: 2026-10-20
updated: 2026-10-20
sources:
  - "[[sources/iwdg]]"
  - "[[concepts/wwdg]]"
  - "[[concepts/pwm]]"
  - "[[concepts/定时器]]"
  - "[[concepts/rtc]]"
  - "[[concepts/can]]"
  - "[[concepts/prescaler预分频器]]"
  - "[[concepts/超时时间]]"
  - "[[concepts/占空比]]"
  - "[[concepts/时间量子]]"
  - "[[concepts/采样点]]"
  - "[[concepts/位时间]]"
  - "[[concepts/apb1时钟]]"
  - "[[concepts/arr]]"
  - "[[concepts/ccr]]"
  - "[[concepts/baudrate]]"
tags:
  - other
aliases:
  - STM32外设参数计算方法
  - STM32 Peripheral Calculation Methods
contentHash: 5bb-54006731
source_file: "[[stm32/stm32各外设计算方法]]"
generation_complete: true
---

# stm32各外设计算方法 - 摘要

## 来源

- 原始文件: [[stm32/stm32各外设计算方法]]
- 已摄入: 2026-10-20

## 核心内容

本笔记是一份面向工程配置的 STM32 外设参数计算速查资料，按外设分为六节：[[iwdg|IWDG]]、[[concepts/wwdg|WWDG]]、[[concepts/pwm|PWM]]、[[concepts/定时器|定时器]]、[[concepts/rtc|RTC]] 与 [[concepts/can|CAN]]。每节采用“公式 + 数值示例”的结构，先用具体数值（LSI=32kHz、[[concepts/apb1时钟|APB1]]=42MHz、定时器时钟=84MHz）演示如何从目标时间或频率反推寄存器取值，再给出对应的计算结果。

全篇贯穿一条统一的换算链条：**时钟源频率 → 经[[concepts/prescaler预分频器|预分频器]]得到[[concepts/计数器频率|计数器频率]] → 由计数范围或比较值得到[[concepts/超时时间|超时时间]]、[[concepts/更新频率|更新频率]]或[[concepts/占空比|占空比]]**。笔记还特别提示 LSI 标称 32kHz 但实际可能在 30–40kHz 之间，因此基于 32kHz 算出的看门狗超时只能视为近似值。该资料以 #stm32 #外设 #计算 三个标签归档，适合在 CubeMX 或寄存器级开发时快速核对时序参数。

## 关键实体

源文件为纯技术笔记，未涉及具体组织、人物、产品或地点等实体，内容全部围绕外设概念展开。

## 关键概念

- 看门狗类：[[iwdg|IWDG]] 与 [[concepts/wwdg|WWDG]]，二者的时长计算依赖 [[concepts/超时时间|超时时间]]、[[concepts/重载值|重载值]]、[[concepts/窗口值|窗口值]] 与 [[concepts/lsi|LSI]]、[[concepts/apb1时钟|APB1时钟]]。
- 定时与 PWM 类：[[concepts/定时器|定时器]]、[[concepts/pwm|PWM]]，涉及 [[concepts/prescaler预分频器|PSC]]、[[concepts/arr|ARR]]、[[concepts/ccr|CCR]]、[[concepts/占空比|占空比]]、[[concepts/占空比分辨率|占空比分辨率]]、[[concepts/更新频率|更新频率]]、[[concepts/定时周期|定时周期]] 与 [[concepts/倍频系数|倍频系数]]。
- 实时时钟：[[concepts/rtc|RTC]] 的唤醒周期换算。
- 总线时序：[[concepts/can|CAN]] 的 [[concepts/位时间|位时间]] 由 [[concepts/同步段|同步段]]、[[concepts/时间段1|时间段1]]、[[concepts/时间段2|时间段2]] 组成，配合 [[concepts/时间量子|时间量子]]、[[concepts/brp|BRP]]、[[concepts/采样点|采样点]] 与 [[concepts/baudrate|BaudRate]] 完成配置。
- 公共环节：[[concepts/prescaler预分频器|预分频器]] 与 [[concepts/计数器频率|计数器频率]] 是四类外设计算的共同中间量。

## 要点

- **IWDG**：计数器频率 = LSI频率 / 预分频器，超时时间 = 重载值 / 计数器频率；LSI=32kHz、预分频 64 得 500Hz，重载值 4095 时超时 **8.19 秒**。预分频档位为 4–256。
- **WWDG**：WWDG时钟 = APB1时钟 / 4096，再经 1/2/4/8 预分频；APB1=42MHz 得 10254Hz，预分频 8 得 1281.75Hz，计数器 127、窗口 80 时超时约 **36.7ms**。
- **PWM**：频率 = 定时器时钟 / [(PSC+1)×(ARR+1)]，分辨率 = ARR+1；84MHz、PSC=83、ARR=999 得 **1kHz** 与 0.1% 精度。
- **占空比换算**：占空比 = CCR/(ARR+1)×100%，反向 CCR = 占空比×(ARR+1)/100；ARR=999 时 50% → 500、75% → 750。
- **定时器**：时钟 = APB时钟 × 倍频系数 → 计数器频率 = 时钟/(PSC+1) → 更新频率 = 计数器频率/(ARR+1) → 周期 = 1/更新频率；PSC=8399、ARR=9 得 **1ms** 定时。
- **RTC**：唤醒周期 = WakeUp Counter /（RTCCLK / 16），RTCCLK 经固定 16 分频作为唤醒计数时钟。
- **CAN**：TQ = (BRP+1)/APB1时钟；BaudRate = FDCAN_CLK / ((1+TSEG1+TSEG2)×Prescaler)；采样点 = (1+TSEG1)/(1+TSEG1+TSEG2)。
- **误差提示**：LSI 实际频率在 30–40kHz 之间波动，基于标称 32kHz 的看门狗超时计算需预留裕量。
- **统一思路**：所有外设的配置都可归结为“时钟源 → 预分频 → 计数范围 → 时间/频率/占空比”的四步反推。

## 来源提及

- "#stm32  #外设  #计算" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "WWDG时钟 = APB1时钟 / 4096" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "BaudRate = FDCAN_CLK / ((1+TSEG1+TSEG2) * Prescaler)" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "计数器频率 = LSI频率 / 预分频器" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "超时时间 = 重载值 / 计数器频率" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "计数器频率 = 32000 / 64 = 500Hz" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "超时时间 = 4095 / 500 = 8.19秒" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "超时时间 = (计数器值 - 窗口值) / 计数器频率" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "WWDG时钟 = 42000000 / 4096 = 10254Hz" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "超时时间 = (127 - 80) / 1281.75 = 36.7ms" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "PWM频率 = 定时器时钟频率 / [(PSC + 1) × (ARR + 1)]" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "占空比分辨率 = ARR + 1" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "PWM频率 = 84MHz / (84 × 1000) = 1kHz" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "占空比 = CCR / (ARR + 1) × 100%" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "定时器时钟频率 = APB时钟频率 × 倍频系数" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "更新频率 = 计数器频率 / (ARR + 1)" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "定时周期 = 1 / 更新频率" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "计数器频率 = 84MHz / (8399 + 1) = 10kHz" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "唤醒周期 = WakeUp Counter/（RTCCLK / 16）" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "一个位时间 = 同步段(SS) + 时间段1(BS1) + 时间段2(BS2)" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "Sample Point = (1+TSEG1) / (1+TSEG1+TSEG2)" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "LSI频率：约32kHz（实际可能在30-40kHz之间）" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "LSI = 32kHz" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "预分频器：4, 8, 16, 32, 64, 128, 256" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "预分频器：1, 2, 4, 8" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
- "CCR = 占空比 × (ARR + 1) / 100" — [[stm32/stm32各外设计算方法|stm32各外设计算方法]]
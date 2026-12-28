---
type: entity
created: 2026-12-15
updated: 2026-12-15
sources:
  - "[[sources/项目所遇到的问题_321c70]]"
tags:
  - "other"
aliases:
  - "ADC 校准启动函数"
  - "ADC Calibration Start"
generation_complete: true
---

# HAL_ADCEx_Calibration_Start

## 描述

HAL_ADCEx_Calibration_Start 是 STM32 HAL 库中用于启动 [[ADC]] 内部校准的接口函数，在该踩坑记录中作为 ADC 使用前的必备步骤出现。笔记给出的调用形式为 `HAL_ADCEx_Calibration_Start(&hadc1, ADC_SINGLE_ENDED)`，即以 ADC 句柄指针（`&hadc1`）加单端输入模式作为参数。该函数对应笔记中“使用之前一定要校准”这一条经验，说明 ADC 在开始采样前需要先完成 [[校准]] 以消除内部误差。它是该笔记中唯一出现的具体代码片段，因此被视为整条踩坑记录里最可执行的一条操作细节。

## 相关实体

## 相关概念

- [[concepts/adc|ADC]]
- [[concepts/校准|校准]]

## 来源

- "HAL_ADCEx_Calibration_Start(&hadc1,ADC_SINGLE_ENDED)" — [[sources/项目所遇到的问题_321c70|项目所遇到的问题]]
- "使用之前一定要校准" — [[sources/项目所遇到的问题_321c70|项目所遇到的问题]]

## 来源提及

- "使用之前一定要校准
```
HAL_ADCEx_Calibration_Start(&hadc1,ADC_SINGLE_ENDED);
```" — [[stm32/项目所遇到的问题|项目所遇到的问题]]
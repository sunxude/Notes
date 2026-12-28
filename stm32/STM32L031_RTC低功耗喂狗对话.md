# STM32L031 RTC 低功耗唤醒与喂狗问题对话记录

> 主题：STM32L031 在低功耗模式下使用 RTC 唤醒并执行 IWDG 喂狗，但实际未按预期喂狗。
>
> 注：用户所贴源码中的部分中文注释存在编码异常，本文保留其代码逻辑，并在必要处使用清晰注释重新整理。

---

## 1. 初始问题

**用户：**

我用 STM32L031 低功耗的时候想要用 RTC 唤醒执行喂狗处理，但是实际上并没有喂狗，为什么？

**ChatGPT：**

最可能的原因不是“RTC 没执行喂狗”，而是低功耗期间 IWDG 仍在计数，或者你使用 STANDBY 后误以为程序会从休眠位置继续运行。

STM32L031 的 RTC、IWDG 及其时钟不会因为进入 STOP/STANDBY 自动停止。[STM32L031 数据手册](https://www.st.com/resource/en/datasheet/stm32l031g4.pdf)

常见情况如下。

### 1.1 RTC 唤醒周期大于 IWDG 超时时间

IWDG 最大超时时间近似为：

$$
T_{\max}=\frac{256\times4096}{f_{LSI}}
$$

LSI 典型约 40 kHz，因此通常只有约 26 秒，而且 LSI 有较大误差。若每隔 30 秒、60 秒才让 RTC 唤醒，IWDG 会在 RTC 之前复位 MCU，自然执行不到喂狗代码。

解决方法：

- RTC 周期必须明显小于 IWDG 最短可能超时时间；
- 或不要仅依靠周期唤醒喂狗；
- 根据实际 LSI 频率计算并留足余量。

### 1.2 使用了 STANDBY 模式

STANDBY 被 RTC 唤醒后相当于发生一次复位：

- 不会从 `HAL_PWR_EnterSTANDBYMode()` 后面继续执行；
- SRAM 和普通寄存器内容丢失；
- 程序从复位向量重新进入 `main()`；
- 写在 RTC 回调里的喂狗代码可能不会按预期执行。

STANDBY 唤醒时，应在启动流程非常靠前的位置喂狗：

```c
int main(void)
{
    /* 如果 IWDG 在 Standby 前已经启动，尽早刷新 */
    IWDG->KR = 0xAAAA;

    HAL_Init();
    SystemClock_Config();

    /* 后续初始化 */
}
```

然后通过 `PWR_FLAG_SB` 判断这是 STANDBY 唤醒：

```c
if (__HAL_PWR_GET_FLAG(PWR_FLAG_SB) != RESET)
{
    __HAL_PWR_CLEAR_FLAG(PWR_FLAG_SB);
    /* RTC 唤醒后的业务处理 */
}
```

### 1.3 使用 STOP 模式但 RTC 中断链路不完整

STOP 模式会从休眠位置继续运行，可以在唤醒后喂狗：

```c
HAL_PWR_EnterSTOPMode(PWR_LOWPOWERREGULATOR_ON, PWR_STOPENTRY_WFI);

/* STOP 唤醒后恢复系统时钟 */
SystemClock_Config();

/* 喂狗 */
HAL_IWDG_Refresh(&hiwdg);
```

同时检查：

```c
void RTC_IRQHandler(void)
{
    HAL_RTCEx_WakeUpTimerIRQHandler(&hrtc);
}

void HAL_RTCEx_WakeUpTimerEventCallback(RTC_HandleTypeDef *hrtc)
{
    HAL_IWDG_Refresh(&hiwdg);
}
```

还要确认：

- `RTC_IRQn` 已使能；
- RTC Wakeup Timer 使用了中断模式；
- RTC Wakeup/EXTI 标志被正确清除；
- 没有设置 `SLEEPONEXIT` 导致主程序不能正常继续；
- STOP 唤醒后重新配置了系统时钟。

### 1.4 实际发生的是 IWDG 复位，不是 RTC 唤醒

启动时读取复位原因最容易确认：

```c
bool iwdg_reset = (__HAL_RCC_GET_FLAG(RCC_FLAG_IWDGRST) != RESET);
bool wwdg_reset = (__HAL_RCC_GET_FLAG(RCC_FLAG_WWDGRST) != RESET);
bool standby    = (__HAL_PWR_GET_FLAG(PWR_FLAG_SB) != RESET);

__HAL_RCC_CLEAR_RESET_FLAGS();
```

如果 `iwdg_reset == true`，基本说明 RTC 唤醒周期太长、RTC 没有唤醒，或者喂狗路径没有真正执行。

如果使用的是 WWDG 而不是 IWDG，逻辑还不同：WWDG 有喂狗窗口，喂得过早也可能复位。

参考资料：[STM32L0x1 参考手册 RM0377](https://www.st.com/resource/en/reference_manual/rm0377-ultralowpower-stm32l0x1-advanced-armbased-32bit-mcus-stmicroelectronics.pdf)

---

## 2. STANDBY 是否属于低功耗模式

**用户：**

STANDBY 模式是低功耗模式吗？

**ChatGPT：**

是的。对 STM32L031 来说，STANDBY（待机）属于深度低功耗模式，功耗通常比 SLEEP、STOP 更低，但代价也更大：

- CPU、主时钟和大部分外设停止；
- SRAM 和普通寄存器内容丢失；
- RTC、备份寄存器、IWDG 等可继续工作；
- RTC 唤醒后相当于复位，程序从 `Reset_Handler`、`main()` 重新开始，不会从进入 STANDBY 的下一行继续执行。

因此，喂狗逻辑若写成：

```c
HAL_PWR_EnterSTANDBYMode();
HAL_IWDG_Refresh(&hiwdg);  // RTC 唤醒后不会这样继续执行
```

应该在 `main()` 启动初期尽快喂狗，并检查 Standby 标志：

```c
int main(void)
{
    HAL_Init();

    if (__HAL_PWR_GET_FLAG(PWR_FLAG_SB) != RESET)
    {
        __HAL_PWR_CLEAR_FLAG(PWR_FLAG_SB);

        /* Standby 唤醒后的处理 */
        HAL_IWDG_Refresh(&hiwdg);
    }

    SystemClock_Config();
    /* 其他初始化 */
}
```

还需确保 RTC 唤醒周期短于 IWDG 超时时间。因为 STM32L031 的 IWDG 在 STANDBY 中仍会运行；若看门狗先超时，MCU 发生的是 IWDG 复位，而不是预期的 RTC 唤醒。

如果希望唤醒后从休眠位置继续执行，通常应使用 STOP 模式；如果追求最低功耗且能接受重新启动，则使用 STANDBY 模式。

---

## 3. 第一版 STOP 函数

**用户：**

这是我的低功耗函数：

```c
void Enter_StopMode(void)
{
    HAL_SuspendTick();

    /* 外部中断唤醒 */
    EXTI->IMR |= (1 << 0);

    /* Configure the system Power */
    SystemPower_Config();

    /* Enter Stop Mode */
    HAL_PWR_EnterSTOPMode(PWR_LOWPOWERREGULATOR_ON, PWR_STOPENTRY_WFI);

    /* 恢复时钟，例如 HSE 和 PLL */
    SystemClock_Config();

    /* 恢复 SysTick */
    HAL_ResumeTick();

    /* 重新初始化关键外设 */
    MX_GPIO_Init();

    HAL_ADC_Start(&hadc);
    HAL_ADC_Start_DMA(&hadc, (uint32_t *)adc_values, sizeof(adc_values));

    GPIO_InitTypeDef GPIO_InitStruct;
    GPIO_InitStruct.Pin = GPIO_PIN_6 | GPIO_PIN_7;
    GPIO_InitStruct.Mode = GPIO_MODE_AF_PP;
    GPIO_InitStruct.Pull = GPIO_NOPULL;
    GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_MEDIUM;
    GPIO_InitStruct.Alternate = GPIO_AF4_USART2;
    HAL_GPIO_Init(GPIOB, &GPIO_InitStruct);

    GPIO_InitStruct.Pin = GPIO_PIN_2 | GPIO_PIN_3;
    GPIO_InitStruct.Mode = GPIO_MODE_AF_PP;
    GPIO_InitStruct.Pull = GPIO_NOPULL;
    GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_MEDIUM;
    GPIO_InitStruct.Alternate = GPIO_AF4_LPUART1;
    HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

    // ...
}
```

**ChatGPT：**

从这段函数看，最直接的问题有两个：

1. `Enter_StopMode()` 中没有 `HAL_IWDG_Refresh()`；
2. `EXTI->IMR |= (1 << 0)` 打开的是 GPIO EXTI0，不是 RTC Wakeup 中断线。STM32L031 的 RTC Wakeup 通过 RTC 对应的 EXTI 线唤醒，应由 HAL 的 RTC Wakeup API 配置。

建议加入 RTC 中断处理和回调：

```c
volatile uint8_t rtc_wakeup_flag = 0;

void RTC_IRQHandler(void)
{
    HAL_RTCEx_WakeUpTimerIRQHandler(&hrtc);
}

void HAL_RTCEx_WakeUpTimerEventCallback(RTC_HandleTypeDef *hrtc)
{
    rtc_wakeup_flag = 1;

    /* 也可以直接在这里喂狗 */
    HAL_IWDG_Refresh(&hiwdg);
}
```

RTC 初始化完成后启用周期唤醒：

```c
HAL_RTCEx_DeactivateWakeUpTimer(&hrtc);

if (HAL_RTCEx_SetWakeUpTimer_IT(
        &hrtc,
        RTC_WAKEUP_COUNTER,
        RTC_WAKEUPCLOCK_RTCCLK_DIV16) != HAL_OK)
{
    Error_Handler();
}
```

STOP 函数可以调整为：

```c
void Enter_StopMode(void)
{
    rtc_wakeup_flag = 0;

    HAL_SuspendTick();

    SystemPower_Config();

    HAL_PWR_EnterSTOPMode(PWR_LOWPOWERREGULATOR_ON,
                          PWR_STOPENTRY_WFI);

    /* WFI 返回后应尽快喂狗 */
    HAL_IWDG_Refresh(&hiwdg);

    /* STOP 后恢复系统时钟 */
    SystemClock_Config();

    HAL_ResumeTick();
}
```

还需要检查：

- CubeMX/NVIC 中是否启用了 `RTC global interrupt`；
- 工程中是否存在 `RTC_IRQHandler()`，并调用 `HAL_RTCEx_WakeUpTimerIRQHandler(&hrtc)`；
- RTC 时钟是否来自 STOP 中仍然工作的 LSE 或 LSI；
- RTC 唤醒周期是否小于 IWDG 超时时间，并留足 LSI 误差余量；
- 进入 STOP 前是否存在未清除的 RTC/EXTI 挂起标志；
- 启动时是否能通过 `RCC_FLAG_IWDGRST` 确认看门狗复位。

另外，ADC 使用 DMA 时通常只调用 `HAL_ADC_Start_DMA()`；第三个参数是转换数据数量，不是字节数：

```c
HAL_ADC_Start_DMA(
    &hadc,
    (uint32_t *)adc_values,
    sizeof(adc_values) / sizeof(adc_values[0]));
```

---

## 4. 加入 RTC Wakeup Timer 后的 STOP 函数

**用户：**

```c
void Enter_StopMode(void)
{
    HAL_SuspendTick();

    /* 外部中断唤醒 */
    EXTI->IMR |= (1 << 0);

    SystemPower_Config();

    __HAL_RTC_WAKEUPTIMER_EXTI_CLEAR_FLAG();
    __HAL_PWR_CLEAR_FLAG(PWR_FLAG_WU);

    HAL_RTCEx_SetWakeUpTimer_IT(
        &hrtc,
        0xB4D8,
        RTC_WAKEUPCLOCK_RTCCLK_DIV16);

    HAL_PWR_EnterSTOPMode(PWR_LOWPOWERREGULATOR_ON, PWR_STOPENTRY_WFI);

    SystemClock_Config();
    HAL_ResumeTick();

    MX_GPIO_Init();

    HAL_ADC_Start(&hadc);
    HAL_ADC_Start_DMA(&hadc, (uint32_t *)adc_values, sizeof(adc_values));

    GPIO_InitTypeDef GPIO_InitStruct;
    GPIO_InitStruct.Pin = GPIO_PIN_6 | GPIO_PIN_7;
    GPIO_InitStruct.Mode = GPIO_MODE_AF_PP;
    GPIO_InitStruct.Pull = GPIO_NOPULL;
    GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_MEDIUM;
    GPIO_InitStruct.Alternate = GPIO_AF4_USART2;
    HAL_GPIO_Init(GPIOB, &GPIO_InitStruct);

    GPIO_InitStruct.Pin = GPIO_PIN_2 | GPIO_PIN_3;
    GPIO_InitStruct.Mode = GPIO_MODE_AF_PP;
    GPIO_InitStruct.Pull = GPIO_NOPULL;
    GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_MEDIUM;
    GPIO_InitStruct.Alternate = GPIO_AF4_LPUART1;
    HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

    // ...
}
```

这是我的低功耗函数。

**ChatGPT：**

这版代码里，RTC 定时器虽然配置了，但代码片段中仍然没有看到实际喂狗语句：

```c
HAL_IWDG_Refresh(&hiwdg);
```

另外还有三个隐患：

- `0xB4D8` 在 LSE = 32768 Hz、`DIV16` 时约为 22.6 秒。如果 IWDG 超时小于这个时间，RTC 唤醒前芯片就已经复位；
- 每次进入 STOP 都重新设置 Wakeup Timer，最好先调用 `HAL_RTCEx_DeactivateWakeUpTimer()`；
- RTC 配置应放在 `HAL_SuspendTick()` 前面，因为 RTC HAL 函数内部可能使用 HAL 超时计数。

建议改成：

```c
volatile uint8_t rtc_wakeup_flag = 0;

void Enter_StopMode(void)
{
    rtc_wakeup_flag = 0;

    /* 进入 STOP 前先喂一次狗，获得完整超时时间 */
    HAL_IWDG_Refresh(&hiwdg);

    /* RTC HAL 函数可能使用 HAL_GetTick() 判断超时 */
    if (HAL_RTCEx_DeactivateWakeUpTimer(&hrtc) != HAL_OK)
    {
        Error_Handler();
    }

    __HAL_RTC_WAKEUPTIMER_EXTI_CLEAR_FLAG();
    __HAL_PWR_CLEAR_FLAG(PWR_FLAG_WU);

    if (HAL_RTCEx_SetWakeUpTimer_IT(
            &hrtc,
            0xB4D8,
            RTC_WAKEUPCLOCK_RTCCLK_DIV16) != HAL_OK)
    {
        Error_Handler();
    }

    /* EXTI0 仅在需要外部 GPIO 唤醒时保留 */
    EXTI->IMR |= EXTI_IMR_IM0;

    SystemPower_Config();
    HAL_SuspendTick();

    HAL_PWR_EnterSTOPMode(PWR_LOWPOWERREGULATOR_ON,
                          PWR_STOPENTRY_WFI);

    /* WFI 返回后立即喂狗 */
    HAL_IWDG_Refresh(&hiwdg);

    SystemClock_Config();
    HAL_ResumeTick();

    MX_GPIO_Init();

    HAL_ADC_Start_DMA(
        &hadc,
        (uint32_t *)adc_values,
        sizeof(adc_values) / sizeof(adc_values[0]));

    GPIO_InitTypeDef GPIO_InitStruct = {0};

    GPIO_InitStruct.Pin = GPIO_PIN_6 | GPIO_PIN_7;
    GPIO_InitStruct.Mode = GPIO_MODE_AF_PP;
    GPIO_InitStruct.Pull = GPIO_NOPULL;
    GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_MEDIUM;
    GPIO_InitStruct.Alternate = GPIO_AF4_USART2;
    HAL_GPIO_Init(GPIOB, &GPIO_InitStruct);

    GPIO_InitStruct.Pin = GPIO_PIN_2 | GPIO_PIN_3;
    GPIO_InitStruct.Alternate = GPIO_AF4_LPUART1;
    HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);
}
```

还必须确认 RTC 中断函数存在：

```c
void RTC_IRQHandler(void)
{
    HAL_RTCEx_WakeUpTimerIRQHandler(&hrtc);
}
```

回调中设置标志，用来确认确实是 RTC 唤醒：

```c
void HAL_RTCEx_WakeUpTimerEventCallback(RTC_HandleTypeDef *hrtc_ptr)
{
    if (hrtc_ptr->Instance == RTC)
    {
        rtc_wakeup_flag = 1;

        /* 也可以直接在这里喂狗 */
        HAL_IWDG_Refresh(&hiwdg);
    }
}
```

如果只希望“RTC 唤醒才喂狗”，WFI 后可以这样写：

```c
if (rtc_wakeup_flag)
{
    HAL_IWDG_Refresh(&hiwdg);
}
```

调试阶段建议在回调里翻转一个 GPIO，用示波器确认 RTC 回调是否执行：

```c
HAL_GPIO_TogglePin(GPIOA, GPIO_PIN_1);
```

RTC 周期计算为：

$$
T=\frac{(0xB4D8+1)\times16}{f_{RTC}}
$$

如果使用 32768 Hz LSE：

$$
T\approx22.61\text{ 秒}
$$

因此，IWDG 的实际最短超时时间必须明显大于 22.6 秒。STM32L031 在 STOP 中不会自动停止 RTC 和 IWDG。

参考资料：

- [STM32L031 数据手册](https://www.st.com/resource/en/datasheet/stm32l031g4.pdf)
- [STM32CubeL0 STOP + RTC 示例](https://github.com/STMicroelectronics/STM32CubeL0/blob/master/Projects/NUCLEO-L031K6/Examples/PWR/PWR_STOP_RTC/Src/main.c)

---

## 5. 用户补充实际喂狗位置

**用户：**

忘记了，我是在这里执行喂狗的：

```c
SystemClock_Config();
HAL_IWDG_Refresh();
HAL_ResumeTick();
```

**ChatGPT：**

明白，你确实执行了喂狗；问题不是“没有调用”，而是调用位置偏晚：

```c
HAL_PWR_EnterSTOPMode(...);

/* RTC 唤醒后先进入 RTC_IRQHandler，随后才运行到这里 */
SystemClock_Config();

HAL_IWDG_Refresh(&hiwdg);   // 当前在这里
HAL_ResumeTick();
```

IWDG 在 STOP 模式和恢复系统时钟期间一直计数。如果 RTC 唤醒时已经非常接近超时，`SystemClock_Config()` 尚未完成，IWDG 就可能先复位，因此看起来像“没有喂狗”。

把喂狗提前到 STOP 返回后的第一条操作，并且进入 STOP 前也喂一次：

```c
void Enter_StopMode(void)
{
    /* 进入 STOP 前刷新，获得完整的看门狗周期 */
    HAL_IWDG_Refresh(&hiwdg);

    /* 必须放在 HAL_SuspendTick() 之前 */
    HAL_RTCEx_DeactivateWakeUpTimer(&hrtc);

    __HAL_RTC_WAKEUPTIMER_EXTI_CLEAR_FLAG();
    __HAL_PWR_CLEAR_FLAG(PWR_FLAG_WU);

    if (HAL_RTCEx_SetWakeUpTimer_IT(
            &hrtc,
            0xB4D8,
            RTC_WAKEUPCLOCK_RTCCLK_DIV16) != HAL_OK)
    {
        Error_Handler();
    }

    SystemPower_Config();
    HAL_SuspendTick();

    HAL_PWR_EnterSTOPMode(PWR_LOWPOWERREGULATOR_ON,
                          PWR_STOPENTRY_WFI);

    /* STOP 返回后立即喂狗，不要先恢复时钟 */
    HAL_IWDG_Refresh(&hiwdg);

    SystemClock_Config();
    HAL_ResumeTick();

    /* 后续外设恢复 */
}
```

还要注意：

- 标准 HAL 接口通常是 `HAL_IWDG_Refresh(&hiwdg)`，不是无参数的 `HAL_IWDG_Refresh()`；
- `0xB4D8 + DIV16` 在 32.768 kHz RTC 下约为 22.61 秒；
- IWDG 的最短实际超时时间必须明显大于 RTC 唤醒周期；
- RTC 中断处理函数必须正确调用 HAL；
- `EXTI->IMR |= (1 << 0)` 只是 GPIO EXTI0，与 RTC Wakeup 无关，只有确实需要外部引脚唤醒时才保留。

正确的关键顺序是：

```c
HAL_PWR_EnterSTOPMode(...);
HAL_IWDG_Refresh(&hiwdg);  // 提到 STOP 返回后的第一条操作
SystemClock_Config();
HAL_ResumeTick();
```

如果仍然复位，应读取 `RCC_FLAG_IWDGRST`，并核对 IWDG 的 `Prescaler`、`Reload` 与 RTC 的 22.61 秒周期。

---

## 6. 对话结论

本次排查得出的关键结论如下：

1. STM32L031 的 IWDG 在 STOP 模式期间仍会继续计数；
2. 应在进入 STOP 前刷新一次 IWDG；
3. STOP 返回后应立即刷新 IWDG，再执行 `SystemClock_Config()`；
4. RTC Wakeup Timer 的设置应放在 `HAL_SuspendTick()` 之前；
5. 重设 RTC Wakeup Timer 前应先调用 `HAL_RTCEx_DeactivateWakeUpTimer()`；
6. `EXTI0` 是 GPIO 外部中断线，不是 RTC Wakeup 中断线；
7. RTC 唤醒周期必须明显短于 IWDG 的最短实际超时时间；
8. 应通过 `RTC_IRQHandler()`、RTC 回调、GPIO 翻转和 `RCC_FLAG_IWDGRST` 分别验证唤醒路径与复位原因；
9. 使用 ADC DMA 时，长度参数应传元素数量，而不是数组字节数。

#IWDG #问题汇总 #STM32
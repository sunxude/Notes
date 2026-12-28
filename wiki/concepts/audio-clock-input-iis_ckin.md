---
type: concept
created: 2026-10-20
updated: 2026-10-20
tags: [term]
aliases:
  - "IIS_CKIN"
  - "音频时钟输入"
  - "Audio Clock Input"
sources:
  - "[[sources/时钟树详解_74d192]]"

generation_complete: true
---

# Audio Clock Input (IIS_CKIN)

## 定义

Audio Clock Input (IIS_CKIN) 是 STM32 在 [[RCC]] 配置中的一项音频时钟输入选项，用于为音频外设（典型为 [[SAI]] 接口）引入外部或独立的音频时钟源。它在[[Clock Configuration|时钟树配置]]界面中表现为一个门控分支：只有先使能对应的音频外设，该时钟输入项才会出现并变为可配置状态。

## 关键特征

- **门控可见性**：属于"先使能、后可见"的配置项——未启用 SAI 接口时，时钟树中不存在可配置的音频时钟分支。
- **时钟源可切换**：SAI 的时钟既可以取自 [[HSE]]，也可以在勾选 Audio Clock Input (IIS_CKIN) 后改用独立的定时器提供。
- **与系统主频解耦**：独立音频时钟路径不依赖 SYSCLK，调整系统主频时不会破坏音频采样率。
- **面向抖动敏感场景**：音频采样对时钟抖动与精度极为敏感，因此需要专用的时钟输入路径。
- **与 Master Clock Output 同类**：二者都受外设使能状态控制，属于时钟树中的门控型配置项。

## 应用

- 音频编解码器（Codec）、I2S/SAI 音频接口的时钟方案设计。
- 需要在运行期动态调整系统主频（如低功耗调频、性能切换）而又不希望影响音频播放或录制的场景。
- 使用外部音频晶振或专用音频时钟源提供低抖动主时钟的高保真音频应用。
- 多路音频外设共存时，将音频子系统时钟与系统总线时钟分离的架构设计。

## 相关概念

- [[concepts/sai|SAI]]
- [[concepts/hse|HSE]]
- [[concepts/rcc|RCC]]
- [[concepts/clock-configuration|Clock Configuration]]

## 相关实体

## 来源提及

- "要启用此SAI接口后，其在时钟树中的时钟才会处于可配置状态，SAI接口的时钟，可以从 HSE 获得，当然也可以使用独立的定时器，此时需要勾选RCC配置中的 Audio Clock Input (IIS_CKIN)选项。" — [[stm32/时钟树详解|时钟树详解]]
- "在STM32微控制器中，SAI（Serial Audio Interface，串行音频接口） 是一种高性能、多通道的音频专用接口，专为数字音频信号的传输设计，支持I²S、PCM、TDM等多种音频协议，广泛用于音频播放、录音、语音处理等场景（如智能音箱、车载音响、工业音频采集）。" — [[stm32/时钟树详解|时钟树详解]]
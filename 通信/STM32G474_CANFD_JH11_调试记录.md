# STM32G474 + CAN FD + 达妙 JH11 电机调试记录

## 问题描述

用户使用 **STM32G474VET6** 通过 **CAN FD（1 Mbps 仲裁段 / 5 Mbps
数据段）** 控制达妙 JH11 电机。

逻辑分析仪抓到的现象：

-   STM32 发送控制帧；
-   JH11 电机回复 MASTERID 和状态数据；
-   在 ACK 位之前约 **200 ns**，STM32 将总线拉到显性位，再恢复隐性位；
-   随后逻辑分析仪显示 **Error**。

用户的问题：

> 这是逻辑分析仪误判，还是总线上真的发生了 Error？

## 分析结论

-   更倾向于 **真实发生了 CAN Error**，而不是逻辑分析仪误判。
-   200 ns 正好等于 **5 Mbps 数据段一个 Bit 时间**，更像是 STM32
    检测到协议错误后主动发送 Error Flag。
-   Error 更可能发生在 **CRC Delimiter / ACK / ACK Delimiter / EOF**
    附近。

------------------------------------------------------------------------

## STM32 FDCAN 配置

``` c
NominalPrescaler = 2;
NominalTimeSeg1 = 59;
NominalTimeSeg2 = 20;

DataPrescaler = 1;
DataTimeSeg1 = 27;
DataTimeSeg2 = 4;
```

FDCAN Kernel Clock：

-   160 MHz

计算结果：

### 仲裁段

-   1 Mbps
-   Sample Point = 75%

### 数据段

-   5 Mbps
-   Sample Point = 87.5%

波特率计算正确。

------------------------------------------------------------------------

## 收发器

收发器型号：

-   TCAN1642（支持 CAN FD）

因此收发器本身不是主要怀疑对象。

------------------------------------------------------------------------

## 建议检查项

### 1. 开启 TDC（Transmit Delay Compensation）

在 `HAL_FDCAN_Start()` 前配置：

``` c
HAL_FDCAN_ConfigTxDelayCompensation(&hfdcan1, 0, 7);
HAL_FDCAN_EnableTxDelayCompensation(&hfdcan1);
```

> 注意：TDCO=7
> 仅作为验证用起始值，最终应根据收发器传播延迟和数据段时序进行计算。

推荐位置：

``` c
MX_FDCAN1_Init();

HAL_FDCAN_ConfigTxDelayCompensation(...);
HAL_FDCAN_EnableTxDelayCompensation(...);

HAL_FDCAN_Start(&hfdcan1);
```

或者放在 `MX_FDCAN1_Init()` 的 `USER CODE BEGIN FDCAN1_Init 2` 区域。

------------------------------------------------------------------------

### 2. 读取协议状态（最重要）

``` c
FDCAN_ProtocolStatusTypeDef ps;

HAL_FDCAN_GetProtocolStatus(&hfdcan1, &ps);

printf("LEC=%d\r\n", ps.LastErrorCode);
printf("DLEC=%d\r\n", ps.DataLastErrorCode);
printf("ACT=%d\r\n", ps.Activity);
printf("BO=%d\r\n", ps.BusOff);
```

重点关注：

-   LastErrorCode (LEC)
-   DataLastErrorCode (DLEC)

它们可以直接判断：

-   ACK Error
-   Form Error
-   Bit Error
-   CRC Error
-   Stuff Error

------------------------------------------------------------------------

## 当前判断

目前怀疑顺序：

1.  未开启 TDC，导致高速数据段采样问题；
2.  帧尾（ACK Delimiter / EOF）附近发生 Bit/Form Error；
3.  与 JH11 的时序兼容性问题（Sample Point）；
4.  逻辑分析仪误判（可能性较低）。

最终建议：

优先读取 **LEC /
DLEC**，再根据结果继续分析，而不是仅依赖逻辑分析仪波形。



#STM32 #CAN #问题汇总 
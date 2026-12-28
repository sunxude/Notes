
## pc-app

- connect the DC power supply 48 Vdc
- connect usart
- load .PRM file parameter config for the motor
- set control input mode = pulses
- 示波器 tab


### 速度测试
速度为1rpm时：误差±0.1rpm
![[Pasted image 20260304111218.png]]

速度为5rpm时：误差±0.3rpm
速度为10rpm时：误差±0.3rpm（有时到9.5）

之后速度会把老式电源拉保护，没有测试
### 位置测试
一运行不管速度多少也会拉保护()
### 温度测试
电压30V 初始温度47℃  速度1rpm 开始时间11:10 结束时间11:44 温度52℃
电压30V 初始温度37℃  速度5rpm 开始时间16:54 结束时间17:24 温度56℃
电压30V 初始温度44℃  速度10rpm 开始时间17:47 结束时间18:20 温度75℃

## 示波器

怎么用? 触发捕捉

![[Pasted image 20260304222653.png|697]]

- [x] 给定值, 当前值, 误差
- 规划值 =?
![[Pasted image 20260304223308.png]]

![[Pasted image 20260304224029.png]]

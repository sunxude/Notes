<map version="1.0.1">
<node TEXT="AGV 控制系统架构">
<node TEXT="1. MCU 主流程" POSITION="right">
<node TEXT="启动初始化">
<node TEXT="初始化 I/O"/>
<node TEXT="初始化 DMA"/>
<node TEXT="初始化外设"/>
<node TEXT="初始化参数"/>
</node>
<node TEXT="配置定时器、串口"/>
<node TEXT="while(1) 主循环">
<node TEXT="运行速率（时间片）">
<node TEXT="10ms 任务"/>
<node TEXT="100ms 任务"/>
<node TEXT="500ms 任务"/>
<node TEXT="1000ms 任务"/>
</node>
<node TEXT="Buzzer 检测"/>
<node TEXT="数据更新"/>
<node TEXT="Con_ETH 检测"/>
<node TEXT="外部按键"/>
<node TEXT="判断（状态机）"/>
<node TEXT="中断服务">
<node TEXT="base-loop() 基循环"/>
<node TEXT="复位 I/O 检测"/>
<node TEXT="监控器更新"/>
<node TEXT="模式判断：R/C 或 OS"/>
<node TEXT="DCBA_INIT"/>
<node TEXT="中断 INT"/>
<node TEXT="RC_INT（遥控器中断）"/>
<node TEXT="BASETINT（基础定时中断）"/>
<node TEXT="OS_INT（操作系统中断）"/>
<node TEXT="DEBUG_INT（调试中断）"/>
</node>
</node>
</node>
<node TEXT="2. 运动计算" POSITION="right">
<node TEXT="AKM 模式（阿克曼）">
<node TEXT="输入：RC 获取 Vx, omega"/>
<node TEXT="计算后轴转弯半径 lor">
<node TEXT="公式：lor = car_long / omega"/>
<node TEXT="注：omega 为角速度 (rad/s)"/>
</node>
<node TEXT="获取转向角度 Angle">
<node TEXT="Angle = atan( car_long / ((lor + car_width)/2) )"/>
</node>
<node TEXT="前轴中心速度 Speed_front">
<node TEXT="Speed_front = Vf_angle * sqrt( lor^2 / (car_width/2) )"/>
</node>
<node TEXT="左右轮速分配（差速）">
<node TEXT="Speed_herr = (Vf / R) * (R ± W/2)"/>
<node TEXT="即：V_left = Vx * (1 + W/(2R))"/>
<node TEXT="V_right = Vx * (1 - W/(2R))"/>
</node>
</node>
<node TEXT="TRAN 模式">
<node TEXT="获取 R/C 数值"/>
<node TEXT="得 Vr（线速度）, omega（角速度）"/>
<node TEXT="Vr 转换为电机 RPM"/>
<node TEXT="omega 转为 RAD（弧度值）"/>
</node>
<node TEXT="Spin 模式">
<node TEXT="获取 R/C 数值"/>
<node TEXT="得 Vr 角速度（原地旋转）"/>
<node TEXT="Vr 速度换算为电机 RPM"/>
</node>
</node>
</node>
</map>
（Universal Asynchronous Receiver/Transmitter，通用异步收发器）

```mermaid
flowchart LR
    A["控制逻辑"]
    B["RX引脚"]
    C["波特率发生器"]
    D["发送数据寄存器 TDR"]
    E["接收移位寄存器"]
    F["发送移位寄存器"]
    G["接收数据寄存器 RDR"]
    H["TX引脚"]

    A --> G
    A --> D
    B --> E
    C --> E
    C --> F
    E --> G
    D --> F
    F --> H
```
**主要组件**：

1. **发送器**：
- TDR（Transmit Data Register）：发送数据寄存器
-  发送移位寄存器：将并行数据转换为串行数据
- TX引脚：串行数据输出
    
2. **接收器**：
-  RX引脚：串行数据输入
-  接收移位寄存器：将串行数据转换为并行数据
-  RDR（Receive Data Register）：接收数据寄存器
    
3. **波特率发生器**：
-  根据系统时钟和配置生成波特率时钟
- 支持分数波特率，提高精度
    
4. **控制逻辑**
-  状态标志管理
-  中断控制
-  [[DMA]]控制
### UART vs USART

| 特性   | UART    | USART     |
| ---- | ------- | --------- |
| 全称   | 通用异步收发器 | 通用同步异步收发器 |
| 同步模式 | 不支持     | 支持        |
| 时钟线  | 无       | 有（同步模式）   |
| 硬件流控 | 部分支持    | 支持        |
| 应用场景 | 简单通信    | 复杂通信      |
#### 环形缓冲区设计


``` C
/**
 * @brief  环形缓冲区结构体
 */
typedef struct {
    uint8_t *buffer;      // 缓冲区指针
    uint32_t size;        // 缓冲区大小
    volatile uint32_t head;  // 写指针（生产者）
    volatile uint32_t tail;  // 读指针（消费者）
} RingBuffer_t;

/**
 * @brief  初始化环形缓冲区
 * @param  rb: 环形缓冲区指针
 * @param  buffer: 缓冲区数组
 * @param  size: 缓冲区大小
 * @retval 无
 */
void RingBuffer_Init(RingBuffer_t *rb, uint8_t *buffer, uint32_t size) {
    rb->buffer = buffer;
    rb->size = size;
    rb->head = 0;
    rb->tail = 0;
}

/**
 * @brief  向环形缓冲区写入一个字节
 * @param  rb: 环形缓冲区指针
 * @param  data: 要写入的数据
 * @retval 0=成功，1=缓冲区满
 */
uint8_t RingBuffer_Write(RingBuffer_t *rb, uint8_t data) {
    uint32_t next_head = (rb->head + 1) % rb->size;

    // 检查缓冲区是否满
    if (next_head == rb->tail) {
        return 1;  // 缓冲区满
    }

    // 写入数据
    rb->buffer[rb->head] = data;
    rb->head = next_head;

    return 0;  // 成功
}

/**
 * @brief  从环形缓冲区读取一个字节
 * @param  rb: 环形缓冲区指针
 * @param  data: 读取数据的指针
 * @retval 0=成功，1=缓冲区空
 */
uint8_t RingBuffer_Read(RingBuffer_t *rb, uint8_t *data) {
    // 检查缓冲区是否空
    if (rb->head == rb->tail) {
        return 1;  // 缓冲区空
    }

    // 读取数据
    *data = rb->buffer[rb->tail];
    rb->tail = (rb->tail + 1) % rb->size;

    return 0;  // 成功
}

/**
 * @brief  获取环形缓冲区中的数据量
 * @param  rb: 环形缓冲区指针
 * @retval 数据量
 */
uint32_t RingBuffer_Available(RingBuffer_t *rb) {
    if (rb->head >= rb->tail) {
        return rb->head - rb->tail;
    } else {
        return rb->size - rb->tail + rb->head;
    }
}

/**
 * @brief  清空环形缓冲区
 * @param  rb: 环形缓冲区指针
 * @retval 无
 */
void RingBuffer_Clear(RingBuffer_t *rb) {
    rb->head = 0;
    rb->tail = 0;
}
```

#### printf重定向
```c
#define PUTCHAR_PROTOTYPE int fputc(int ch,FILE *f)
    
PUTCHAR_PROTOTYPE
{
    if(HAL_UART_Transmit(huar_stdio, (uint8_t*)&ch,1,1000) == HAL_OK){
    return ch;
    }else{
    return -1;
    }
}

#define GETCHAR_PROTOTYPE int fgetc(FILE *f)

GETCHAR_PROTOTYPE
{
    uint8_t ch = 0;
    
    if(HAL_UART_Receive(huar_stdio,&ch,1,0xFFFF) == HAL_OK){
    return ch;
    }else{
    return -1;
    }
}
```

#### **IDLE中断原理**
```
IDLE中断在检测到RX线路空闲时触发（一个字节时间内无数据）

时序：
数据1 | 数据2 | 数据3 | 空闲(1字节时间) -> IDLE中断

优点：
- 自动检测数据帧结束
- 适合不定长数据包
- 不需要特殊的结束符

应用场景：
- Modbus协议
- 自定义协议
- 透传模式
```

### 常见问题

### Q1: 串口无输出，发送函数卡死？
**可能原因**： 1. 时钟未使能 2. GPIO配置错误 3. 波特率配置错误 4. TX引脚未配置为复用功能
### Q2: 接收数据乱码？
**可能原因**： 1. 波特率不匹配 2. 数据位/停止位/校验位配置不一致 3. 时钟频率配置错误 4. 硬件连接问题
### Q3: 接收数据丢失？
**可能原因**： 1. 缓冲区溢出 2. 中断优先级过低 3. 中断服务函数执行时间过长 4. 未及时读取数据


### 思考题
1. 为什么UART是异步通信？如何保证收发双方的时钟同步？
    
2. 环形缓冲区为什么要浪费一个字节的空间？有没有不浪费空间的实现方法？
    
3. DMA传输相比中断传输有什么优势？在什么情况下不适合使用DMA？
    
4. 如何设计一个可靠的串口通信协议？需要考虑哪些因素？
    
5. 在RTOS环境下，如何保证UART驱动的线程安全？



#UART #STM32 #通信
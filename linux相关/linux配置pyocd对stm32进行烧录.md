### 一、安装pyocd
```shell
pip3 install --user pyocd
```

### 二、检测是否安装成功

```shell
pyocd --version
```

如果看到“command not found”==执行以下==

```shell
vim ~/.bashrc
```
在bashrc==最后一行==输入
```shell
export PATH="$HOME/.local/bin:$PATH"
```
退出后
```shell
source ~/.bashrc
```
### 四、下载g474包
```shell
pyocd pack install stm32g4
```
### 五、检测是否识别DAP
```shell
pyocd list
```
如果出现下面输出，则成功！！！
```

  #   Probe/Board             Unique ID    Target
---------------------------------------------------
  0   Horco Horco CMSIS-DAP   7428541432   n/a

```
### 六、直接烧录固件
```shell
pyocd load -t STM32G474VETx your_firmware.hex
```
或者擦除固件
```shell
pyocd erase --chip --target STM32G474VETx
```

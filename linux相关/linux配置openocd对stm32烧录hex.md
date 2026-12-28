> [! warning] 此操作适配X64架构且ubuntu版本为22.04

> [! warning] 如果出现错误请翻看下面的错误手册，解决不了找孙旭

#### 一、安装openocd
进入到home
```
cd ~
```
创建文件夹并进入openocd
```shell
mkdir openocd firware_version
cd openocd
```
从xtellar-robot-notes拉取压缩包到openocd文件夹，
> [! danger] 注意拉取之后名字可能会改变 要改回xpack-openocd-0.12.0-7-linux-x64.tar.gz

并将压缩包在当前位置解压
```shell
tar -zxvf xpack-openocd-0.12.0-7-linux-x64.tar.gz

sudo apt install libtool-bin
sudo apt-get install -y libhidapi-dev libusb++-dev
```
修改bashrc
```shell
echo 'export PATH="$HOME/openocd/xpack-openocd-0.12.0-7/bin:$PATH"' >> ~/.bashrc
```
刷新
```shell
source ~/.bashrc
```
确认支持DAP
```shell
cd ~/openocd/xpack-openocd-0.12.0-7
bin/openocd -f interface/cmsis-dap.cfg -c "transport select swd" -f target/stm32g4x.cfg -c "init; exit"
```
如果支持的话会出现下列结果
```shell
xPack Open On-Chip Debugger 0.12.0+dev-02228-ge5888bda3-dirty (2025-10-04-22:42)
Licensed under GNU GPL v2
For bug reports, read
        http://openocd.org/doc/doxygen/bugs.html
DEPRECATED! use 'cmsis-dap backend', not 'cmsis_dap_backend'
DEPRECATED! use 'cmsis-dap vid_pid', not 'cmsis_dap_vid_pid'
Info : CMSIS-DAP: SWD supported
Info : CMSIS-DAP: JTAG supported
Info : CMSIS-DAP: Atomic commands supported
Info : CMSIS-DAP: UART via USB COM port supported
Info : CMSIS-DAP: FW Version = 2.1.0
Info : CMSIS-DAP: Interface Initialised (SWD)
Info : SWCLK/TCK = 1 SWDIO/TMS = 1 TDI = 1 TDO = 0 nTRST = 0 nRESET = 1
Info : CMSIS-DAP: Interface ready
Info : clock speed 2000 kHz
Info : SWD DPIDR 0x2ba01477
Info : [stm32g4x.cpu] Cortex-M4 r0p1 processor detected
Info : [stm32g4x.cpu] target has 6 breakpoints, 4 watchpoints
Info : [stm32g4x.cpu] Examination succeed
Info : [stm32g4x.cpu] starting gdb server on 3333
Info : Listening on port 3333 for gdb connections
```

#### 二、创建文件
在firware_version文件中创建文件

> [! warning] 根据自己的需要修改芯片


```shell
cd ~/firware_version
echo 'source [find interface/cmsis-dap.cfg]; source [find target/stm32g4x.cfg]; adapter speed 1000000' > openocd.cfg
```

 进入文件夹烧录固件
> [! warning] 根据自己的需要修改芯片型号以及固件，固件放到firware_version

```shell
cd firware_version

openocd -f interface/cmsis-dap.cfg -c "transport select swd" -f target/stm32g4x.cfg -c "program vector_base.hex verify reset exit"

```
-  或者创建sh脚本
```shell
touch download.sh
```
并放入命令
```
	~/openocd/xpack-openocd-0.12.0-7/bin/openocd \
    -s ~/openocd/xpack-openocd-0.12.0-7/openocd/scripts \
    -f interface/cmsis-dap.cfg \
    -c "transport select swd" \
    -f target/stm32f1x.cfg \
    -c "program GD32130C_START.hex verify reset exit"
```

### 三、错误手册
> [! warning] 以下是可能出现的错误

如果下载程序的时候出现以下报错
```shell
xPack Open On-Chip Debugger 0.12.0+dev-02228-ge5888bda3-dirty (2025-10-04-22:42)
Licensed under GNU GPL v2
For bug reports, read
        http://openocd.org/doc/doxygen/bugs.html
Error: unable to open CMSIS-DAP device 0xef1a:0x74e5
Error: unable to find a matching CMSIS-DAP device
** OpenOCD init failed **
shutdown command invoked
embedded:startup.tcl:1893: Error:
Traceback (most recent call last):
  File "embedded:startup.tcl", line 1928, in program
    program_error {** OpenOCD init failed **} 1
  File "embedded:startup.tcl", line 1893, in program_error
    shutdown error

```
则输入
```shell
echo 'SUBSYSTEM=="usb", ATTRS{idVendor}=="ef1a", ATTRS{idProduct}=="74e5", MODE="0666", GROUP="plugdev"' | sudo tee /etc/udev/rules.d/99-cmsisdap.rules
sudo udevadm control --reload-rules
sudo udevadm trigger
```
或者输入
```shell
sudo vim /etc/udev/rules.d/99-openocd.rules
```
进去之后
```
# CMSIS-DAP compatible adapters
ATTRS{idVendor}=="*", ATTRS{idProduct}=="*", MODE="0666"
```
退出在命令行输入
```shell
sudo udevadm control --reload-rules && sudo udevadm trigger
```

如果出现
```shell
(base) xc@xc-003:~/openocd/xpack-openocd-0.12.0-7$ sudo /bin/openocd -f interface/cmsis-dap.cfg -c "transport select swd" -f target/stm32g4x.cfg -c "init; exit"
Open On-Chip Debugger 0.11.0
Licensed under GNU GPL v2
For bug reports, read
	http://openocd.org/doc/doxygen/bugs.html
swd
Info : CMSIS-DAP: FW Version = 2.1.0
Error: CMSIS-DAP: SWD not supported
```
则需要删除旧版的openocd
```
sudo apt remove -y openocd
```
再次进行查询
```shell
openocd --version
```

如果在进行==确认支持DAP==操作时出现
```

zy@zy-virtual-machine:~/openocd/xpack-openocd-0.12.0-7$ bin/openocd -f interface/cmsis-dap.cfg -c "transport select swd" -f target/stm32g4x.cfg -c "init; exit"
xPack Open On-Chip Debugger 0.12.0+dev-02228-ge5888bda3-dirty (2025-10-04-22:42)
Licensed under GNU GPL v2
For bug reports, read
        http://openocd.org/doc/doxygen/bugs.html
Error: unable to open CMSIS-DAP device 0xef1a:0x74e5
Error: unable to find a matching CMSIS-DAP device

```
请使用命令
```bash
sudo bin/openocd -f interface/cmsis-dap.cfg -c "transport select swd" -f target/stm32g4x.cfg -c "init; exit"
```

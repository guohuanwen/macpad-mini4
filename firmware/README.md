# MacPad Mini4 · ZMK + ZMK Studio 固件

适配 **MacPad Mini4 EVT0.4**（4 键、单按压旋钮、普通版 Seeed Studio XIAO nRF52840）的 **ZMK v0.3.0** 固件配置，支持通过 [ZMK Studio](https://zmk.studio/) 实时修改键位并持久化保存。

## 动态改键（ZMK Studio）

1. 用支持数据传输的 USB-C 线连接键盘。
2. 用 Chrome / Edge 打开 [ZMK Studio](https://zmk.studio/)，或安装其 [macOS / 桌面客户端](https://zmk.studio/download)。
3. 选择 USB 连接并选中 `MacPad Mini4`。
4. 同时按下 **K1（左上）+ K4（右下）** 解锁 Studio（两键需在 50 ms 内按下），或切到 Maintenance 层按 K3。
5. 在界面中修改各层的 4 个按键或旋钮按压键，点击保存写入内部 Flash。

> **说明**：
> - 断开 Studio 连接后键盘会自动重新锁定，下次改键需重新解锁。
> - Studio 保存的键位不会在重新刷固件时自动覆盖；如需恢复固件默认键位，请在 Studio 中使用 **Restore Stock Settings**。
> - 旋钮的**旋转动作**目前仍在 `boards/shields/macpad_mini4/macpad_mini4.keymap` 的 `sensor-bindings` 中配置，修改旋转映射或新增自定义宏需重新编译固件。

## 默认键位

| 层 | K1（左上） | K2（右上） | K3（左下） | K4（右下） | 旋钮短按 |
| --- | --- | --- | --- | --- | --- |
| **Mac Edit**（Layer 0） | 锁屏（`Ctrl+Cmd+Q`） | `Backspace` | `Ctrl+Shift+L` | `Enter` | 切到 `Media` |
| **Media**（Layer 1） | 上一首 | 下一首 | 播放 / 暂停 | 静音 | 切到 `Maintenance` |
| **Maintenance**（Layer 2） | 重启键盘 | 进入 Bootloader 刷机 | 解锁 Studio | 返回 Layer 0 | 切到 `Mac Edit` |

所有层的旋钮旋转默认调节系统音量（`C_VOL_UP` / `C_VOL_DN`）。Maintenance 层右上角按键可直接重启到 `XIAO-SENSE` Bootloader，日常升级固件无需拆壳按主控 `RESET`。

## 引脚映射

| 部件 | XIAO 丝印 | nRF52840 GPIO |
| --- | --- | --- |
| K1（左上）/ K2（右上）/ K3（左下）/ K4（右下） | `D1` / `D0` / `D3` / `D2` | `P0.03` / `P0.02` / `P0.29` / `P0.28` |
| 编码器 A / B | `D8` / `D9` | `P1.13` / `P1.14` |
| 编码器按压 | `D10` | `P1.15` |

- 所有触点另一端接 `GND`，使用内部上拉、低电平触发。
- 编码器按 24 脉冲/圈、每格 4 个跳变配置（`steps = 96`，`triggers-per-rotation = 24`）。
- ZMK 使用内部 Flash 的 `settings` 分区保存配置，外部 QSPI 保持关闭。

## 编译方式

### 方式一：GitHub Actions 云端自动构建（推荐）

Fork 本仓库后直接编辑 `firmware/boards/shields/macpad_mini4/macpad_mini4.keymap` 并推送到 `main` 分支（或在 **Actions → Build ZMK Firmware** 中手动触发），等待构建完成后即可在 Artifacts 中下载 `MacPad-Mini4-ZMK-Studio.uf2`。

### 方式二：本地复现构建

依赖：Python 3.10+、Zephyr SDK 0.17.4（`arm-zephyr-eabi`），Python 工具固定版本见 `requirements-build.txt`，ZMK / Zephyr 模块提交固定在 `west.yml`。

在一个**路径不含空格**的目录中执行：

```sh
python3 -m venv .venv
. .venv/bin/activate
pip install -r /path/to/MacPad-Mini4/firmware/requirements-build.txt

mkdir -p zmk-ws/config
cp /path/to/MacPad-Mini4/firmware/west.yml zmk-ws/config/west.yml
cd zmk-ws
west init -l config
west update --narrow --fetch-opt=--depth=1
pip install -r zephyr/scripts/requirements-base.txt

sh /path/to/MacPad-Mini4/firmware/build.sh "$PWD/zmk" /path/to/zephyr-sdk-0.17.4 "$PWD/build-mini4"
```

构建完成后输出 `build-mini4/MacPad-Mini4-ZMK-Studio.uf2`。

> 本配置开启了 Newlib（`CONFIG_NEWLIB_LIBC=y`），用于规避 Zephyr 3.5 与 SDK 0.17.4 之间的 Picolibc hook ABI 差异；请勿随意替换为未验证的 CMake / Setuptools / protobuf 版本。

## 刷入固件

1. 通过 Maintenance 层的 Bootloader 键，或快速双击 XIAO 主控上的 `RESET` 按钮，电脑上会出现名为 `XIAO-SENSE` 的磁盘。
2. 将 `MacPad-Mini4-ZMK-Studio.uf2` 复制到 `XIAO-SENSE` 根目录，拷贝完成后主控会自动重启生效（macOS 弹出“磁盘未正常推出”提示属正常现象）。
3. 若是从旧蓝牙固件切换过来，请在主机蓝牙设置中先“忘记此设备”再重新配对。

官方参考：[ZMK Studio](https://zmk.dev/docs/features/studio) · [物理布局](https://zmk.dev/docs/hardware-integration/physical-layouts) · [持久化设置](https://zmk.dev/docs/config/settings)

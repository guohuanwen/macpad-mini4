# MacPad Mini4

一款基于 **Seeed Studio XIAO nRF52840** 的开源 **4 键 + 按压旋钮** 无线/有线双模小键盘：无需定制 PCB、全 3D 打印外壳（EVT0.4 包围支承结构），固件采用 **ZMK v0.3.0 + ZMK Studio**，支持浏览器直连免编译改键。

![MacPad Mini4 结构总览](docs/images/overview.jpg)

## 核心特性

- **紧凑尺寸**：整壳 `76 × 56 × 18 mm`，左侧 2×2 MX 机械轴，右侧带按压旋转编码器。
- **免打板手焊**：4 键与编码器全部直接接 GPIO + 内部上拉共地，不需要定制 PCB、矩阵二极管或热插拔轴座。
- **USB / BLE 双模**：支持 USB-C 有线直连与低功耗蓝牙无线使用；可选装单节带保护锂聚合物电池与前侧独立电源拨动开关。
- **ZMK Studio 实时改键**：连接 USB 后打开 [ZMK Studio](https://zmk.studio/) 即可修改 4 键与旋钮按压功能并持久化保存到内部 Flash，无需重新编译固件。
- **开源参数化外壳**：提供 OpenSCAD 参数源文件与 9 个已摆正打印方向的 STL（含 5 个主体件与 4 个局部试配片），支持 GitHub Actions 自动编译固件。

## 默认键位（ZMK Studio）

| 层 | K1（左上） | K2（右上） | K3（左下） | K4（右下） | 旋钮短按 | 旋钮旋转 |
| --- | --- | --- | --- | --- | --- | --- |
| **Mac Edit**（Layer 0） | 锁屏（`Ctrl+Cmd+Q`） | `Backspace` | `Ctrl+Shift+L` | `Enter` | 切到 `Media` | 音量 +/- |
| **Media**（Layer 1） | 上一首 | 下一首 | 播放 / 暂停 | 静音 | 切到 `Maintenance` | 音量 +/- |
| **Maintenance**（Layer 2） | 重启键盘 | 进入 Bootloader 刷机 | 解锁 Studio | 返回 Layer 0 | 切到 `Mac Edit` | 音量 +/- |

- **解锁 ZMK Studio**：USB 连接电脑后，同时按下 **K1（左上）+ K4（右下）**（50 ms 内），或切到 Maintenance 层按 K3。
- **旋钮逻辑**：按下即按 `Mac Edit → Media → Maintenance → Mac Edit` 循环切层，无长按复用；旋转行为在 `firmware/boards/shields/macpad_mini4/macpad_mini4.keymap` 中定义。

## 引脚定义（Seeed XIAO nRF52840 普通版）

| 部件 | XIAO 丝印 | nRF52840 GPIO | 接法 |
| --- | --- | --- | --- |
| K1（左上） | `D1` | `P0.03` | 另一脚接 `GND` |
| K2（右上） | `D0` | `P0.02` | 另一脚接 `GND` |
| K3（左下） | `D3` | `P0.29` | 另一脚接 `GND` |
| K4（右下） | `D2` | `P0.28` | 另一脚接 `GND` |
| 编码器 A / B | `D8` / `D9` | `P1.13` / `P1.14` | 公共端 `C` 接 `GND` |
| 编码器按压 | `D10` | `P1.15` | 另一脚接 `GND` |
| 电池（可选） | `BAT+` / `BAT-` | 背面焊盘 | `BAT+` 经前侧 SPDT 开关接入，`BAT-` 直连 |

> 所有按键和编码器开关触点均为低电平触发（内部上拉）。详细接线、绝缘与电池注意事项见 [接线与装配指南](docs/wiring-and-assembly.md)。

## 复刻路线

1. **采购物料**：阅读 [物料与采购清单](docs/bom.md)（结构化表格见 [docs/bom.csv](docs/bom.csv)），确认核心料号 `102010448`、`PEC11R-4215F-S0024`、`JS102011SAQN`。
2. **3D 打印与试配**：先打 `hardware/stl/fit-coupons/` 中的试配片检验孔位与来料公差，再打印 `hardware/stl/parts/` 主体件，参数见 [3D 打印与结构指南](docs/printing.md)。
3. **焊接与装配**：按 [接线与装配指南](docs/wiring-and-assembly.md) 裸板先刷固件验证，再依次装轴、编码器、主控压板、开关压板、走线与合壳。
4. **刷入固件**：在 GitHub Releases 下载预编译的 `MacPad-Mini4-ZMK-Studio.uf2`（或通过 Actions / 本地脚本自编译，见 [固件说明](firmware/README.md)），快速双击 XIAO `RESET` 进入 `XIAO-SENSE` U 盘后拖入即可。
5. **动态改键**：打开 [ZMK Studio](https://zmk.studio/) → USB 连接 `MacPad Mini4` → 同按 `K1 + K4` 解锁 → 修改并保存键位。

## 仓库目录结构

```text
MacPad-Mini4/
├── README.md
├── LICENSE
├── .github/workflows/build.yml        # GitHub Actions 自动构建 ZMK UF2
├── docs/
│   ├── bom.md & bom.csv               # 物料清单、料号与采购避坑指南
│   ├── printing.md                    # 3D 打印参数、试配与底板无支撑清膜指南
│   ├── wiring-and-assembly.md         # 接线、固定与装配顺序
│   ├── wiring.csv                     # 接线点对点清单
│   └── images/                        # 结构总览、爆炸图与电池空间示意图
├── hardware/
│   ├── cad/                           # Mini4.scad, dimensions.scad, design.json, export_stl.py
│   ├── stl/
│   │   ├── parts/                     # 5 个主体打印件 STL
│   │   └── fit-coupons/               # 4 个局部试配片 STL
│   └── drawings/                      # 接线图、1:1 布局、电池隔片与脚垫定位 SVG
└── firmware/
    ├── README.md                      # ZMK Studio 使用与编译复现说明
    ├── build.sh                       # 本地复现构建脚本
    ├── west.yml                       # 固定版本的 ZMK / Zephyr 清单
    ├── requirements-build.txt
    ├── zephyr/module.yml
    └── boards/shields/macpad_mini4/   # Shield overlay / keymap / layout / conf
```

## 安全与项目状态说明

- **电池安全**：若加装锂聚合物电池，必须选用**带过充/过放/短路保护板**的单节 3.7 V（4.20 V 满充）成品电池包，成品最大外包络需 `≤ 30 × 40 × 4 mm`；只能接 XIAO 背面 `BAT+` / `BAT-` 焊盘，严禁接 `3V3` 或 `5V`，并务必垫装 0.5 mm 绝缘 PET 隔片，切勿挤压电芯。仅 USB 使用时可完全不装电池。
- **来料核对**：不同批次 3D 打印耗材收缩率、键帽裙边、螺钉牙型与电子来料存在公差，请先用 `hardware/stl/fit-coupons/` 中的试配片确认配合后再打印整壳。

## 开源协议与致谢

- 本项目源码、CAD 参数模型与文档采用 [MIT License](LICENSE) 开源。
- 固件基于 [ZMK Firmware](https://zmk.dev/)（MIT）与 [Zephyr RTOS](https://zephyrproject.org/)（Apache-2.0）。
- 主控外形装配参考了 [Seeed Studio XIAO nRF52840 官方 3D 模型](https://wiki.seeedstudio.com/XIAO_BLE/)（本仓库不包含第三方原始 STEP 文件，如需二次建模请从官方 Wiki 下载）。

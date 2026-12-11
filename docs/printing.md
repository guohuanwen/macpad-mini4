# 3D 打印与机械结构指南（EVT0.4）

Mini4 外壳外尺寸 `76 × 56 × 18 mm`，包含 5 个主体打印件和 4 个局部试配片。所有 STL 均已按打印方向摆正，可直接导入切片软件。

![内部压板装配预览](images/internal-assembled.jpg)

## 1. 先打试配片

不同打印机、喷嘴与耗材收缩率有差异，**请先用相同 PETG 耗材打印试配片**（位于 `hardware/stl/fit-coupons/`），配合对应压板检验来料公差后再打印整块上盖：

- `Mini4-controller-fit.stl` + `Mini4-controller-retainer.stl`：检验 XIAO 主控围框、Type-C 前窗与 4 颗 `2.0×8` 螺钉。
- `Mini4-switch-fit.stl` + `Mini4-switch-retainer.stl`：检验 `JS102011SAQN` 拨动开关、拨杆前窗、焊脚槽与 2 颗 `2.0×8` 螺钉。
- `Mini4-coupon.stl`：检验 MX 轴卡扣、M7 编码器孔与 M2 导孔。
- `Mini4-shaft-coupon.stl`：检验 Ø6 D 轴三档松紧（`-0.1 / 0 / +0.1 mm`）。

## 2. 推荐切片参数

| 零件 | 文件 | 摆放方向（STL 已摆正） | 推荐参数 |
| --- | --- | --- | --- |
| **底盖** | `hardware/stl/parts/Mini4-base.stl` | 平底贴热床、电池仓朝上 | **0.4 mm 喷嘴，层高 0.20 mm，首层 0.20 mm，关闭支撑**，PETG，≥3 道壁，上下各 5 层，20% 填充 |
| **上盖** | `hardware/stl/parts/Mini4-top.stl` | 外表面贴热床、内部安装座朝上 | 0.4 mm 喷嘴，0.16–0.20 mm 层高，PETG，≥4 道壁，上下各 5 层（检查前窗短桥接与围框悬挑） |
| **主控压板** | `hardware/stl/parts/Mini4-controller-retainer.stl` | PCB 接触面朝平台 | 0.16–0.20 mm 层高，PETG，可设局部实心 |
| **开关压板** | `hardware/stl/parts/Mini4-switch-retainer.stl` | **平整外侧朝平台，背部挡齿朝上** | 0.16–0.20 mm 层高，PETG，可设局部实心 |
| **旋钮** | `hardware/stl/parts/Mini4-knob.stl` | 顶面朝下 / 按模型默认朝向 | 0.16 mm 层高，PETG，≥3 道壁 |

## 3. 底盖无支撑打印与清膜说明

底盖针对免支撑打印做了如下优化：
- 底部外缘 0.6×0.6 mm 45° 倒角，定位唇为连续斜坡，合盖柱与隔片托点带锥形根部。
- 四个 Ø4.4 mm 螺钉沉孔在 `Z = 1.2–1.4 mm` 处内置 **0.2 mm 可刺穿桥接膜**，因此在 **0.20 mm 层高、关闭支撑** 时无需在沉孔内生成支撑（不建议使用 0.16 mm 层高打印底盖）。
- **打印后处理**：冷却后从底面四个沉孔轻轻捅开薄膜，必要时用 Ø2.3 mm 手持钻头轻旋清孔并清屑，再装电池与合盖。
- 四个 `7 × 5 × 1.5 mm` 硅胶脚垫直接平贴底面（可参考 [1:1 定位模板](../hardware/drawings/Mini4-feet-template.svg)），与螺钉孔分离，拆修无需撕脚垫。

## 4. 包围支承关键结构

| 零件安装座 | 结构要点 |
| --- | --- |
| **XIAO 主控围框** | 与上盖一体打印；背面朝内侧（压板侧），USB-C 与正面元件朝上盖内面。压板保留两排 2.60×16.80 mm 竖直出线窗口与背面 `BAT` 焊盘窗口，四角贴含胶总厚 `0.25 mm` 绝缘软垫，4 颗 `2.0×8` 螺钉锁到柱端限高（全部在板外，不钻 PCB）。 |
| **电源开关安装座** | 与上盖一体打印；拆下压板后背部开放，开关先从内侧放入再向前推使拨杆穿出前窗；装上压板时三条 1.60 mm 开口槽越过水平焊脚，四段背部挡齿承接向内推力，2 颗 `2.0×8` 螺钉锁固。 |

| 主控爆炸图 | 开关爆炸图 |
| --- | --- |
| ![主控压板爆炸图](images/pcb-exploded.jpg) | ![开关压板爆炸图](images/switch-exploded.jpg) |

![打开压板内部结构](images/internal-open.jpg)

![电池仓与隔片空间](images/battery-clearance.png)

## 5. 参数修改与重新导出 STL

模型参数定义在 `hardware/cad/design.json`，主模型为 `hardware/cad/Mini4.scad`（需使用支持 **Manifold** 后端的 OpenSCAD）：

```sh
# 仅根据 design.json 更新 dimensions.scad
python3 hardware/cad/export_stl.py --dimensions-only

# 重新导出全部 9 个 STL（主体件 + 试配片）
python3 hardware/cad/export_stl.py --openscad /path/to/openscad
```

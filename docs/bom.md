# MacPad Mini4 EVT0.4：物料与采购清单

适用：左侧 2×2 MX 按键、右侧按压旋钮，Type-C 和拨动开关朝前（远离手），普通版 Seeed Studio XIAO nRF52840，手焊免定制 PCB。

**按下面的“建议购买量”采购一台样机，已包含少量备件。** 型号固定的核心器件请按完整料号采购；键帽、电池及非标小五金须先向卖家确认尺寸。完整表格版见 [bom.csv](bom.csv)。

## 1. 电子件与键帽

| 物料 | 装机用量 | 建议购买量 | 下单规格与搜索词 | 渠道 / 参考资料 |
| --- | --- | --- | --- | --- |
| 主控 | 1 块 | **1 块** | **Seeed Studio XIAO nRF52840，SKU `102010448`**；普通版（非 Sense / 非 Plus），未焊排针。搜索 `XIAO nRF52840 102010448 普通版` | [Seeed 官方商品](https://www.seeedstudio.com/Seeed-XIAO-BLE-nRF52840-p-5201.html) |
| 机械轴 | 4 颗 | **6 颗** | 首选 **CHERRY MX2A RED（`MX2A-L1NN`）**；3 针面板卡扣固定、4 mm 总行程、线性红轴（兼容同规格 3 针 MX 轴）。搜索 `CHERRY MX2A-L1NN 3针 红轴` | [CHERRY 官方规格](https://www.cherry.de/en-us/product/mx2a-red) |
| 米白键帽 | 3 颗 | **4 颗** | **1U、MX 十字口、空白、DSA 类矮款、同一高度**；外裙边须 `≤ 18 × 18 mm`，模型壳高参考 7.8 mm。搜索 `DSA 1U 空白 米白 单颗 MX` | 键帽散买渠道（先索取尺寸图或单颗试配） |
| 陶土橙键帽 | 1 颗 | **2 颗** | 与米白键帽**同系列、同高度**，其余规格相同。搜索 `DSA 1U 空白 陶土橙 单颗 MX` | 避免用不同高度的键帽凑色 |
| 旋转编码器 | 1 颗 | **2 颗** | **Bourns `PEC11R-4215F-S0024`**；带按压、24 格 / 24 脉冲、Ø6 D 轴、轴长 15 mm、螺纹套筒长 5 mm、M7×0.75 | [DigiKey](https://www.digikey.com/en/products/detail/bourns-inc/PEC11R-4215F-S0024/4499665) · [原厂手册](https://www.bourns.com/docs/product-datasheets/pec11r.pdf) |
| 编码器螺母与垫片 | 1 套 | **随编码器附带** | 原厂每颗随附一套，收货核对；螺母对边名义 10 mm，垫片外径名义 12 mm | 缺失时再补买；不用旧版打印垫圈 |
| 前侧拨动开关 | 1 颗 | **3 颗** | **C&K / Littelfuse `JS102011SAQN`**；SPDT、侧拨、SMD 水平焊脚、2 mm 行程。搜索 `JS102011SAQN C221660` | [立创商城 C221660](https://item.szlcsc.com/222090.html) · [LCSC](https://www.lcsc.com/product-detail/Slide-Switches_C-K_C221660.html) |
| USB-C 数据线 | 1 根 | **1 根（可复用）** | 设备端 USB-C，支持 USB 2.0 数据传输，优先细小直头，0.5–1 m | 仅充电线无法刷机或做 USB 键盘使用 |

> **编码器装联提示**：Bourns 原厂手册不建议直接长时间手工焊接；采购裸料时可优先询问供应商是否提供合规预焊引线，或严格控制焊接温度与时间。未经结构复核请勿替换为泛称“EC11”或 KY-040 模块。

## 2. 螺钉、脚垫与接线辅料

| 物料 | 装机用量 | 建议购买量 | 可复制搜索词 / 验收规格 |
| --- | --- | --- | --- |
| 合盖螺钉 | 4 颗 | **10 颗** | `2.0×14 十字盘头 塑料用自攻螺钉`；公称外径 2.0 mm、**头下长 14 mm**、头径 `≤ 4.0 mm`、头厚约 1.3 mm |
| 压板螺钉 | 6 颗 | **10 颗** | `2.0×8 十字盘头 塑料用自攻螺钉`；**头下长 8 mm**；主控压板 4 颗 + 开关压板 2 颗 |
| 自粘硅胶脚垫 | 4 个 | **8 个 / 最小包** | `硅胶脚垫 7×5×1.5 自粘 圆角`；含胶总厚约 1.5 mm（可用同厚自粘硅胶片裁切），直接平贴底面 |
| 柔软多股绝缘线 | 约 1 m | **5 色合计 2 m** | `28AWG 多股 镀锡铜 细外径 软线`（28–30 AWG，外径约 0.8–1.0 mm）；勿买铜包铝或硬单芯线 |
| 薄壁热缩管 | 若干短段 | **内径 1.0 / 1.5 / 2.0 mm 各少量** | `薄壁 热缩管 2比1 1mm 1.5mm 2mm` |
| 主控支点绝缘贴 | 4 小片 | **10×10 mm 小料 1 片** | `PET 绝缘 背胶 总厚 0.25mm`；每片约 `1.0 × 1.1 mm`，含胶总厚 0.25 mm（勿用 0.5–1 mm 泡棉） |
| 聚酰亚胺胶带 | 少量 | **3–5 mm 宽 1 小卷** | `Kapton 聚酰亚胺胶带 5mm 薄款`（总厚约 0.05–0.08 mm），用于固定线束 |
| 细软绑线 | 3 处（可选） | **少量** | 外径 0.5–0.8 mm 绝缘软绑线，穿过 Ø2.2 mm 走线孔（也可用 Kapton 胶带替代） |

> **螺钉核对**：壳体导孔为 Ø1.7 mm，请先在试配片上试拧，确认是塑料自攻牙型且外径为 2.0 mm；请勿用普通 M2 机牙、沉头、外径 2.2 mm 或 16 mm 螺钉强行替代。本结构无需热熔铜螺母或排针插座。

## 3. 无线 BLE 使用（可选电池套件）

仅 USB 使用时可不装电池；需要脱离 USB 无线使用时增加以下物料：

| 物料 | 用量 / 建议购买量 | 明确要求 |
| --- | --- | --- |
| 受保护单节锂聚合物电池成品包 | **1 个** | 3.7 V 标称 / 4.20 V 满充，**自带过充/过放/短路保护板**与预焊引线，允许 `≥ 50 mA` 充电；**含保护板、包胶及出线根部的成品最大包络 `≤ 30 × 40 × 4 mm`**（40 mm 长边横放） |
| PET 电池绝缘隔片 | 用 1（裁 2 备用） | `42 × 32 × 0.5 mm`，四角 R1，电绝缘 PET 片；按 [Mini4-battery-insulator.svg](../hardware/drawings/Mini4-battery-insulator.svg) 100% 裁切，**严禁用导电碳纤维片代替** |
| 电池底部可移除双面胶垫 | 1 小片 | 含胶总厚 `0.5 mm`，小面积固定且不挤压电池 |
| 两芯电池对接连接器 | 可选 1 对 | 如不直焊电池引线，可按所购电池原配插头配对（先核对极性与安装空间） |

> 充电直接使用 XIAO 板载约 50 mA 充电电路，无需外接 TP4056。请务必向电池卖家索要**成品最大尺寸公差图**，切勿仅凭 `403040` 等裸电芯编号下单。

## 4. 3D 打印零件

具体摆放与参数见 [3D 打印与结构指南](printing.md)。**强烈建议先打印试配片验证公差后再打主体**：

| 零件 | 数量 | 建议颜色 | STL 文件 |
| --- | --- | --- | --- |
| 局部试配片（主控围框） | 先打 1 | 同壳体 | [Mini4-controller-fit.stl](../hardware/stl/fit-coupons/Mini4-controller-fit.stl) |
| 局部试配片（开关安装座） | 先打 1 | 同壳体 | [Mini4-switch-fit.stl](../hardware/stl/fit-coupons/Mini4-switch-fit.stl) |
| 面板孔 / 螺钉试配片 | 先打 1 | 同壳体 | [Mini4-coupon.stl](../hardware/stl/fit-coupons/Mini4-coupon.stl) |
| 旋钮 D 轴试配块 | 先打 1 | 同旋钮 | [Mini4-shaft-coupon.stl](../hardware/stl/fit-coupons/Mini4-shaft-coupon.stl) |
| 上盖（含一体安装座） | 1 | 暖灰 PETG | [Mini4-top.stl](../hardware/stl/parts/Mini4-top.stl) |
| 底盖（0.20 mm 免支撑含清膜） | 1 | 同款暖灰 PETG | [Mini4-base.stl](../hardware/stl/parts/Mini4-base.stl) |
| 旋钮 | 1 | 深灰绿 PETG | [Mini4-knob.stl](../hardware/stl/parts/Mini4-knob.stl) |
| 主控压板 | 1 | 暖灰 PETG | [Mini4-controller-retainer.stl](../hardware/stl/parts/Mini4-controller-retainer.stl) |
| 开关压板 | 1 | 暖灰 PETG | [Mini4-switch-retainer.stl](../hardware/stl/parts/Mini4-switch-retainer.stl) |

## 5. 常用工具

- 温控焊台（小刀头/小斜面头）、约 0.5 mm 细焊锡与电子助焊剂
- 万用表（核对开关公共端/档位、编码器引脚、电池极性与短路）
- 数显卡尺、PH0 / PH00 精密十字螺丝刀、10 mm 薄型扳手（用于 M7 编码器螺母）
- 镊子、斜口钳、剥线钳、Ø2.3 mm 手持钻头或清孔工具（用于清理底盖四处 0.2 mm 桥接膜）、美工刀/细锉

## 6. 本方案不需要购买的器件

- 定制 PCB、矩阵二极管、热插拔轴座、排针/杜邦线、独立 Type-C 小板、外置 TP4056。
- KY-040 编码器模块、无螺纹套筒或 20 mm 轴长/花轴 EC11。
- XIAO Sense / Plus 主控、光轴/磁轴/矮轴、OEM/SA 高键帽、普通 M2 机牙螺钉。

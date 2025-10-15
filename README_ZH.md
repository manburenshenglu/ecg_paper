# Flutter ECG 心电图可滚动绘图控件

一个基于 Flutter 的可滚动心电图控件（与iOS自带的Apple health中的心电图效果一致）。  
以临床标准 **25 mm/s** 与 **10 mm/mV** 绘制 ECG（心电信号）曲线，支持毫伏输入、自适应或固定量程、性能优化抽稀与 PNG 导出。

![preview](assets/screenshots/preview.png)

---

## ✨ 功能特点
- 🩺 **临床级样式**：标准 25 mm/s 走纸速度、10 mm/mV 增益  
- ⚙️ **高度可配置**：速度、增益、网格、颜色、笔宽均可定制  
- 🧠 **自动单位识别**：若检测到输入为 Volt（V），自动转为毫伏（mV）  
- 🚀 **性能优化**：内置 Min/Max 抽稀算法（Decimation），避免大数据卡顿  
- 📏 **固定/自适应量程**：`fixedYRangeMv` 可锁定 ±Y mV 量程  
- 📸 **PNG 导出**：内置示例展示如何保存当前 ECG 画面为图片  
- 🧩 **纯 Flutter 实现**：无平台依赖，跨 iOS / Android / Web / Desktop

---

## 🧰 快速开始

### 1. 添加依赖
```yaml
dependencies:
  ecg_paper: ^0.1.0
```

或本地引用开发版本：
```yaml
dependencies:
  ecg_paper:
    path: ../ecg_paper
```

### 2. 使用示例
```dart
import 'package:ecg_paper/ecg_paper.dart';

final fs = 512.0; // 采样率 Hz
final samplesMv = getEcgSamplesInMilliVolt(); // 你的 ECG 数据，单位 mV

EcgScrollableWidget(
  samples: samplesMv,
  sampleRateHz: fs,
  durationSeconds: 10, // 默认 30 秒
  style: const EcgStyle(height: 220),
  enableDecimation: true, // 默认开启
  autoDetectUnits: true,  // 默认开启
);
```

> 💡 如果你的原始数据单位是 Volt（V），无需手动转换，只要保持 `autoDetectUnits: true`（默认开启），控件会自动检测并转换。

---

## ⚙️ 参数说明

| 参数 | 类型 | 说明 |
|------|------|------|
| `samples` | List<double> | ECG 信号采样点（推荐单位：mV） |
| `sampleRateHz` | double | 采样率（Hz） |
| `durationSeconds` | double | 显示时长（默认 30 秒） |
| `style` | EcgStyle | 样式配置（见下方） |
| `autoDetectUnits` | bool | 自动检测 V/mV 单位（默认 true） |
| `enableDecimation` | bool | 启用抽稀优化（默认 true） |
| `maxPoints` | int? | 抽稀后最大点数（可选） |
| `scrollToEndOnBuild` | bool | 构建后自动滚动到右侧（默认 false） |

### EcgStyle 样式参数

| 属性 | 默认值 | 说明 |
|------|--------|------|
| `speedMmPerSec` | 25 | 走纸速度 (mm/s) |
| `gainMmPerMv` | 10 | 增益 (mm/mV) |
| `gridSmallMm` | 1 | 小格 1 mm |
| `gridBigStep` | 5 | 每 5 小格画一条大格 |
| `smallGridPx` | 6 | 每 1mm 映射像素数 |
| `height` | 180 | 控件高度 |
| `traceColor` | 红色 | ECG 曲线颜色 |
| `backgroundColor` | 白色 | 背景色 |
| `fixedYRangeMv` | null | 固定纵向量程 ±Y mV，null 为自动调整 |

---

## 🧩 示例应用

运行示例：
```bash
cd example
flutter create .
flutter run
```

界面中可：
- 切换“固定 ±2 mV”显示；
- 打开/关闭抽稀；
- 点击「Save PNG」保存当前 ECG 图像。

生成的图片保存在：
```
<应用文档目录>/ecg_<时间戳>.png
```

想制作 GIF，可以批量截图后执行：
```bash
ffmpeg -framerate 12 -i frame_%03d.png -vf "palettegen" palette.png
ffmpeg -framerate 12 -i frame_%03d.png -i palette.png -lavfi "paletteuse" ecg.gif
```

---

## 💡 使用建议
- 对于长时间或高采样率数据，建议启用 `enableDecimation` 以提升绘制性能；
- 若要对比不同病人波形，可固定纵向范围（`fixedYRangeMv: 2.0`）；
- 若想更平滑，可在数据层做线性插值或重采样。

---

## 📦 仓库信息
- **GitHub**：[https://github.com/manburenshenglu/ecg_paper](https://github.com/manburenshenglu/ecg_paper)  
- **Issues**：[https://github.com/manburenshenglu/ecg_paper/issues](https://github.com/manburenshenglu/ecg_paper/issues)

---

## 🧑‍💻 作者与版权
**作者**：[@manburenshenglu](https://github.com/manburenshenglu)  
**许可证**：MIT License  
**版权声明**：© 2025 manburenshenglu — 允许自由使用、修改与分发，但需保留原始版权信息。

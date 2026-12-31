# 唐总（唐沐 / 影智 XBOT）视频与封面统一制作标准 Skill（v9.1 · Cover System v5.0）

本仓库托管 **`tangmu-video-cover-standard` v9.1** 完整 Agent Skill（同步归档于 [`versions/v9.1/`](./versions/v9.1/)），基于唐总全部 3 份官方 Keynote 母本（共 185 页）与多轮实片（洛可可、水立方、云谷中心营收、CES 2027 预热、北京质量协会双料大奖）持续迭代定稿。

### v9.1 核心特性
- **Cover System v5.0（水立方电影级光影标杆）**：工艺 A 真实参考锁脸 AI 忠实光影改绘融合 / 工艺 B 精密群像与扫描证书一体化等宽卡框 × 精确垂直安全区 `Y=670..1600` × 全角标点纯代码超粗双行大字 × 跨期零复用台账。
- **封面放进视频首帧绝不压缩画质**：`scripts/encode_master_cbr16m.py` 升级为从无损 PNG 直接编码全 I 帧近无损头片（VideoToolbox `-q:v 98 -g 1` / `libx264 -crf 6 -g 1`），再通过 `ffmpeg -c copy` 无损拼至 16Mbps CBR BT.709 正片头部。
- **审片强制画面示意图（严禁纯文字）**：确认分幕表和封面创意时必须直接交付全幕 1080×1920 实渲染总览拼图 + 无字底图 & 9:16 / 3:4 双版封面实图。
- **全片 42 套 Keynote 引擎 × PIP 激光居中 × 证书扫描级平铺**：人脸坐标网格实测 + 圆窗 `zoom ≥ 1.45` + 4× 十字线 QA + 全屏挂图置顶（`Y=236..724` 零遮脸）+ 证书无畸变平铺 + 零二维码/往年年份标/微慢速防循环 + SRT 绝对时间戳逐项驱动与 `0.22s` 无黑闪叠化。

## 核心文件导览

| 文件 | 用途 |
| :--- | :--- |
| [`SKILL.md`](./SKILL.md) | 标准 Agent Skill 主入口（**v9.1 最新生产推荐**，与 [`versions/v9.1/`](./versions/v9.1/) 同源） |
| [`versions/README.md`](./versions/README.md) | **全版本演进库（v5.0 → v9.1）** 独立快照与对比目录 |
| [`references/cover_production_standard.md`](./references/cover_production_standard.md) | **Cover System v5.0 双比例封面规范**（含工艺 A/B、安全区坐标与首帧零压缩铁律） |
| [`references/episode_asset_ledger.md`](./references/episode_asset_ledger.md) | **跨期版式与封面人像/产品防复用台账**（已同步云谷/CES/质量协会奖项） |
| [`references/golden_modeB_benchmark.jpg`](./references/golden_modeB_benchmark.jpg) & [`anti_pattern_redlines.jpg`](./references/anti_pattern_redlines.jpg) | 动手前必看：正例视觉标杆图 & 反面红线避坑图 |
| [`references/keynote_card_catalog_v6.md`](./references/keynote_card_catalog_v6.md) | **42 套版式深度目录（L01–L42）**、185 页 Keynote 溯源与跨期防重样编排公式 |
| [`references/motion_choreography_v6.md`](./references/motion_choreography_v6.md) | 组件级逐帧动效、骨架预亮、PIP 居中、证书平铺与五联质检门禁 |
| [`scripts/keynote_cards_v6_library.swift`](./scripts/keynote_cards_v6_library.swift) | **100% 纯代码 CoreGraphics 42 版式动态引擎**（通配 Mode A 竖屏与 Mode B 16:9 演讲） |
| [`scripts/renderer_modeB_reference.swift`](./scripts/renderer_modeB_reference.swift) | Mode B 演讲中窗可直接编译 Swift 主模板（可插拔活动 KV 上下窗） |
| [`scripts/mix_audio_v8_template.py`](./scripts/mix_audio_v8_template.py) | RNNoise 降噪 + 双幕递进 BGM + 精确 SFX 混音模板（`-1.0 dBTP` 零削波） |
| [`scripts/encode_master_cbr16m.py`](./scripts/encode_master_cbr16m.py) | **VideoToolbox 16Mbps CBR 超清母版 + 全 I 帧零压缩封面首帧 `-c copy` 封装脚本** |

---

## v7.0–v9.1 新增 12 套版式双画幅总览（L31–L42）

![新增 12 套 16:9 横版/演讲中窗总览](./references/keynote_v7_new12_16x9_preview.jpg)

![新增 12 套 9:16 竖屏黄金视觉中心总览](./references/keynote_v7_new12_9x16_preview.jpg)

---

## 基础 30 套版式双画幅总览（L01–L30）

![Mode A 9:16 30 套版式总览](./references/keynote_v6_modeA_9x16_preview.jpg)

![Mode B 16:9 25 套卡片总览](./references/keynote_v6_catalog_preview.jpg)

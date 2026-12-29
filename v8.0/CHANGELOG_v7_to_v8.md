# Tang Mu Video & Cover Standard — 版本变更对比（v7.0 → v8.0）

> **仓库结构说明**：本仓库根目录完整保留 **v7.0** 历史快照（未做任何覆盖）；本目录 `v8.0/` 为经《洛可可 3 / 洛可可 4》多轮实片打磨升级后的 **v8.0** 完整独立版本，方便直接对比任意文件（例如对比 `SKILL.md` vs `v8.0/SKILL.md`、`references/*` vs `v8.0/references/*`、`scripts/*` vs `v8.0/scripts/*`）。

---

## 核心升级一览（6 大实战模块）

| 模块 | v7.0 旧标准痛点 | v8.0 新标准铁律 | 主要变更文件 |
| :--- | :--- | :--- | :--- |
| **1. 动效与口播 1:1 绝对同步** | 多列/多行/多柱卡片共用单一线性 `p = clamp01(lt / 固定时长)`，导致动效抢跑于口播、演完后死图静置；`reveal` 裁切半个汉字 | 引入独立进度数组 `itemP / barP / rowP / colP / eqLP / eqRP` 直接绑定 SRT 绝对时间戳 `beat(t, at: 关键词秒数)`；SFX 时间表 1:1 绑定；全骨架 `28%–32%` 预亮，彻底杜绝“半字裁切” | `SKILL.md`、`references/motion_choreography_v6.md`、`scripts/keynote_cards_v6_library.swift` |
| **2. 切幕零黑闪 & Mode B 特写呼吸幕** | 旧 `sceneEnvelope` 在切幕交界先淡出到透明再淡入，引发黑帧跳闪/频闪；Mode B 切回人物沿用全景大屏叠字，易与现场 PPT 撞车且人物偏小 | 全面改为 `0.20–0.22s` 真实重叠交叉叠化（`renderWithDissolve`），前幕 100% 不透明、后幕直接叠入；Mode B 原片按 `1920×1080` 原生抽帧，切回人物使用 `1.6×–1.7×` 清晰中近景特写（裁掉杂乱旧大屏与边缘道具） | `SKILL.md`、`references/motion_choreography_v6.md`、`references/video_design_tokens.md` |
| **3. 正反案例分材红线 & 高实拍视频占比** | 反面案例（如酒店送餐红海内卷）误用影智自家 X1；视频占比偏低、文字卡扎堆；偷懒拿静图替代已有视频；素材边缘带字幕/水印残字；同段多品类切换不够精准 | **正面案例/优势用自家 XBOT（C3/X1），行业问题/内卷/反面案例一律用友商或通用行业素材**；动态视频幕占比 **≥ 35%–45%**；9:16 竖屏优质素材走 16:9 左右双分屏；边缘残字（如 `Cup Continuous Brewing Test`、`科普知识`）强制硬裁并实看确认；多品类（成品→拉花→印花）逐词精准切换防剧透防错帧 | `SKILL.md`、`references/motion_choreography_v6.md`、`references/video_design_tokens.md` |
| **4. 卡片防空区、防爆框、防编造数据** | 固定高度卡片（`L23`）仅填 1 条要点致底部大空区；`L24b` 长词爆框；`L29b` 强凑 4 柱编造口播未提数据；`L31` 写死固定英文/中文底栏 | `L23` 每列须填满 3 条要点；`L24b` 胶囊字号自动适配防爆框；`L29b` 支持 2/3/4 柱自适应且严禁编造数据；`L31` 参数化底栏解除写死 | `SKILL.md`、`references/motion_choreography_v6.md`、`scripts/keynote_cards_v6_library.swift` |
| **5. VideoToolbox CBR 16Mbps 稳态母版** | macOS 剪映内置 FFmpeg 无 `libx264`，默认 `h264_videotoolbox -b:v 16000k` 走 VBR 会在暗黑卡片幕掉码至 5–6 Mbps 发糊，且与 `outro_v63.mp4` 参数不对齐 | 强制启用 `-constant_bit_rate 1 -b:v 16000k -profile:v high -level 4.0 -video_track_timescale 15360` + BT.709，全片实测锁死 **15.8+ Mbps**，并与片尾及 3 帧封面头 100% 同流实现 `-c copy` 无损拼接 | `SKILL.md`、`references/video_design_tokens.md`、`scripts/encode_master_cbr16m.py` |
| **6. 封面系统 v4.2（像素级真拍合成优先）** | AI 重绘易导致唐总五官漂移、头肩比僵硬、产品/咖啡杯变形；背景反复套用同心圆与廉价泡泡 | 优先采用桌面素材库真实高分辨棚拍照 + Apple Vision 精准抠图（`matte_tangmu.swift`）+ 官方透明产品 PNG / 黑底高清群像直接像素级合成（`build_covers_v42.py`），**100% 零漂移零变形**；禁用重复同心圆与泡泡，统一采用纯代码 Keynote 曜石暗底 + 斜向几何玻璃面 + 极光/火焰光带 | `SKILL.md`、`references/cover_production_standard.md`、`scripts/matte_tangmu.swift`、`scripts/build_covers_v42.py` |

---

## 新增可复用脚本（位于 `v8.0/scripts/`）

1. `v8.0/scripts/matte_tangmu.swift`：Apple Vision 高精度人像抠图工具（专用于唐总真实棚拍照无损抠像）。
2. `v8.0/scripts/build_covers_v42.py`：Cover System v4.2 像素级合成器（Keynote 斜向几何光面 + 极光/火焰光带 + 官方透明产品图倒影 + `AlimamaShuHeiTi-Bold` 光学居中双行大字 + 9:16 & 3:4 像素一致导出）。
3. `v8.0/scripts/encode_master_cbr16m.py`：VideoToolbox CBR 16Mbps 稳态母版编码与 `-c copy` 无损拼接（含 `ffprobe ≥ 12 Mbps & bt709` 自动门禁）。
4. `v8.0/scripts/keynote_cards_v6_library.swift`：已同步升级支持 SRT 逐项进度数组、`L24b` 自适应字号、`L29b` 2/3/4 柱自适应、`L31` 参数化底栏与半字裁切修复。

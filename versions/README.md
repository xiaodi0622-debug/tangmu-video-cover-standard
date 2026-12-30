# 唐总视频与封面制作 Skill — 全版本演进库（v5.0 → v9.0）

欢迎来到 **唐沐（影智 XBOT）视频剪辑与封面标准 Skill 统一版本库**！  
本文件夹按时间顺序完整保留了从 `v5.0` 到最新 `v9.0` 的每一个独立版本，你可以直观查看每一代的优化路线，也可以按需指定任意 Agent 使用其中任意一版（**当前生产推荐：`v9.0`**）。

> **小科普（GitHub 结构说明）**：  
> - `tangmu-video-cover-standard` 是整个 **GitHub 仓库（Repository / 总项目）**；  
> - 当前所在的 `versions/` 是仓库里的 **统一版本文件夹（Folder）**，里面每一版（`v5.0` / `v6.0` / ... / `v9.0`）都是完整独立的子文件夹，互不覆盖，随时对比与回溯。

---

## 版本演进路线图与选型指南

| 版本 | 独立目录 | 核心定位 | 关键升级内容 | 适用场景 |
| :--- | :--- | :--- | :--- | :--- |
| **v5.0** | [`v5.0/`](./v5.0/) | 初代竖屏标准 | 建立 9:16 竖屏口播 9 套基础版式 + Cover v4.0 双比例封面体系 | 历史归档对照 |
| **v6.0** | [`v6.0/`](./v6.0/) | Keynote 引擎诞生 | 提取唐总 3 份 185 页官方 Keynote 母本，建立 Mode A 30 套 + Mode B 25 套 Swift CoreGraphics 纯代码引擎 | 历史归档对照 |
| **v6.1** | [`v6.1/`](./v6.1/) | 30fps 组件动效 | 新增 Motion Spec（逐帧组件级动效、严禁静态 PNG 淡入、口播呼吸幕节奏与 3fps 质检） | 历史归档对照 |
| **v6.2** | [`v6.2/`](./v6.2/) | 去重与锁脸加固 | 切幕 `0.0–0.4s` 骨架预亮防空黑、B-roll 零循环去重、Cover v4.1 严格无眼镜棚拍锁脸 | 历史归档对照 |
| **v6.3** | [`v6.3/`](./v6.3/) | 黄金中心与超清母版 | Mode A Option B 整体下移 `+135px` 黄金视觉中心、12–18 Mbps 超清母版 + `-c copy` 无损拼首帧 | 历史归档对照 |
| **v7.0** | [`v7.0/`](./v7.0/) | 42 版式全扩展 | 新增 `L31–L42` 共 42 套 Keynote 卡片、`L40` 暗黑玻璃顶栏修复、跨期版式防重样原则 | 稳定历史版（与仓库根目录同源） |
| **v8.0** | [`v8.0/`](./v8.0/) | 实片打磨精进版 | SRT 绝对时间戳逐项驱动、`0.22s` 无黑闪交叉叠化、正反案例分材红线、≥35% 动态视频高占比、VideoToolbox CBR 16Mbps 锁码、Cover v4.2 像素级真拍合成（零 AI 漂移变形、零同心圆/泡泡） | 经典精修版（与顶层 `v8.0/` 同源） |
| **v9.0** ⭐ | [`v9.0/`](./v9.0/) | **多 Agent 零翻车工程版（推荐）** | 专为 Manus / 多 Agent 协作打磨：① 内置 **正例视觉标杆图 + 反面红线避坑图**；② 提供可直接编译的 **Mode B Swift 主模板**（允许按活动现场 KV 定制上下窗，中窗强锁真 Keynote 引擎、严禁 PIL 极细体简笔画与 1px 灰框）；③ 内置 **双幕混音模板（`-1.0 dBTP` 零削波 + 现场掌声模式）**；④ 固化 **跨期版式与封面人像/产品防复用台账**；⑤ 新增 **两道强制停顿审图门禁** | **当前所有新视频与返工精修首选** |

---

## 如何指定任意 Agent 使用某一版本？

只需把对应版本的 GitHub 目录链接发给 Agent 即可，例如使用最新 **v9.0**：
- 入口规范：`https://github.com/xiaodi0622-debug/tangmu-video-cover-standard/blob/main/versions/v9.0/SKILL.md`
- 必看视觉标杆：`versions/v9.0/references/golden_modeB_benchmark.jpg` 与 `versions/v9.0/references/anti_pattern_redlines.jpg`
- 必查防复用台账：`versions/v9.0/references/episode_asset_ledger.md`
- 必用代码模板：`versions/v9.0/scripts/renderer_modeB_reference.swift`、`keynote_cards_v6_library.swift`、`mix_audio_v8_template.py`、`encode_master_cbr16m.py`、`build_covers_v42.py`

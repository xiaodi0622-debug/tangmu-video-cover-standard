# 唐总（唐沐 / 影智 XBOT）视频与封面统一制作标准 Skill（v6.3）

本仓库托管 **`tangmu-video-cover-standard` v6.3** 完整 Agent Skill，基于唐总全部 3 份官方 Keynote 母本（`产品分享1201.key` 86 页、`影智科技2026-12.key` 63 页、`洛可可大会内容1207.key` 36 页，共 185 页）提炼，**一套组件库同时通配 Mode A（9:16 竖屏口播全 30 套 · 方案 B 黄金视觉中心 `+135px` 全局下移）与 Mode B（16:9 演讲中窗 25 套卡片）**，并内置 **v6.3 超清母版编码规范（12–18 Mbps / BT.709 / 0.1s 封面 `-c copy` 无损拼接）**、**Motion Spec v6.3 组件级逐帧动效/骨架预亮防空黑/B-roll 零循环铁律** 与 Cover System v4.1 双比例封面规范。

## 核心文件导览

| 文件 | 用途 |
| :--- | :--- |
| [`tangmu_ai_migration_all_in_one.md`](./tangmu_ai_migration_all_in_one.md) | **推荐发给其他 AI 的单文件一键迁移包（v6.3）**（整合黄金视觉中心版式、超清母版编码、动效铁律与封面 SOP） |
| [`SKILL.md`](./SKILL.md) | 标准 Agent Skill 主入口（可直接安装至 Claude Code / Cursor / Antigravity / OpenClaw 等） |
| [`references/motion_choreography_v6.md`](./references/motion_choreography_v6.md) | **v6.3 组件级逐帧动效、防空黑、零循环与清晰度铁律**（5 层错峰入场、10 大版式动效配方、四联质检门禁） |
| [`references/video_design_tokens.md`](./references/video_design_tokens.md) | v6.3 超清母版编码参数、Option B 精确安全区坐标、五轨暗黑配色、字重反差与 30 套版式表 |
| [`references/keynote_card_catalog_v6.md`](./references/keynote_card_catalog_v6.md) | 185 页 Keynote 溯源、口播语义选型表与防重样编排公式 |
| [`references/cover_production_standard.md`](./references/cover_production_standard.md) | v4.1 双比例封面规范（9:16 首帧 + 3:4 上传零像素差） |
| [`scripts/keynote_cards_v6_library.swift`](./scripts/keynote_cards_v6_library.swift) | **100% 纯代码 CoreGraphics 动态引擎**（v6.3 Option B 黄金视觉中心 + Mode A 30 套 + Mode B 25 套） |
| [`scripts/renderer_v5_reference.swift`](./scripts/renderer_v5_reference.swift) | 9:16 多幕口播时间轴完整渲染范例 |
| [`scripts/build_final_covers.py`](./scripts/build_final_covers.py) | 光学居中特粗大字与 9:16 / 3:4 双版封面导出脚本 |

---

## Mode A · 9:16 竖屏口播全 30 套实屏总览（v6.3 Option B 黄金视觉中心 · L01–L30）

![Mode A 9:16 全 30 套版式总览 v6.3](./references/keynote_v6_modeA_9x16_preview.jpg)

## Mode B · 16:9 演讲中窗 / 横屏 25 套纯代码卡片总览

![Mode B 16:9 25 套纯代码卡片总览](./references/keynote_v6_catalog_preview.jpg)

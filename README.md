# 唐总（唐沐 / 影智 XBOT）视频与封面统一制作标准 Skill（v7.0 · 42 套全系版式）

本仓库托管 **`tangmu-video-cover-standard` v7.0** 完整 Agent Skill，基于唐总全部 3 份官方 Keynote 母本（`产品分享1201.key` 86 页、`影智科技2026-12.key` 63 页、`洛可可大会内容1207.key` 36 页，共 185 页）提炼，**全系升级至 42 套纯代码版式（`L01–L42`）**，一套组件库同时通配 **Mode A（9:16 竖屏口播 · 方案 B 黄金视觉中心 `+135px`）** 与 **Mode B（16:9 演讲中窗卡片）**，并内置 **跨期随机防重样选型原则**、**超清母版编码规范（12–18 Mbps / BT.709 / 0.1s 封面 `-c copy` 无损拼接）**、**组件级逐帧动效/防空黑/B-roll 零循环铁律** 与 Cover System v4.1 双比例封面规范。

## 核心文件导览

| 文件 | 用途 |
| :--- | :--- |
| [`tangmu_ai_migration_all_in_one.md`](./tangmu_ai_migration_all_in_one.md) | **推荐发给其他 AI 的单文件一键迁移包（v7.0 · 42 套版式）** |
| [`SKILL.md`](./SKILL.md) | 标准 Agent Skill 主入口（可直接安装至 Claude Code / Cursor / Antigravity / OpenClaw 等） |
| [`references/keynote_card_catalog_v6.md`](./references/keynote_card_catalog_v6.md) | **42 套版式深度目录（L01–L42）**、185 页 Keynote 溯源与跨期防重样编排公式 |
| [`references/video_design_tokens.md`](./references/video_design_tokens.md) | 超清母版编码参数、Option B 黄金安全区坐标、五轨暗黑配色与 42 套版式速查 |
| [`references/motion_choreography_v6.md`](./references/motion_choreography_v6.md) | 组件级逐帧动效、骨架预亮防空黑、B-roll 零循环与四联质检门禁 |
| [`references/cover_production_standard.md`](./references/cover_production_standard.md) | v4.1 双比例封面规范（9:16 首帧 + 3:4 上传零像素差） |
| [`scripts/keynote_cards_v6_library.swift`](./scripts/keynote_cards_v6_library.swift) | **100% 纯代码 CoreGraphics 42 版式动态引擎**（含 Mode A 与 Mode B 全套组件） |
| [`scripts/build_final_covers.py`](./scripts/build_final_covers.py) | 光学居中特粗大字与 9:16 / 3:4 双版封面导出脚本 |

---

## v7.0 新增 12 套版式双画幅总览（L31–L42）

![v7.0 新增 12 套 16:9 横版/演讲中窗总览](./references/keynote_v7_new12_16x9_preview.jpg)

![v7.0 新增 12 套 9:16 竖屏黄金视觉中心总览](./references/keynote_v7_new12_9x16_preview.jpg)

---

## 基础 30 套版式双画幅总览（L01–L30）

![Mode A 9:16 30 套版式总览](./references/keynote_v6_modeA_9x16_preview.jpg)

![Mode B 16:9 25 套卡片总览](./references/keynote_v6_catalog_preview.jpg)

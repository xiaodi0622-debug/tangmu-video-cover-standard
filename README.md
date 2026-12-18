# 唐总（唐沐 / 影智 XBOT）口播视频与封面制作标准（v5.0 / v4.0）

本仓库托管了唐总竖屏口播短视频剪辑版式（**v5.0 Keynote 原生多元体系**）与双比例封面规范（**v4.0 版式统一 × 构图灵动 × 实拍抽帧重绘**）的完整 AI 迁移包与可视化规范地图。

## 给其他 AI 的一键直读入口

- **单文件 AI 完整迁移规范（推荐直接喂给任意 AI）**：[tangmu_ai_migration_all_in_one.md](./tangmu_ai_migration_all_in_one.md)
- **标准 Skill 入口**：[SKILL.md](./SKILL.md)
- **视频版式与音频设计规范 v5.0**：[video_design_tokens.md](./video_design_tokens.md)
- **双比例封面制作标准 v4.0**：[cover_production_standard.md](./cover_production_standard.md)

## 可视化交互规范地图（通过 GitHub Pages 直接打开）

- **在线导航首页**：`index.html`
- **视频剪辑视觉规范地图 v5.0（16 套 Keynote 原生暗黑版式图谱）**：`tang_video_layout_map_v5.html`
- **封面双版规范地图 v4.0（9:16 + 3:4 像素对齐安全区 + 实拍抽帧重绘流程）**：`tang_cover_layout_map_v4.html`

## 参考工程脚本

- `renderer_v5_reference.swift` — Swift CoreGraphics 多线程并行渲染器（Keynote v5.0 16 套版式）
- `build_final_covers.py` — 双比例封面合成与像素级零差异断言脚本
- `person_matte.swift` — Apple Vision 高精度人像抠像蒙版

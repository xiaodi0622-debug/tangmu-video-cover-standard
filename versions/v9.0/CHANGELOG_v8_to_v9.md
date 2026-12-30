# 版本变更对比：v8.0 → v9.0（多 Agent 零翻车工程升级）

> **升级背景**：将 v8.0 话术交给其他 Agent（如 Manus）执行《阿宝姐 1》实片剪辑后，暴露出跨 Agent 协作的 5 类核心盲区（绕过 Swift 引擎自绘细体简笔画、无 Mode B 主模板、双分屏留灰黑边、切幕叠字撞车、封面复用上期人像与红 C3）。v9.0 针对性补齐了全部代码模板、视觉锚点与把关门禁，同时正式确立 **Mode B 上下窗支持按当场活动主视觉（KV）灵活定制**。

---

## 核心升级对照表（v8.0 vs v9.0）

| 维度 | v8.0 状态 | v9.0 新增与升级 | 对应文件 |
| :--- | :--- | :--- | :--- |
| **1. Mode B 真引擎主模板** | Skill 中只有纯函数库 `keynote_cards_v6_library.swift` 和旧版 Mode A 范例，缺少 Mode B 可直接编译的主入口，导致其他 Agent 偷懒用 PIL 细体手画卡片 | 新增已通过 `swiftc` 校验的 **`scripts/renderer_modeB_reference.swift`**，内置 `mbMountMW`（实底不透明防叠字+零 1px 灰框）、`mbRenderWithDissolve`、`mbDrawStageCloseup`（1.6× 特写）、`mbDrawDualVideoSplit`（满铺零黑边）与 `mbDrawEventStageChrome` | `scripts/renderer_modeB_reference.swift`、`SKILL.md` |
| **2. 活动 KV 上下窗灵活定制规则** | 未明确说明不同活动现场上下窗是否可换色，容易产生死板照搬或风格割裂 | 明确规定：**Mode B 上下窗允许随当场活动现场大屏/海报主视觉（KV）灵活定制色彩与图形**（如洛可可科技蓝、阿宝姐「重新上场」红紫黑），但**顶栏主标题严禁用极细体，须保持高字重粗体与中文全角标点**，中窗 16:9 卡片强锁官方 Swift Keynote 引擎 | `SKILL.md`、`references/video_design_tokens.md` |
| **3. 视觉标杆图 & 反面红线图** | 仅靠文字描述质感与避坑点，多模态 Agent 容易脑补走样 | 新增 2 张高清视觉锚点图：**`references/golden_modeB_benchmark.jpg`**（8 帧定稿黄金正例）与 **`references/anti_pattern_redlines.jpg`**（8 类中窗/封面翻车禁区图，明确将活动 KV 定制排除在禁区外），要求动手前必读 | `references/golden_modeB_benchmark.jpg`、`references/anti_pattern_redlines.jpg` |
| **4. 跨期封面/版式防复用台账** | 台账仅保存在本地 `scratch/luokeke_v7/HANDOFF.md` 且缺少封面人像/产品记录，外部 Agent 从 GitHub 查不到 | 在 Skill 与 GitHub 中直接内置 **`references/episode_asset_ledger.md`**，完整登记每期已用唐总棚拍照（`人像 2 / 5`）、已用核心主机（红 C3 / 咖啡群像）与 `L01–L42` 版式，并升级封面规范至 **Cover System v4.3**（4 种构图轮换、严禁万能贴红 C3） | `references/episode_asset_ledger.md`、`references/cover_production_standard.md` |
| **5. 双幕混音模板 & `-1.0 dBTP` 防削波** | 缺少可直接复用的标准化混音脚本，易出现 BGM 薄弱、缺 SFX、峰值碰 `0.0 dB` 削波 | 新增 **`scripts/mix_audio_v8_template.py`**，支持 `--live-applause` 现场掌声自然保留、双幕递进 BGM、1:1 SRT 精准 SFX 矩阵与 `-1.0 dBTP` 软拐点安全限幅 | `scripts/mix_audio_v8_template.py`、`references/video_design_tokens.md` |
| **6. 两道强制停顿审图门禁** | 仅在开剪前确认文字方案，视觉问题拖到全片编完才发现 | 升级为 **门禁 1（分幕表 + 封面创意方案）+ 门禁 2（30fps 编码前先交全幕 1080×1920 静态联系表 + 封面终稿对照正反图排雷）**，将 95% 返工提前拦截在编码前 | `SKILL.md` |

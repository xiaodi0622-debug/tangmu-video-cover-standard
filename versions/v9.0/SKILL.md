---
name: tangmu-video-cover-standard
description: >-
  唐沐（唐总 / 影智 XBOT 创始人&CEO）竖屏口播与演讲短视频剪辑版式（v9.0 多 Agent 零翻车工程体系：黄金视觉标杆+反面红线图 × Mode B 可插拔活动KV上下窗+强制 Swift 42 套 Keynote 引擎主模板 × SRT 绝对时间戳逐项驱动/0.22s 无黑闪防叠字交叉叠化/正反案例选材红线/≥35%满铺实拍视频/Mode B 1.6×特写 × 双幕混音 -1.0dBTP × VideoToolbox CBR 16Mbps 超清母版）与双比例封面（Cover System v4.3 跨期人像与产品零复用台账 × 像素级真实棚拍与官方产品图优先 × Keynote 几何光面）统一制作标准。
  当用户要求剪辑唐总口播/演讲视频、制作同款 Keynote 暗黑动态卡片/无框杂志排版/向量架构图/数据图表/字幕/音效/BGM、设计或生成唐总视频封面（9:16 首帧 + 3:4 平台上传），
  或将新原片套用唐总标准视觉体系成片时激活本 Skill。
---

# 唐总（唐沐 / 影智 XBOT）口播视频与封面统一制作标准（v9.0）

本 Skill 固化了基于唐总 **全部 3 份官方 Keynote 母本（共 185 页）** 与多轮实片打磨定稿的 **唐总短视频剪辑与动态卡片版式体系（v9.0）** 与 **双比例科技封面规范（Cover System v4.3）**，并专门配备了 **正反视觉标杆图、Mode B 可直接编译的 Swift 主模板、双幕混音模板与跨期防复用台账**，确保无论是本机 Agent 还是 Manus 等多 Agent 协作，都能零偏差复现顶级 Keynote 质感。

> **【动手前强制必看 3 份视觉与台账文件，跳过必翻车】**：
> 1. **正例视觉标杆图**：[references/golden_modeB_benchmark.jpg](./references/golden_modeB_benchmark.jpg)（看清真正的高字重 Keynote 卡片、满铺双分屏、1.6× 特写与差异化封面长什么样）
> 2. **反面红线避坑图**：[references/anti_pattern_redlines.jpg](./references/anti_pattern_redlines.jpg)（严禁出现的 8 类翻车样本：PIL 细体简笔画、1px 灰框、切幕叠字、SRT 滞后、双分屏灰黑边、切头路人/错扎引线、蚂蚁远景、复用封面）
> 3. **跨期防复用台账**：[references/episode_asset_ledger.md](./references/episode_asset_ledger.md)（查清前几期已用的唐总棚拍照、产品主体与版式编号，确保本期零重复）

---

## 核心铁律（每期必检，严禁违背）

### 视频与卡片铁律
1. **底栏 IP 胶囊固定文案**：`唐沐｜影智XBOT·创始人&CEO`（Mode A 口播主屏居中显示）。
2. **禁止元素与正反案例选材红线**：**绝对不放左上角 `影智 xbot` 水印/Logo**；**绝对不使用全屏纯白底舞台幕**（全片统一黑曜石暗底 `#000000`，仅允许在 `L11` 工业风非对称 Bento 中局部点缀 1 块冷白 `#F4F6FA` 小瓷砖）；**正反案例严格区分**：讲述影智自研产品、技术优势或正面案例时必须用影智自家产品（严禁混入友商素材），而讲述**行业痛点、价格战红海、安全风险或反面案例**时必须使用其他公司的行业素材（严禁用影智自家 X1/C3 演反面案例）；**严禁用 AI 生图生成带文字的 PPT 卡片或廉价霓虹波纹/肥皂泡底图**（所有信息卡片必须 100% 纯代码 CoreGraphics 渲染 + 真实摄影）。
3. **版式多元与防重样铁律（Keynote 全系 42 版式 × 五大家族轮换）**：
   - 严禁每期机械照搬同一套 Bento 或仅用 4–5 种卡片循环。必须参考全部 3 份唐总 Keynote 母本（`产品分享1201.key` 86 页、`影智科技2026-12.key` 63 页、`洛可可大会内容1207.key` 36 页），从 **`L01–L42` 五大家族 42 套标准版式（含跨期随机防重样轮换原则）**（详见 [keynote_card_catalog_v6.md](./references/keynote_card_catalog_v6.md) 与 [keynote_v6_catalog_preview.jpg](./references/keynote_v6_catalog_preview.jpg)）中按口播语义精准选型；
   - **相邻两幕严禁重复同一视觉家族**；
   - **无框极简杂志排版幕（`L18–L24`：`VS` 双栏、斜杠 `/` 多栏、3×2 胶囊阵、年代里程碑、左巨标 `▶` 跃迁、双层左粗标框架、天平图腾/大字拆解）单期占比须达 25%–35%**，打破“通篇方框卡”的视觉疲劳；
   - 同一版式单期最多出现 2 次，且第 2 次必须左右镜像翻转或切换列数/色彩配比；
   - **【v9.0 硬铁律】严禁绕过 Swift 引擎用 Python PIL 自己手画极细体简笔画卡片！** 凡在 macOS 环境执行，**必须**基于 [`scripts/renderer_modeB_reference.swift`](./scripts/renderer_modeB_reference.swift)（Mode B）或 `renderer_v5_reference.swift`（Mode A）直接 `swiftc -O` 链接 [`scripts/keynote_cards_v6_library.swift`](./scripts/keynote_cards_v6_library.swift) 渲染 16:9 / 9:16 官方 Keynote 卡片；16:9 中窗外围**严禁套 1px 灰色矩形边框**；
   - **【v9.0 活动主视觉适配】Mode B 上下窗允许按当场活动现场大屏/海报 KV 灵活定制色彩与图形元素**（例如洛可可论坛用科技蓝、阿宝姐「重新上场」演讲用红紫黑 KV），但**顶栏主标题必须使用高字重粗体 + 中文全角标点（如 `？` 而非 `?`），底栏胶囊保持精致对称工艺，绝不允许用极细体发虚文字**；
   - **双画幅统一适配**：直接复用 [`scripts/keynote_cards_v6_library.swift`](./scripts/keynote_cards_v6_library.swift) 中的 42 套纯代码 Keynote 卡片组件 + Mode A 全系 30 套竖屏原生/纵深增强引擎 + Mode B 主模板 [`scripts/renderer_modeB_reference.swift`](./scripts/renderer_modeB_reference.swift)。
4. **SRT 绝对时间戳逐项驱动、无黑闪防叠字交叉叠化与口播呼吸幕铁律（Motion Spec v9.0，详见 [motion_choreography_v6.md](./references/motion_choreography_v6.md)）**：
   - **严禁单一线性 `p` 导致动效抢跑或滞后切走**：必须通过 `itemP / barP / rowP / colP` 等独立进度数组**直接绑定 SRT 绝对时间戳 `mbBeat(t, at: 关键词秒数)`**，确保最后一条要点（如 `D 交付`、`Skill`）在切幕前**100% 完全点亮并留足 ≥ 0.8s 阅读时间**，且 SFX 时间表与画面 1:1 零误差同步；
   - **严禁黑帧跳闪，也严禁切幕大字撞车糊成一团**：采用 `mbRenderWithDissolve`（`0.22s` 重叠交叉叠化）并为切入幕保留不透明黑曜石底板（`solidBackdrop: true`），杜绝两幕巨字叠加撞车；
   - **骨架预亮防空黑 & 严禁“半字裁切”**：切幕 `0.00–0.40s` 内全部子模块先以 `28%–32%` 暗态完整骨架就位，**严禁使用 `reveal: max(0.25, ...)` 把未点亮的汉字竖切一半晾在屏幕上**，踩词后再完整点亮至 `100%`；
   - **口播呼吸幕与 Mode B 1.6× 中近景特写（拒绝蚂蚁远景）**：每 15–25 秒切回人物呼吸幕；超远景固定机位仅在开头/鼓掌瞬间短用 1.5–2.5s 建立大场氛围，其余切回人物**必须用 `mbDrawStageCloseup` 做 `1.6×–1.7×` 清晰中近景特写**（裁掉观众后脑勺与重复现场大屏，严禁在蚂蚁人远景观众头上硬盖黑框标签）；如唐总在现场有互动金句（如“早知道这么热情我就放个图上来”），必须顺势把对应高清产品/奖杯图帅气弹上大屏接住梗；
   - **图表防编造 & 卡片防空区/爆框**：柱图/对比图（`L29b`）严禁编造口播未提柱子（支持 2/3/4 柱自适应）；固定高柱卡（如 `L23`）每列须填满 3 条要点杜绝底部大空区；胶囊（`L24b`）必须字号自适应防爆框；组件库严禁写死固定业务结论底栏（如 `L31`）；
   - **字幕微动效、错别字校对与自适应字号**：每句切换加 `0.11s` 轻上浮淡入（`dy: +8px → 0`），13 字以上自动缩至 `38–40px`；渲染前必须人工校对错别字（如“堆的起来”→“堆得起来”）及中英文大小写统一（`Skill`）。
5. **“有视频不用静图”、高占比满铺动态 B-roll、正反分材与净裁门禁（v9.0）**：
   - **有视频不用静图 & 实拍视频高占比红线**：凡桌面素材库已有对应动态视频，**严禁偷懒贴静态 jpg**！全片含动态视频的幕占比须达 **≥ 35%–45%**；严禁选前景切进陌生人额头/杂乱背景的随手拍；
   - **竖屏素材 16:9 满铺双分屏（`mbDrawDualVideoSplit`，严禁灰黑边！）**：两路竖屏素材进入 16:9 左右双分屏时，**必须使用 `knDrawCover`（`aspect-fill`）完整铺满左右半屏，严禁留出任何灰色或黑色竖边（pillarbox）**；
   - **边缘残字净裁 & 逐词画面精准时序**：原片自带字幕/英文标/水印必须硬裁干净并实看确认；多品类连续切换须逐词精准对齐；
   - **B-roll 零循环去重铁律**：单幕视频有效时长必须 **≥ 该幕时长**（严禁开 `loop: true` 连播两遍）；相邻两幕严禁同机位雷同；
   - **双屏高度、浮标避让与引线精准扎点**：`L05` 双屏高度保持 `860–920px`；浮标 `200–220px` 停靠留白区；`L17` 引线锚点**只允许精准扎在硬件主体上，严禁乱扎在人物腰带/身体或空白红墙上**。
6. **黄金视觉中心构图与字幕规范（v6.3 Option B · `+135px` 全局下移铁律）**：
   - Mode A（`1080×1920`）所有信息展示元素整体下移至手机黄金视线中心（彻底避开 `Y = 0..210` 平台顶栏/刘海与 `Y ≥ 1665` 底部互动区）：**顶部安全起线 `Y ≥ 240`**、`sectionTag` `Y = 274`、顶栏胶囊 `Y = 338..400`、右上圆窗 PIP `Y = 296..482`、16:9 挂载主卡 `Y = 514..1198` + 底部托底锚块 `Y = 1144..1418`（原生竖屏 `L02/L04/L05/L07/L09` 主内容区同步起于 `Y = 514..524`，`L01` 顶胶囊 `Y = 274..402`）；
   - 主字幕保留重点词局部薄荷绿 `#39FFB0` 高亮；Mode A 纯口播幕 `yTop = 1412`、含前置浮卡 `yTop = 1456`、图文/卡片幕默认 `yTop = 1488`，底栏 IP 胶囊稳居 `Y = 1620`（`1589..1651`）；Mode B 演讲中窗下方 `yTop = 1322`，严禁与底栏或卡片冲突。
7. **超清母版编码与无损首帧拼接铁律（v8.0 Clarity Mastering Spec，根治 VideoToolbox 暗幕掉码发糊）**：
   - **高码率母版输出（严禁 4–7 Mbps 低码发糊）**：
     - 软编环境首选 **`libx264 -crf 15 -preset slow -profile:v high -level 4.2 -pix_fmt yuv420p -maxrate 20M -bufsize 40M`**；
     - **macOS 剪映内置 FFmpeg（无 `libx264`）必须使用 `h264_videotoolbox -b:v 16000k -constant_bit_rate 1 -profile:v high -level 4.0 -pix_fmt yuv420p -video_track_timescale 15360`**（严禁漏加 `-constant_bit_rate 1`，否则暗黑卡片幕会掉码至 5–6 Mbps！且 `-level 4.0 -video_track_timescale 15360` 与官方片尾 `outro_v63.mp4` 100% 同流对齐）；
     - 全程强制写入 **`-colorspace bt709 -color_primaries bt709 -color_trc bt709 -movflags +faststart`** 锁死色彩不发灰；
   - **中间帧零二次压缩损耗**：优先渲染引擎直接管道（`rawvideo` BGRA pipe）喂给 FFmpeg；若写磁盘序列帧必须用 **PNG** 或 **JPEG `quality ≥ 0.98`**（禁用 `q ≤ 0.93`）；
   - **0.1s 封面首帧必须 `-c copy` 无损拼接**：3 帧封面头片须按正片完全一致的编码/帧率/timebase/BT.709/44.1kHz 立体声参数生成后，通过 `ffmpeg -f concat -safe 0 -i list.txt -c copy -movflags +faststart` 零损耗拼接；
   - **素材清晰度门禁与锐化**：严禁将短边 `< 720px` 的微信压图/模糊截图拉满宽展示；缩放一律使用 `.high` / `lanczos`，偏软实拍素材可叠加克制锐化 `unsharp=3:3:0.35:3:3:0.0`。
8. **纯黑幕氛围层次**：非全屏实拍的常规图文卡片幕可叠加 `14%–22%` 低透明度暗底实景/产品纹理并柔和溶黑至 `#000000`；`L18–L24` 无框极简排版幕则保持纯粹黑曜石 `#000000` 以凸显字重反差与留白高级感。
9. **人物清晰与防重影防闪动**：口播双屏/特写窗口**不得对人脸加暗色蒙版（`scrim: .none`）**；复合卡片淡入必须使用统一透明度图层（`beginTransparencyLayer` / `knUnifiedAlpha`）+ 像素对齐（`rect.integral`）+ 禁用 `ctx.setShadow`，杜绝重影与底角闪动。
10. **音频四铁律（直接复用 `scripts/mix_audio_v8_template.py`）**：
    - 所有搭配的视频素材（B-roll）必须 **彻底静音（`-an`）**；
    - 原片人声经 **RNNoise 神经降噪（`arnndn=m=sh.rnnn`）** 降噪；现场演讲含观众鼓掌时开启 `--live-applause` 模式自然保留现场热烈掌声；
    - BGM 选用**双幕递进明快纯音乐**（前半段科技节拍 → 核心转折点切入后半段升华，音量清晰可闻，绝不带人声）+ 与画面触发 1:1 对齐的精修 SFX（`swipe / click / chime / tech_data / whoosh`）；
    - **安全限幅零削波**：输出母版峰值严格锁在 **`≤ -1.0 dBTP`**（严禁碰顶 `0.0 dB` 削波）。
11. **数据口径全片一致 & 官方片尾无缝拼接**：同一业务数据全片严格统一；每期成片末尾必须无缝拼接标准化官方片尾。

### 封面铁律（Cover System v4.3 · 跨期零复用 × 像素级真实素材合成优先 × Keynote 几何光面）
1. **跨期零复用 & 紧扣本期真正主角（先查 [episode_asset_ledger.md](./references/episode_asset_ledger.md)！）**：
   - **严禁复用近期用过的棚拍人像**（如 `唐总人像 (2)`、`唐总人像 (5)` 已用，新期必须从 `12.唐沐人物照、唐沐人脸参照/唐沐人像/` 挑选全新姿态）；
   - **严禁万能套用上期产品**（如本期核心拿奖的是 XBOT X1 / CMF 至尊金奖，严禁偷懒贴回红 C3）；
   - `scripts/build_covers_v42.py` 仅作抠图/大字排版底座，**严禁只改两行字直接套默认“左机器+右人像+斜线”交差**，须按主题做差异化构图与光影融合。
2. **像素级真实素材合成优先（严禁 AI 乱改人脸或变形产品）**：
   - **人物**：**首选直接调用素材库真实高分辨棚拍照**经 Apple Vision（`matte_tangmu.swift`）精准抠图合成，**100% 本人零漂移、自然 2.3× 宽肩头肩比、无眼镜**；**严禁直接从口播视频截戴眼镜张嘴糊帧硬抠**；
   - **产品与群像**：**首选直接像素级合成官方透明渲染图**或 Keynote 黑底高清原图无损提取排版，**严禁让 AI 重绘导致机身结构、铭文或杯体变形**，人物肩袖与产品/Logo 留足呼吸间距，底端穿黑衬衣时须在纽扣上方平滑溶黑避免白纽扣突兀截断。
3. **背景彻底去套路化（禁用重复同心圆 & 廉价泡泡）**：
   - **严禁**反复复用同心圆/雷达圈背景、廉价半透明圆球/肥皂泡或上一期专属道具；
   - 采用 **Keynote 暗黑几何光面体系**（极光轨 `#39FFB0 → #1189E6` / 火焰轨 `#F43E16 → #923490 → #1636F8` / 荣耀金轨）融合本期核心视觉符号，顶部 35% 与底部 14% 严格保持纯净黑曜石。
4. **顶部特粗双行大字 · 零小字 & 双比例像素一致**：
   - 标题置顶居中，仅保留 **2 行超粗大字**（`AlimamaShuHeiTi-Bold` 光学像素居中：第 1 行纯白、第 2 行极光薄荷蓝渐变 `#39FFB0→#119BF5`，全角标点与正片严格统一），**完全禁止英文眉标、副标题、小胶囊与底部签名**；
   - 以 `1080×1920`（9:16 首帧）为母版，核心元素严格落在 `Y = 240..1680` 内，直接裁切导出 `1080×1440`（3:4 平台上传），并断言零像素差异。

---

## 固定资产与工程路径

| 资产类别 | 绝对路径 |
| :--- | :--- |
| **v9.0 正例标杆图 & 反面红线图（动手前必看！）** | `references/golden_modeB_benchmark.jpg`、`references/anti_pattern_redlines.jpg` |
| **v9.0 跨期版式与封面防复用台账（动手前必查！）** | `references/episode_asset_ledger.md` |
| **v9.0 Mode B 主渲染模板 & 双幕混音模板（严禁 PIL 重画！）** | `scripts/renderer_modeB_reference.swift`、`scripts/mix_audio_v8_template.py` |
| **v9.0 纯代码 Keynote 42 套动态引擎（支持 SRT 逐项进度 `itemP/barP/rowP`）** | `/Users/a1/.agents/skills/tangmu-video-cover-standard/scripts/keynote_cards_v6_library.swift` |
| **v9.0 像素级封面合成底座 / Apple Vision 抠图 / 16Mbps CBR 无损封装脚本** | `scripts/build_covers_v42.py`、`scripts/matte_tangmu.swift`、`scripts/encode_master_cbr16m.py` |
| **v8.0 组件级逐帧动效、交叉叠化、正反分材与清晰度铁律（Motion Spec）** | `/Users/a1/.agents/skills/tangmu-video-cover-standard/references/motion_choreography_v6.md` |
| **v8.0 42 版式深度目录 & 双画幅可视化总览** | `/Users/a1/.agents/skills/tangmu-video-cover-standard/references/keynote_card_catalog_v6.md`、`keynote_v6_modeA_9x16_preview.jpg`、`keynote_v6_catalog_preview.jpg`、`keynote_v7_new12_16x9_preview.jpg` |
| v5.0 9:16 多幕口播渲染器范例 | `/Users/a1/.agents/skills/tangmu-video-cover-standard/scripts/renderer_v5_reference.swift` |
| 唐总 Keynote 视觉设计母本（全部 3 份） | `/Users/a1/Desktop/唐总/唐总-Keynote文件/产品分享1201.key`、`影智科技2026-12.key`、`洛可可大会内容1207.key` |
| 桌面共享素材库（核心高频子目录） | `/Users/a1/Desktop/视频剪辑素材库【定期更新中】`（`2.人形机器人通用...`、`3.具身智能行业:机器人行业:赛道`、`4.我们的产品.../C3渲染图/C3-图/`、`10.咖啡行业、咖啡市场`、`12.唐沐人物照、唐沐人脸参照/唐沐人像/`） |
| 官方片尾视频 | `/Users/a1/Desktop/视频剪辑素材库【定期更新中】/_通用资产/片尾/唐总片尾0710.mp4` |
| 基础模板、RNNoise 降噪模型与音频素材 | `/Users/a1/.gemini/antigravity/scratch/tangmu_video_template/assets/audio_v3/`、`common/SFX/` |
| 封面特粗字体 | `/Users/a1/Library/Fonts/AlimamaShuHeiTi-Bold.otf` |
| 剪映内置 FFmpeg（含 `arnndn` & VideoToolbox CBR） | `/Applications/VideoFusion-macOS.app/Contents/Resources/ffmpeg` |

---

## 端到端标准作业流程（SOP）

制作新一条唐总口播或演讲视频及封面时，按以下 5 步执行；详细设计参数与卡片 API 查阅 `references/` 与 `scripts/`：

### 阶段 1：口播解析、五大家族版式规划与素材严选
1. 确定视频画幅模式（**Mode A 9:16 竖屏口播** 或 **Mode B 16:9 演讲中窗**），提取/校验原片逐字稿与精确词/句级 SRT 时间戳，按内容逻辑划分 8–18 个高节奏幕（每 2–6 秒必有视觉变化，每 15–25 秒穿插口播呼吸幕）。
2. 对照 [keynote_card_catalog_v6.md](./references/keynote_card_catalog_v6.md) 的 **五大家族 42 套标准版式（`L01–L42`，含 v7.0 新增 12 套 `L31–L42`）** 为每幕规划版式，强制执行：**相邻幕不同家族、无框排版幕（`L18–L24`）占比 25%–35%、同版式单期 ≤ 2 次且变体、全片含动态实拍视频的幕占比 ≥ 35%–45%**。
3. 严选 B-roll 与实拍素材：严格执行**正反案例分材红线**（正面案例/优势用影智 XBOT C3/X1，行业痛点/红海内卷/反面案例用友商或通用行业素材）；优先使用动态视频（竖屏优质素材走双分屏）；制作联系表（Contact Sheet）实看确认画面稳定清晰、无甩镜模糊、**硬裁干净边缘字幕/频道水印**；视频抽帧强制 `-an` 静音。
4. 核对原片人物脸部中心坐标（`focusX`/`focusY`），Mode B 原片按原生 `1920×1080` 抽帧以便 `1.6×–1.7×` 清晰特写裁切。

### 阶段 2：【门禁 1 + 门禁 2】两道停顿把关、真 Swift 引擎渲染与混音（详见 [video_design_tokens.md](./references/video_design_tokens.md)）
1. **【强制门禁 1 · 开剪前文字确认】**：向用户提交「① 分幕表（逐幕 `L01–L42` 编号、SRT 触发秒数、B-roll 视频路径与正反属性、Mode B 上下窗是否按现场 KV 定制）+ ② 封面差异化创意方案（换哪张未用过的人像、紧扣本期的主角元素、构图与 2 行大字标题）」，获确认后再进入渲染；
2. **【强制调用真 Swift 引擎，严禁 PIL 手画】**：基于 [`scripts/renderer_modeB_reference.swift`](./scripts/renderer_modeB_reference.swift) 链接 [`scripts/keynote_cards_v6_library.swift`](./scripts/keynote_cards_v6_library.swift) 编写当期渲染程序，同步使用 [`scripts/mix_audio_v8_template.py`](./scripts/mix_audio_v8_template.py) 混音（峰值严格 ≤ `-1.0 dBTP`）；
3. **【强制门禁 2 · 30fps 编码前看图排雷】**：**在跑全片 30fps 编码前，必须先输出「全幕 1080×1920 静态联系表（1 张大图，每幕取要点全亮帧）+ 封面 9:16 & 3:4 成品图」发用户实看**，并逐项对照 `references/golden_modeB_benchmark.jpg` 与 `references/anti_pattern_redlines.jpg` 自检（零细体简笔画、零 1px 灰框、零双分屏灰黑边、零复用封面、零蚂蚁远景），确认零命中后再全帧渲染并通过 [`scripts/encode_master_cbr16m.py`](./scripts/encode_master_cbr16m.py) 输出 CBR 16Mbps 超清母版。

### 阶段 3：双比例封面制作（Cover System v4.2，详见 [cover_production_standard.md](./references/cover_production_standard.md)）
1. 提炼 **1 句强钩子 2 行短标题**（第 1 行 4–6 字，第 2 行 7–9 字，零小字），确定人物与核心产品的左右构图及 Keynote 色系斜向光面（严禁复用同心圆或廉价泡泡）。
2. **像素级真实素材合成优先**：从桌面素材库 `12.唐沐人物照、唐沐人脸参照/唐沐人像/` 选用真实无眼镜棚拍照并运行 [`scripts/matte_tangmu.swift`](./scripts/matte_tangmu.swift) 精准抠图，搭配官方透明产品 PNG（如 `C3-红色-朝左侧-深色背景.png`）或黑底 Keynote 高清原图（如咖啡群像），通过 [`scripts/build_covers_v42.py`](./scripts/build_covers_v42.py) 直接像素级合成（100% 杜绝 AI 人脸漂移与产品变形）。
3. **构图与边缘精检**：核验头肩比协调舒展、脸/颈/手肤色统一、人物肩袖与产品/Logo 呼吸间距充足、发丝与杯沿洁净无灰白毛边或截图白线。
4. **渲染超粗双行大字并导出双版**：`AlimamaShuHeiTi-Bold` 光学居中 + 极光渐变，同步导出像素级一致的 `*_封面_9x16_视频首帧.png` 与 `*_封面_3x4_平台上传.png`（`Y=240..1680`）。

### 阶段 4：无损合成可直接发布版成片（严禁二次重编码！）
- 先将 `*_封面_9x16_视频首帧.png` 编码为与正片 **完全同流参数**（同分辨率/30fps/High@L4.0/yuv420p/BT.709/`video_track_timescale 15360`/44.1kHz stereo AAC 192k 静音轨）的 3 帧（`0.1s`）独立头片，再用 **`ffmpeg -f concat -safe 0 -i list.txt -c copy -movflags +faststart`** 零损耗前置拼接到正片头部，输出 `*_终版_含封面首帧.mp4`（同时保留无首帧原版），**严禁把整条正片重新转码一遍导致发糊**。

### 阶段 5：强制交付前质检（必须逐项实看 + `ffprobe` 校验）
1. **视频静态 + 动态 + 同步 + 清晰度四联质检**：运行 `ffprobe` 核验成片码率与封装，并实看全幕联系表、核心卡片幕逐帧动效抽帧条与切幕过渡帧，确认：① **超清母版达标**：`ffprobe` 视频码率 **`≥ 12 Mbps`**（VideoToolbox CBR 16Mbps 实测 `15.5–16.0 Mbps`，`bt709` 完整），`含封面首帧.mp4` 与 `无首帧版.mp4` 码率基本一致；② **切幕零黑闪 & SRT 零误差同步**：幕间为平滑 `0.22s` 交叉叠化（绝无黑帧跳闪），多列/多行/多柱逐项踩词点亮（绝不抢跑或死图发呆），无“半字裁切”；③ **高实拍占比 & 正反分材合规**：动态视频幕占比 `≥ 35%–45%`，无“有视频用静图”，边缘无残字/水印，反面案例严禁出现自家 XBOT 产品，同段多品类逐词切换无穿帮；④ **构图与呼吸节奏**：Mode A 稳居 `Y = 240..1655` 黄金中心，Mode B 切回人物清晰 `1.6×` 中近景特写；无固定卡片底部大空区、无胶囊爆框、无凭空编造图表柱数、无 B-roll 循环重复；⑤ 音频纯净、SFX 与画面 1:1 对齐、片尾无缝衔接。
2. **封面放大质检**：实看 9:16 与 3:4 成品图，确认：① **像素级真实棚拍人像（100% 唐总本人、无眼镜、自然宽肩头肩比）**；② **产品/咖啡群像零 AI 变形**、Logo 完整无遮挡、无截图边缘白线；③ 背景采用纯代码 Keynote 暗黑几何光面，**零重复同心圆、零廉价泡泡**；④ 顶部双行大字光学居中零裁切、零小字、3:4 与 9:16 中间区逐像素一致。

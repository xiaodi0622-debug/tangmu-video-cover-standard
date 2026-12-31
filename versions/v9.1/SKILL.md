---
name: tangmu-video-cover-standard
description: >-
  唐沐（唐总 / 影智 XBOT 创始人&CEO）竖屏口播与演讲短视频剪辑版式（v9.1 多 Agent 零翻车工程体系：黄金视觉标杆+反面红线图 × 审片强制画面示意图严禁纯文字 × Mode B 可插拔活动KV上下窗+强制 Swift 42 套 Keynote 引擎 × 人脸坐标实测+圆窗 zoom≥1.45 十字线QA+全屏挂图置顶防遮脸 × 证书扫描级无畸变平铺/零二维码/往年年份标/微慢速防循环 × SRT 绝对时间戳逐项驱动/0.22s 无黑闪防叠字交叉叠化/正反分材/≥35%动态实拍 × 双幕混音 -1.0dBTP × VideoToolbox CBR 16Mbps 超清母版 + 封面首帧全I帧零压缩无损拼接）与双比例封面（Cover System v5.0：水立方电影级光影标杆 × 工艺A真实参考引导AI忠实光影改绘融合/工艺B精密群像与扫描证书一体化等宽卡框 × 精确安全区 Y=670..1600 × 跨期零复用台账 × 纯代码超粗双行大字零小字 × 首帧零压缩画质）统一制作标准。
  当用户要求剪辑唐总口播/演讲视频、制作同款 Keynote 暗黑动态卡片/无框杂志排版/向量架构图/数据图表/字幕/音效/BGM、设计或生成唐总视频封面（9:16 首帧 + 3:4 平台上传），
  或将新原片套用唐总标准视觉体系成片时激活本 Skill。
---

# 唐总（唐沐 / 影智 XBOT）口播视频与封面统一制作标准（v9.1 · Cover System v5.0）

本 Skill 固化了基于唐总 **全部 3 份官方 Keynote 母本（共 185 页）** 与多轮实片（洛可可、水立方、云谷中心营收、CES 2027 预热、北京质量协会双料大奖）打磨定稿的 **唐总短视频剪辑与动态卡片版式体系（v9.1）** 与 **双比例电影级封面规范（Cover System v5.0）**，并配备 **正反视觉标杆图、Mode B 可直接编译的 Swift 主模板、双幕混音模板、零压缩封面首帧超清封装脚本与跨期防复用台账**，确保无论是本机 Agent 还是 Manus 等多 Agent 协作，都能零偏差复现顶级 Keynote 质感。

> **【最高协作铁律 · 确认分幕表和封面时必须给画面形式示意图，严禁纯文字！】**：  
> 凡需用户确认**分幕方案与封面创意**时，**严禁只发纯文字分幕表或纯文字封面方案**！必须直接渲染并发送 **画面形式的示意图（① 全幕 1080×1920 实渲染总览拼图 + ② 封面无字底图与加字后的 9:16 / 3:4 双版实图）**，让用户直观感受版式、构图、字幕与封面质感确认后，再跑 30fps 全帧编码。

> **【动手前强制必看 3 份视觉与台账文件，跳过必翻车】**：
> 1. **正例视觉标杆图**：[references/golden_modeB_benchmark.jpg](./references/golden_modeB_benchmark.jpg)（看清真正的高字重 Keynote 卡片、满铺双分屏、1.6× 特写）及封面美学标杆 `/Users/a1/Desktop/唐总-水立方开业_封面_9x16_视频首帧.png`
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
   - **【硬铁律】严禁绕过 Swift 引擎用 Python PIL 自己手画极细体简笔画卡片！** 凡在 macOS 环境执行，**必须**基于 [`scripts/renderer_modeB_reference.swift`](./scripts/renderer_modeB_reference.swift)（Mode B）或 `renderer_v5_reference.swift`（Mode A）直接 `swiftc -O` 链接 [`scripts/keynote_cards_v6_library.swift`](./scripts/keynote_cards_v6_library.swift) 渲染 16:9 / 9:16 官方 Keynote 卡片；16:9 中窗外围**严禁套 1px 灰色矩形边框**；
   - **【活动主视觉适配】Mode B 上下窗允许按当场活动现场大屏/海报 KV 灵活定制色彩与图形元素**（例如洛可可论坛用科技蓝、阿宝姐「重新上场」演讲用红紫黑 KV），但**顶栏主标题必须使用高字重粗体 + 中文全角标点（如 `？` 而非 `?`），底栏胶囊保持精致对称工艺，绝不允许用极细体发虚文字**；
   - **双画幅统一适配**：直接复用 [`scripts/keynote_cards_v6_library.swift`](./scripts/keynote_cards_v6_library.swift) 中的 42 套纯代码 Keynote 卡片组件 + Mode A 全系 30 套竖屏原生/纵深增强引擎 + Mode B 主模板 [`scripts/renderer_modeB_reference.swift`](./scripts/renderer_modeB_reference.swift)。
4. **SRT 绝对时间戳逐项驱动、无黑闪防叠字交叉叠化与口播呼吸幕铁律（Motion Spec v9.1，详见 [motion_choreography_v6.md](./references/motion_choreography_v6.md)）**：
   - **严禁单一线性 `p` 导致动效抢跑或滞后切走**：必须通过 `itemP / barP / rowP / colP` 等独立进度数组**直接绑定 SRT 绝对时间戳 `mbBeat(t, at: 关键词秒数)`**，确保最后一条要点在切幕前**100% 完全点亮并留足 ≥ 0.8s 阅读时间**，且 SFX 时间表与画面 1:1 零误差同步；
   - **严禁黑帧跳闪，也严禁切幕大字撞车糊成一团**：采用 `mbRenderWithDissolve`（`0.22s` 重叠交叉叠化）并为切入幕保留不透明黑曜石底板（`solidBackdrop: true`），杜绝两幕巨字叠加撞车；
   - **骨架预亮防空黑 & 严禁“半字裁切”**：切幕 `0.00–0.40s` 内全部子模块先以 `28%–32%` 暗态完整骨架就位，**严禁使用 `reveal: max(0.25, ...)` 把未点亮的汉字竖切一半晾在屏幕上**，踩词后再完整点亮至 `100%`；
   - **口播呼吸幕与 Mode B 1.6× 中近景特写（拒绝蚂蚁远景）**：每 15–25 秒切回人物呼吸幕；超远景固定机位仅在开头/鼓掌瞬间短用 1.5–2.5s 建立大场氛围，其余切回人物**必须用 `mbDrawStageCloseup` 做 `1.6×–1.7×` 清晰中近景特写**（裁掉观众后脑勺与重复现场大屏，严禁在蚂蚁人远景观众头上硬盖黑框标签）；如唐总在现场有互动金句，须顺势把对应高清产品/奖杯图帅气弹上大屏接住梗；
   - **图表防编造 & 卡片防空区/爆框**：柱图/对比图（`L29b`）严禁编造口播未提柱子（支持 2/3/4 柱自适应）；固定高柱卡（如 `L23`）每列须填满 3 条要点杜绝底部大空区；胶囊（`L24b`）必须字号自适应防爆框；组件库严禁写死固定业务结论底栏（如 `L31`）；
   - **字幕微动效、错别字校对与自适应字号**：每句切换加 `0.11s` 轻上浮淡入（`dy: +8px → 0`），13 字以上自动缩至 `38–40px`；渲染前必须人工校对错别字（如“堆的起来”→“堆得起来”、“一点一点的拉起来”→“一点一点地拉起来”）及中英文大小写统一（`Skill`）。
5. **“有视频不用静图”、高占比满铺动态 B-roll、正反分材、证书扫描平铺与净裁门禁（v9.1）**：
   - **有视频不用静图 & 实拍视频高占比红线**：凡桌面素材库已有对应动态视频，**严禁偷懒贴静态 jpg**！全片含动态视频的幕占比须达 **≥ 35%–45%**；严禁选前景切进陌生人额头/杂乱背景的随手拍；
   - **竖屏素材 16:9 满铺双分屏（`mbDrawDualVideoSplit`，严禁灰黑边！）**：两路竖屏素材进入 16:9 左右双分屏时，**必须使用 `knDrawCover`（`aspect-fill`）完整铺满左右半屏，严禁留出任何灰色或黑色竖边（pillarbox）**；
   - **证书/奖状「扫描级无畸变平铺」铁律**：凡斜拍、带红本折痕/四角红丝带的获奖证书，严禁原图直接贴入或倾斜摆拍；必须经透视矫正 + 光照均衡去中缝阴影 + 去红角带（必要时借同模板平直外框），达到与「奖项精修」同等横平竖直、零波浪变形且 100% 保留真字、编号与公章（**严禁用 AI 重绘证书文字**）；
   - **零二维码、去杂字、年份标注与微慢速防循环**：素材提示禁露二维码必须硬裁/截断零露出；产品预告片仅截取纯净光影段，严禁贴入自带大段说明杂字的片段；借用往年展会/历史素材必须明确标明对应年份（如 `CES 2025` / `CES 2026`）；
   - **B-roll 零循环去重铁律**：单幕视频有效时长必须 **≥ 该幕时长**（严禁开 `loop: true` 连播两遍）；若精选实拍略短于单幕时长，优先用 **微慢速 `1.15×–1.25×`** 顺滑延展覆盖全幕；相邻两幕严禁同机位雷同；
   - **双屏高度、浮标避让与引线精准扎点**：`L05` 双屏高度保持 `860–920px`；浮标 `200–220px` 停靠留白区；`L17` 引线锚点**只允许精准扎在硬件主体上，严禁乱扎在人物腰带/身体或空白红墙上**。
6. **黄金视觉中心构图、PIP 激光居中、全屏挂图置顶与字幕规范（v9.1）**：
   - Mode A（`1080×1920`）所有信息展示元素整体下移至手机黄金视线中心（彻底避开 `Y = 0..210` 平台顶栏/刘海与 `Y ≥ 1665` 底部互动区）：**顶部安全起线 `Y ≥ 240`**、`sectionTag` `Y = 274`、顶栏胶囊 `Y = 338..400`、右上圆窗 PIP `Y = 296..482`、16:9 挂载主卡 `Y = 514..1198` + 底部托底锚块 `Y = 1144..1418`（原生竖屏 `L02/L04/L05/L07/L09` 主内容区同步起于 `Y = 514..524`，`L01` 顶胶囊 `Y = 274..402`）；
   - **【v9.1 硬铁律】圆窗 PIP 实测坐标 + `zoom ≥ 1.45` + 十字线 QA**：开剪前必抽 4 帧叠加网格实测人脸眼鼻坐标（禁止盲猜 `focusY = 0.31`，办公室自拍常在 `0.45–0.49`），圆窗缩放锁定 `≥ 1.45` 防止横向偏移锁死，交付前必查全片圆窗 4× 放大十字线拼图确保眼鼻正中；
   - **【v9.1 硬铁律】全屏口播挂载图/证一律置顶（`Y = 236..724`），严禁挡脸**：后台截图、展位完整横图、荣誉证书叠加在全屏口播上时，必须顶部挂载并配 `focusY = 0.17–0.28` 留足发顶呼吸距，绝不放在中下方遮挡唐总面部；
   - 主字幕保留重点词局部薄荷绿 `#39FFB0` 高亮；Mode A 纯口播幕 `yTop = 1412`、含前置浮卡 `yTop = 1456`、图文/卡片幕默认 `yTop = 1488`，底栏 IP 胶囊稳居 `Y = 1620`（`1589..1651`）；Mode B 演讲中窗下方 `yTop = 1322`，严禁与底栏或卡片冲突。
7. **超清母版编码与【封面首帧零压缩无损拼接】铁律（v9.1 Clarity Mastering Spec）**：
   - **高码率母版输出（严禁 4–7 Mbps 低码发糊）**：
     - 软编环境首选 **`libx264 -crf 15 -preset slow -profile:v high -level 4.2 -pix_fmt yuv420p -maxrate 20M -bufsize 40M`**；
     - **macOS 剪映内置 FFmpeg（无 `libx264`）必须使用 `h264_videotoolbox -b:v 16000k -constant_bit_rate 1 -profile:v high -level 4.0 -pix_fmt yuv420p -video_track_timescale 15360`**（严禁漏加 `-constant_bit_rate 1`，否则暗黑卡片幕会掉码至 5–6 Mbps！且 `-level 4.0 -video_track_timescale 15360` 与官方片尾 `outro_v63.mp4` 100% 同流对齐）；
     - 全程强制写入 **`-colorspace bt709 -color_primaries bt709 -color_trc bt709 -movflags +faststart`** 锁死色彩不发灰；
   - **中间帧零二次压缩损耗**：优先渲染引擎直接管道（`rawvideo` pipe）喂给 FFmpeg；若写磁盘序列帧必须用 **PNG** 或 **JPEG `quality ≥ 0.98`**（禁用 `q ≤ 0.93`）；
   - **【v9.1 硬红线】封面放进视频首帧绝不压缩画质 + `-c copy` 无损拼接**：直接输入无损 PNG 封面，采用全 I 帧近无损超高画质参数编码 3 帧（`0.1s`）头片（macOS VideoToolbox **`-q:v 98 -g 1`** / 软编 **`libx264 -crf 6 -g 1`**，同 `High@L4.0 / yuv420p / BT.709 / timescale 15360 / 44.1kHz stereo AAC 192k`，已固化进 `scripts/encode_master_cbr16m.py`），再经 `ffmpeg -f concat -safe 0 -i list.txt -c copy -movflags +faststart` 零损拼接，**严禁压缩封面画质/清晰度，更严禁重编码整条正片**；
   - **素材清晰度门禁与锐化**：严禁将短边 `< 720px` 的微信压图/模糊截图拉满宽展示；缩放一律使用 `.high` / `lanczos`，偏软实拍素材可叠加克制锐化 `unsharp=3:3:0.35:3:3:0.0`。
8. **纯黑幕氛围层次**：非全屏实拍的常规图文卡片幕可叠加 `14%–22%` 低透明度暗底实景/产品纹理并柔和溶黑至 `#000000`；`L18–L24` 无框极简排版幕则保持纯粹黑曜石 `#000000` 以凸显字重反差与留白高级感。
9. **人物清晰与防重影防闪动**：口播双屏/特写窗口**不得对人脸加暗色蒙版（`scrim: .none`）**；复合卡片淡入必须使用统一透明度图层（`beginTransparencyLayer` / `knUnifiedAlpha`）+ 像素对齐（`rect.integral`）+ 禁用 `ctx.setShadow`，杜绝重影与底角闪动。
10. **音频四铁律（直接复用 `scripts/mix_audio_v8_template.py`）**：
    - 所有搭配的视频素材（B-roll）必须 **彻底静音（`-an`）**；
    - 原片人声经 **RNNoise 神经降噪（`arnndn=m=sh.rnnn`）** 降噪；现场演讲含观众鼓掌时开启 `--live-applause` 模式自然保留现场热烈掌声；
    - BGM 选用**双幕递进明快纯音乐**（前半段科技节拍 → 核心转折点切入后半段升华，音量清晰可闻，绝不带人声）+ 与画面触发 1:1 对齐的精修 SFX（`swipe / click / chime / tech_data / whoosh`）；参数 `--src-video / --turn-sec / --sfx-json / --out-wav`（`sfx_events.json` 为 `[[秒数, 音效名, 音量]]` 数组）；
    - **安全限幅零削波**：输出母版峰值严格锁在 **`≤ -1.0 dBTP`**（严禁碰顶 `0.0 dB` 削波）。
11. **数据口径全片一致 & 官方片尾无缝拼接**：同一业务数据全片严格统一；每期成片末尾必须无缝拼接标准化官方片尾。

### 封面铁律（Cover System v5.0 · 电影级一体光影大片 × 锁脸与原机形态忠实 × 精确安全区 `Y=670..1600` × 首帧零压缩，详见 [cover_production_standard.md](./references/cover_production_standard.md)）
1. **最高美学标杆 & 两大制作工艺分级**：
   - **美学标杆**：`/Users/a1/Desktop/唐总-水立方开业_封面_9x16_视频首帧.png`。
   - **工艺 A（首选 · 水立方 / 阿宝姐 1 定稿级）**：以桌面素材库真实无眼镜棚拍照作严格锁脸参考 + 官方产品图作结构引导，AI 忠实光影改绘融合（100% 锁脸无眼镜、纯黑圆领毛衣/暗色衬衫、自然站立双臂环抱/自信站姿/引导手势、100% 忠实产品结构**严禁给 X1 画人腿等幻觉部件**、电影级科技展馆/地标实景夜景背景、**严禁纯代码死黑细斜线敷衍**），AI 只出无字底图，文字一律纯代码精排；
   - **工艺 B（多单品群像 / 官方证书 / 精密渲染图专用）**：Apple Vision 抠图 + 像素级真实素材/扫描级 0° 平铺证书直接合成；左侧若同时有视觉窗与底部信息铭牌，**必须统一为等宽一体化圆角玻璃卡框**（严禁不等宽叠放留右侧台阶）。
2. **精确垂直安全展示区（`1080×1920` 母版，必守！）**：
   - 顶部纯黑 `Y = 0..240`；双行特粗标题 `Y = 285..580`；**核心主体黄金展示区严格落在 `Y = 670..1600`**（人物发顶 & 产品最高点 `Y = 680..725`，双眼 `Y = 810..870`，视觉重心/手部/铭文完整收在 `Y ≤ 1560`）；底部溶黑 `Y = 1620..1920`。
3. **标题紧扣主线、仅 2 行特粗大字（零小字）& 全角标点**：
   - `AlimamaShuHeiTi-Bold` 光学逐像素居中：第 1 行纯白微渐变（`134–148px`）、第 2 行极光薄荷蓝渐变（`96–104px`），**问号/感叹号必须使用中文全角 `？`/`！`**，严禁英文眉标、副标题、小胶囊或底部签名；
   - `1080×1920` 直接裁切 `Y = 240..1680` 输出 `1080×1440`（3:4）并断言零像素差；查 [episode_asset_ledger.md](./references/episode_asset_ledger.md) 确保跨期零复用。
4. **先看画面示意图门禁 & 封面放进视频首帧绝不压缩画质**：
   - 确认封面时**必须直接发画面形式的实图预览（无字底图 + 加字 9:16/3:4 成品），严禁只发纯文字方案**；放进视频首帧时直接从无损 PNG 编码全 I 帧近无损头片（VideoToolbox `-q:v 98 -g 1` / `libx264 -crf 6 -g 1`）并 `-c copy` 无损拼接，**严禁压缩封面画质/清晰度**。

---

## 固定资产与工程路径

| 资产类别 | 绝对路径 |
| :--- | :--- |
| **v9.1 正例标杆图、反面红线图 & 水立方封面标杆（动手前必看！）** | `references/golden_modeB_benchmark.jpg`、`references/anti_pattern_redlines.jpg`、`/Users/a1/Desktop/唐总-水立方开业_封面_9x16_视频首帧.png` |
| **v9.1 跨期版式与封面防复用台账（动手前必查！）** | `references/episode_asset_ledger.md` |
| **v9.1 Cover System v5.0 封面规范（含首帧零压缩铁律）** | `references/cover_production_standard.md` |
| **v9.1 Mode B 主渲染模板 & 双幕混音模板（严禁 PIL 重画！）** | `scripts/renderer_modeB_reference.swift`、`scripts/mix_audio_v8_template.py` |
| **v9.1 纯代码 Keynote 42 套动态引擎（支持 SRT 逐项进度 `itemP/barP/rowP`）** | `/Users/a1/.agents/skills/tangmu-video-cover-standard/scripts/keynote_cards_v6_library.swift` |
| **v9.1 封面合成底座 / Apple Vision 抠图 / 16Mbps CBR + 零压缩首帧封装脚本** | `scripts/build_covers_v42.py`、`scripts/matte_tangmu.swift`、`scripts/encode_master_cbr16m.py` |
| **v9.1 组件级逐帧动效、PIP 居中、证书平铺与清晰度铁律（Motion Spec）** | `/Users/a1/.agents/skills/tangmu-video-cover-standard/references/motion_choreography_v6.md` |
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

### 阶段 1：口播解析、五大家族版式规划、人脸网格实测与素材严选
1. 确定视频画幅模式（**Mode A 9:16 竖屏口播** 或 **Mode B 16:9 演讲中窗**），提取/校验原片逐字稿与精确词/句级 SRT 时间戳，按内容逻辑划分 8–18 个高节奏幕（每 2–6 秒必有视觉变化，每 15–25 秒穿插口播呼吸幕）。
2. 对照 [keynote_card_catalog_v6.md](./references/keynote_card_catalog_v6.md) 的 **五大家族 42 套标准版式（`L01–L42`）** 为每幕规划版式，强制执行：**相邻幕不同家族、无框排版幕（`L18–L24`）占比 25%–35%、同版式单期 ≤ 2 次且变体、全片含动态实拍视频的幕占比 ≥ 35%–45%**。
3. 严选 B-roll 与实拍素材：严格执行**正反案例分材红线**、**零二维码与去杂字**、**证书扫描级无畸变平铺**、**往年素材标年份**、**短实拍微慢速（`1.15×–1.25×`）防循环**；视频抽帧强制 `-an` 静音。
4. **实测原片人脸坐标网格**：抽 4 帧叠加网格实测唐总眼鼻中心（Mode A 圆窗 `zoom ≥ 1.45`，禁止盲猜 `focusY = 0.31`）；Mode B 原片按原生 `1920×1080` 抽帧以便 `1.6×–1.7×` 清晰特写裁切。

### 阶段 2：【强制画面示意图审片门禁（严禁纯文字！）】真 Swift 引擎预览与混音（详见 [video_design_tokens.md](./references/video_design_tokens.md)）
1. **【强制画面示意图门禁 · 严禁只发纯文字分幕表和封面描述！】**：在跑全片 30fps 编码前，**必须直接输出画面形式的示意图发用户确认**——包含 **① 全幕 1080×1920 实渲染总览拼图 + ② 封面无字底图与加字后的 9:16 & 3:4 双版实图对比**，让用户所见即所得审定版式、证书平整度、实拍取景与封面质感；
2. **【强制调用真 Swift 引擎，严禁 PIL 手画】**：基于 [`scripts/renderer_modeB_reference.swift`](./scripts/renderer_modeB_reference.swift) 链接 [`scripts/keynote_cards_v6_library.swift`](./scripts/keynote_cards_v6_library.swift) 渲染全部 30fps 帧，同步使用 [`scripts/mix_audio_v8_template.py`](./scripts/mix_audio_v8_template.py) 混音（峰值严格 ≤ `-1.0 dBTP`）。

### 阶段 3：双比例封面制作（Cover System v5.0，详见 [cover_production_standard.md](./references/cover_production_standard.md)）
1. 提炼 **1 句紧扣全片主线的 2 行特粗短标题**（第 1 行 4–7 字，第 2 行 7–9 字，中文全角标点，零小字），查 [episode_asset_ledger.md](./references/episode_asset_ledger.md) 确保跨期零复用。
2. **按工艺分级出无字底图**：首选 **工艺 A**（桌面无眼镜棚拍照锁脸参考 + 官方产品图结构引导 + 电影级光影实景/地标融合，严禁 AI 画字与结构幻觉）；多单品群像/官方证书启用 **工艺 B**（Apple Vision 抠图 + 扫描级 0° 平铺证书/官方原图一体化等宽卡框合成）。严格控制主体落在 **`Y = 670..1600`**（发顶 `680..725`，视觉重心 `≤ 1560`）。
3. **纯代码渲染超粗双行大字并导出双版**：`AlimamaShuHeiTi-Bold` 光学居中 + 极光渐变，导出无损 `*_封面_9x16_视频首帧.png` 与逐像素一致的 `*_封面_3x4_平台上传.png`（`Y=240..1680`）。

### 阶段 4：封面零压缩无损拼接可直接发布版成片（严禁压缩封面、严禁二次重编码！）
- 直接使用无损 `*_封面_9x16_视频首帧.png` 经 [`scripts/encode_master_cbr16m.py`](./scripts/encode_master_cbr16m.py) 编码为全 I 帧近无损超高画质 3 帧（`0.1s`）头片（VideoToolbox **`-q:v 98 -g 1`** / `libx264 -crf 6 -g 1`，保持与正片 100% 同流参数：`1080×1920 / 30fps / High@L4.0 / yuv420p / BT.709 / timescale 15360 / 44.1kHz stereo AAC 192k`），再用 **`ffmpeg -f concat -safe 0 -i list.txt -c copy -movflags +faststart`** 零损前置拼接至正片头部，输出 `*_终版_含封面首帧.mp4`（同时保留无首帧原版）。

### 阶段 5：强制交付前五联质检（必须逐项实看 + `ffprobe` 校验）
1. **视频五联质检**：运行 `ffprobe` 核验成片码率（`≥ 12 Mbps`，`bt709`），实看 ① **全片圆窗 4× 放大十字准线图**（每幕眼鼻正中）；② 证书平铺无歪斜 & 全屏挂图置顶零遮脸；③ 切幕 `0.22s` 无黑闪叠化与 SRT 逐项踩词；④ ≥ 35% 动态实拍、零循环、正反分材合规、边缘无残字/无二维码；⑤ 抽回终版 MP4 `0.00s` 首帧与片尾帧确认**封面首帧零压缩发糊**、片尾无缝衔接。
2. **封面 6 项精检**：对照 Cover System v5.0 核验：① 标题紧扣口播且全角 `？`；② 唐总五官 100% 本人无眼镜且非悬浮大头/悬空手臂；③ 产品形态与铭文 100% 忠实无幻觉部件（证书 0° 平铺无畸变）；④ 发顶 `Y=680..725`、核心主体收在 `Y≤1560`；⑤ 电影级统一光影非细线贴纸；⑥ 3:4 与 9:16 逐像素一致，并同步更新 `references/episode_asset_ledger.md`。

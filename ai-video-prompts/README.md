# AI 视频提示词库（AI Video Prompt Library）

一套可直接套用的 AI 影视与漫剧生产知识库：**提示词工程 + 镜头语言 + 剪辑声音 + 工业化流程 + 平台合规**，覆盖文生视频与图生视频，中文为主、附英文术语。适配 Seedance 2.5、可灵 4.0、Veo 3.1、Runway、Luma、Vidu、海螺、通义万相 Wan 等主流模型（Sora 2 已于 2026-09 停服）；内置 **AI 漫剧**与**广告片**两条产线模板。

## 项目结构

```
ai-video-prompts/
├── README.md                       # 本文件：项目说明与使用指南
├── docs/
│   ├── prompt-structure.md         # 提示词公式、模块拆解、常见错误
│   ├── prompt-engineering.md       # 提示词工程：五层级、锚点、光法、调试协议
│   ├── camera-movement.md          # 运镜中英词典（速查）
│   ├── lighting-color.md           # 光线、色彩、质感关键词（速查）
│   ├── film-ad-language-handbook.md # 影视/广告镜头语言、剪辑、光色、声音、叙事、术语表（500 行）
│   ├── model-guide.md              # 2026-11 模型能力、参数、提示词适配、选型
│   ├── manju-industry.md           # AI 漫剧工业化：平台分成、备案审核、成本产能、SOP
│   ├── comic-drama-workflow.md     # AI 漫剧制作流程（速查）
│   ├── ai-video-prompt-playbook.md # 通用工作手册（Agent 必读，含知识地图）
│   └── seedance-2-5-guide.md       # Seedance 2.5 提示词指南（含参数核对）
├── prompts/
│   ├── 01-portrait-narrative.md    # 人像与叙事
│   ├── 02-nature-landscape.md      # 自然与风景
│   ├── 03-product-ad.md            # 产品与广告
│   ├── 04-scifi-vfx.md             # 科幻与视效
│   ├── 05-animation-style.md       # 动画与风格化
│   └── 06-comic-drama-seedance.md  # AI 漫剧（Seedance 2.5）
├── projects/                       # 实战项目（角色资产 + 分镜 + 粘贴版提示词）
│   ├── dinv-chongsheng/            # 《嫡女重生：摄政王别来无恙》第一集
│   └── gai-budong-de-jiafang/      # 广告短片《改不动的甲方》
├── characters/                     # 角色资产库
│   ├── bunny-girl/                 # 兔耳黑裙少女
│   └── north-america/              # 北美人物资产（4 角色 + 4 场景 + 道具 + 视频示例）
└── templates/
    ├── prompt-template.md          # 通用单镜头提示词模板（中英双版）
    ├── shot-list-template.md       # 分镜表模板（漫剧/短剧/广告通用）
    ├── 漫剧分镜提示词模板-v3.md    # v3 分镜模板（身份锚定/光源形态/接触阴影/合规/模型裁剪）
    ├── 漫剧分镜提示词模板-v2.md    # v2（保留，含示例）
    ├── 广告片分镜模板.md           # 15/30/60s 广告结构 + 合规字段 + A/B 管理
    └── prompt.schema.json          # 结构化提示词的 JSON Schema
```

> Agent 用：`.dsh/skills/ai-video-prompts/SKILL.md`（本仓库的知识地图与执行约定，DSH 自动发现）。

## 快速开始

1. 在 `prompts/` 里找到最接近你需求的分类；
2. 复制对应条目；
3. 把 `{方括号}` 占位符替换成你的主体、场景；
4. 按 `docs/model-guide.md` 调整提示词长度与参数（时长、比例、运动强度）；
5. 生成后**只改一个变量**再迭代，便于定位效果变化的原因。

## 提示词万能公式

```
主体 + 外观 + 动作 + 环境 + 镜头运动 + 光线 + 风格/色调 + 画质 + 节奏 + 负面提示
```

详细拆解见 [docs/prompt-structure.md](docs/prompt-structure.md)。

## 漫剧专题（Seedance 2.5）

面向竖屏 AI 漫剧的工业化提示词与制作流程：

- [docs/manju-industry.md](docs/manju-industry.md)：平台分成与系数、13 环节流程、备案审核与 AI 标识、成本产能、上线前 12 项自查；
- [docs/comic-drama-workflow.md](docs/comic-drama-workflow.md)：流程速查与一致性四条铁律；
- [docs/seedance-2-5-guide.md](docs/seedance-2-5-guide.md)：Seedance 2.5 参数核对、提示词结构、口型与时间戳技巧；
- [templates/漫剧分镜提示词模板-v3.md](templates/漫剧分镜提示词模板-v3.md)：v3 分镜模板（身份锚定、光源形态、接触阴影、模型裁剪）；
- [prompts/06-comic-drama-seedance.md](prompts/06-comic-drama-seedance.md)：20 条漫剧场景提示词（雨夜回眸、怒视对峙、觉醒变身、结尾钩子等）；
- [templates/shot-list-template.md](templates/shot-list-template.md)：分镜表模板与审片检查表。

## 影视 / 广告专题

- [docs/film-ad-language-handbook.md](docs/film-ad-language-handbook.md)：景别焦段、机位角度、构图、运镜、剪辑点、转场、越轴、三点布光、色温、调色、五轨声音、三幕与广告结构、竖屏安全区、120 条术语表；
- [templates/广告片分镜模板.md](templates/广告片分镜模板.md)：15/30/60 秒结构、分镜表、合规字段、A/B 版本管理、渠道适配。

## 实战项目

完整交付物（角色锚点 → 生图资产 → 逐段视频提示词 → 粘贴版 `.md`/`.txt`）：

| 项目 | 类型 | 内容 | 入口 |
|---|---|---|---|
| 《嫡女重生：摄政王别来无恙》 | 竖屏 AI 漫剧 | 人物设定、第一集 8 段分镜、锁定模板版、粘贴版 | [projects/dinv-chongsheng](projects/dinv-chongsheng/) |
| 《改不动的甲方》 | 30s 创意广告（3D 半写实） | 角色/场景资产、4 段 TVC、15s 短版、平面 3 组、后期叠字清单 | [projects/gai-budong-de-jiafang](projects/gai-budong-de-jiafang/) |
| 兔耳黑裙少女 | 角色资产 | 三视图、定妆照、表情集 | [characters/bunny-girl](characters/bunny-girl/) |
| 北美人物资产 | 角色 + 场景资产（面向北美市场） | C1–C4 锚点/三视图/定妆照/表情集、S1–S4 场景、P1–P3 道具、2 段视频示例、北美专属负面 | [characters/north-america](characters/north-america/) |
| 《她不是唯一宋太太》第三季 31–70 集 | 竖屏都市短剧 | 40 集 / 142 段 / 655 切；角色 C1–C14 锚点、S1–S20 场景、分集提示词、合并粘贴版 | [projects/songtaitai-s3](projects/songtaitai-s3/) |

## 核心原则

- **一个镜头只写一个核心动作**，多动作 / 多场景切换会让模型输出混乱；
- **镜头运动与主体运动别冲突**（例如不要同时写「固定机位」和「跟拍」）；
- **时长越短越稳**：2–8 秒是大多数模型的最佳区间；
- **具体优于华丽**：写「侧逆光、35mm、浅景深、屏幕自发光 6500K」比堆砌「绝美、震撼、电影感」有效；
- **身份用可量化关系写**：肩宽≈头宽 2.2 倍、头身比 1:4.8 + 胡茬/喉结/毛孔；只写「卡通/圆润」必出 Q 版；
- **光源写形态，材质写具体**：柔光箱 / 屏幕自发光 / 台灯暖边光；缎面 / 精纺羊毛 / 纸纤维；
- **画面不写字**：弹窗、字幕、尾卡全部后期，另给后期清单；
- **负面提示词按模型裁剪**：新模型（Seedance/Kling）只有正向约束，负面 ≤3 条；Midjourney 才用 `--no`；
- **中英各存一份**：英文对 Veo/Sora 更稳，可灵/即梦/万相中文更好。

## 适配模型（2026-11）

| 模型 | 单次时长 | 原生音频 | 提示词偏好 | 备注 |
|---|---|---|---|---|
| Seedance 2.5（字节） | 4–30s | ✅ | 自然语言 + 时间戳 + `@引用` | 30 图/10 视频/10 音频参考；无负面参数 |
| 可灵 Kling 4.0 | 3–30s | ✅ 立体声 | 中文长句 + 分段时间 | 4K HDR；15 项参考；多语种口型 |
| Veo 3.1（Google） | 4/6/8s + Extend | ✅ | 叙事长句 + 时间码 | 3 张参考图；SynthID 水印 |
| Runway Gen-4.5 | 2–10s | ❌ | 短句 + 关键词 | 720p；纯画面 |
| Luma Ray3.14 | 4–12s | ❌ | 自然语言 | 1080p HDR/EXR |
| Vidu Q3 | 1–16s | ✅ | 中文/分镜式 | 动画漫剧向；多人口型 |
| 海螺 H3 / MiniMax | 2–15s | ✅ | 中文自然语言 | 2K；权重开源 |
| 通义万相 Wan 3.0 | 2–30s | ✅ | 中文自然语言 | 20 个多模态素材；文档可作参考 |

> Sora 2 已于 2026-09-24 停服。完整参数、价格、能力边界与「待核实」项见 [docs/model-guide.md](docs/model-guide.md)。

## 贡献方式

- 新增提示词请使用 `templates/prompt-template.md` 的字段；
- 如需机器可读，可按 `templates/prompt.schema.json` 输出 JSON；
- 提交前建议用同一提示词在至少一个模型上实测，并记录结果到「备注」。

## License

内容以 CC BY 4.0 共享，代码与模板以 MIT 共享（如需调整请自行替换）。

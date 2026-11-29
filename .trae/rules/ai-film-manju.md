# AI 影视 / 漫剧项目规则

> 本仓库的 AI 影视 / 漫剧知识库入口：先读知识地图 [ai-video-prompt-playbook.md](../../ai-video-prompts/docs/ai-video-prompt-playbook.md)，按任务挑文件，不全文通读。
> 适用范围：生图、图生视频、文生视频、分镜、角色设定、广告片、评审。
> 默认参数：Seedance 2.5｜9:16｜24fps（仿真人可 30fps）｜单切 2–8 秒｜单段 ≤30 秒｜图生视频优先。

## 八条硬约束

1. **先查地图再动手**：从 playbook 的知识地图按任务类型选文件；先确认任务是文生图、图生视频、文生视频还是评审，再写提示词。
2. **身份锚定要可执行**：用可量化身体关系（如肩宽约为头宽 2.2 倍、头身比约 1:4.8）+ 皮肤证据（毛孔、油光、胡茬颗粒、喉结、眼袋）；禁止「卡通 / 圆润 / 婴儿肥」这类会把年龄拉低的正面描述。
3. **光源写形态**：写清光源类型（屏幕自发光 / 柔光箱 / 台灯 / 窗光 / 火光）、色温、方向与光比；同一场景只改亮度与方向，不改光源类型。
4. **画面不写字**：生成阶段不要求模型写任何可读文字；字幕、弹窗、便利贴、尾卡、角标全部进后期文字清单。
5. **锚点逐字复用**：角色 C、道具 P、空间 S、风格 STYLE、光位 L 编号一次定义、全片原样复用；段内只写编号，粘贴版再把编号内联展开。
6. **台词按语速控长**：中文 4–5 字/秒，单镜 ≤2 句、单句 ≤25 字；台词必须标「口型同步」或「画外音」。
7. **合规前置**：绝对化用语零出现；数字承诺必须可验证，查不到出处就改写；真人形象需授权；每集成片加 AI 生成标识。
8. **不编造数据**：价格、分成、崩脸率、出图张数等查不到就标「待核实」，估算标「经验值」；外部检索只取事实并注明来源。

## 关键文件索引

| 用途 | 文件 |
|---|---|
| 知识地图 / 方法论总入口 | [ai-video-prompt-playbook.md](../../ai-video-prompts/docs/ai-video-prompt-playbook.md) |
| 镜头、剪辑、光色、声音 | [film-ad-language-handbook.md](../../ai-video-prompts/docs/film-ad-language-handbook.md) |
| 漫剧行业、平台、备案、成本 | [manju-industry.md](../../ai-video-prompts/docs/manju-industry.md) |
| 模型选型与参数 | [model-guide.md](../../ai-video-prompts/docs/model-guide.md) |
| Seedance 2.5 参数与用法 | [seedance-2-5-guide.md](../../ai-video-prompts/docs/seedance-2-5-guide.md) |
| 提示词工程 / 角色与首帧 | [prompt-engineering.md](../../ai-video-prompts/docs/prompt-engineering.md) |
| 分镜模板（漫剧，当前版） | [漫剧分镜提示词模板-v3.md](../../ai-video-prompts/templates/漫剧分镜提示词模板-v3.md) |
| 广告片分镜 | [广告片分镜模板.md](../../ai-video-prompts/templates/广告片分镜模板.md) |
| 分镜表 | [shot-list-template.md](../../ai-video-prompts/templates/shot-list-template.md) |
| 单条提示词骨架 | [prompt-template.md](../../ai-video-prompts/templates/prompt-template.md) |
| 成片项目 | [projects/](../../ai-video-prompts/projects/)（《嫡女重生》第 1 集、《改不动的甲方》广告） |

## 模型与政策口径

- 模型能力、参数上限、价格与平台分成政策，**以官方文档为准**；仓库文档标注了核对日期，引用前先看日期。
- 平台审核口径会变，投放前按当期官方规则复核 AI 标识、真人授权与广告用语要求。
- 同一项目只用一个 STYLE（STYLE-A / B / C1 / C2），不混用。

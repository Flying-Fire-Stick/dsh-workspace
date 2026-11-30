# 风格库全集（六层锚点 + 选型）

> 每条风格拆成**六层**：① 媒介 medium ② 表面 texture ③ 色板 palette ④ 光与色温 light ⑤ 镜头渲染 lens/render ⑥ 运动节奏 motion。风格名只作索引，投喂时用右侧锚点（可直接进提示词）。写画风只写**视觉特征**，不写艺术家/工作室/作品名。

---

## 零、风格族 → 镜头兼容性（选错就废）

| 风格族 | 可写镜头/景深词？ | 说明 |
|---|---|---|
| 实拍写实 | ✅ 全可写 | 毛孔、光比、景深、运镜都有效 |
| 2D 手绘 / 赛璐璐 | ❌ 禁写焦段/景深/bokeh | 改写成「线条/上色/帧率/绘景」语言 |
| 3D / CG | ⚠️ 部分 | 可写 PBR/接触阴影，禁写「照片写实皮肤」 |
| 定格 / 手工 | ❌ 禁写浅景深细腻表演 | 写材质接缝、卡顿节奏、实体光 |
| 画风流派 | ⚠️ 看流派 | 油画/水墨写笔触，不写毛孔；写实派可写光 |

---

## 一、实拍写实族（realism）

| 风格 | 六层锚点（可直接投喂） | 适用 | 风险 / 禁用 |
|---|---|---|---|
| 电影写实正剧 | 写实电影摄影，自然肤色与真实皮肤纹理；真实织物、木石与金属；动机光；镜头克制、运动有真实重量 | 正剧、权谋、本剧默认 | 暗部过黑；光比建议 ≤1:5 |
| 纪录片观察 | natural-light documentary realism；真实皮肤与环境尘；低饱和自然色；现场收音；handheld with slight breathing；no score | 群戏、街市、纪实段 | 强情绪特写会显得平 |
| 自然光纪实 | available-light realism；柔和窗光/天光；微颗粒；浅景深克制 | 生活流、情感戏 | 缺层次需靠构图与声音 |
| 手机 UGC | vertical handheld phone footage；slight grip sway；auto-exposure shifts；ambient room sound；no stabilization | 现代番外、伪记录 | 越干净越假，必须留缺陷 |
| 监控 / 行车 | locked high-angle camera；low-light noise；timestamp burn-in feel；camera does not react | 密谋、偷听、冷宫 | 不适合台词与表情戏 |
| 直播 | fixed webcam framing；flat ring light；mild compression；real-time pacing | 现代支线 | 古装不可用 |
| 复古胶片 | 16mm film texture；gate weave；halation around highlights；era-correct contrast；warm faded palette；gentle handheld | 回忆、前史、片头 | 颗粒吃掉小屏字幕与细节 |
| 港式胶片 | 16/35mm 胶片；暖黄调与轻微颗粒；高光晕染；手持轻晃；节奏偏慢 | 回忆、江湖、前史 | 全剧用会削弱冷硬感 |
| 黑色电影 | high-contrast low-key；hard top light；wet pavement speculars；deep pooling shadow；locked or very slow dolly | 夜审、雨夜、密谋 | 竖屏小屏暗部糊；血红只做点缀 |
| 年代剧（70/80/90 年代） | period-film realism；轻微褪色与暖黄；旧纺织物与搪瓷质感；实景动机光；稳定缓慢运镜 | 年代短剧、怀旧 | 道具穿帮要严控；别加现代高饱和 |
| 商业广告 | clean commercial realism；controlled reflections；shallow depth of field；neutral background；polished material detail；zero handheld | 定妆、海报、片头 | 与正剧并置会跳戏 |
| 时尚大片 | precise centered composition；one hard shaped key；limited monochrome palette；deadpan stillness；no handheld | 人物志、单人海报 | 不适合群戏与走位 |
| 虚拟制片 / 写实 CG | LED-volume realism；PBR 材质；体积光；精准反射；镜头运动有真实惯性 | 科幻、概念片、特效段 | 皮肤易「CG 塑料感」，需 SSS |

---

## 二、2D 手绘族（hand-drawn）

| 风格 | 六层锚点 | 适用 | 风险 / 禁用 |
|---|---|---|---|
| 日式赛璐璐 | hand-drawn 2D cel animation；crisp cel over painted background；on twos；held frame；single impact frame；hard two-tone cel shadow | 漫剧正片、插叙、片头 | 禁写镜头/焦段/景深/bokeh |
| 90s TV 动画 | 1990s hand-painted TV-anime look；grainy film texture；limited palette；stepped limited animation | 怀旧段落 | 禁写实光影词 |
| 水彩 | soft watercolor backgrounds；paper grain；wet edges；gentle parallax；transparent washes | 梦境、童年、抒情 | 人物边缘易糊，弱化动作 |
| 水墨 | ink wash；absorbent paper；dry-brush edges；negative space；墨分五色一点朱砂 | 片头、梦境、寓言 | 亮底不发光；不适用夜戏 |
| 工笔重彩 / 绢本 | gongbi heavy-color；silk ground；mineral pigments；fine outline；flat gold ground；绢丝纹理与颜料颗粒 | 片头、人物志、海报 | 毛孔与布料磨损失效，需重做定妆 |
| 绘本 | children's picture-book；gouache；rounded shapes；warm pastel palette；soft paper texture | 甜宠番外、儿童向 | 权谋戏失去压迫感 |
| 美漫 | western comic ink；halftone dots；bold silhouette；limited flat color；hard black shadow | 爽感番外、动作段 | 与宫廷写实不兼容 |

---

## 三、3D / CG 族

| 风格 | 六层锚点 | 适用 | 风险 / 禁用 |
|---|---|---|---|
| 3D 动画电影 | 3D-rendered；weighted squash-and-stretch；soft global illumination；rounded silhouette；appealing proportions | 甜宠番外、合家欢 | 皮肤写实度低，不适合正剧 |
| 三渲二 | cel-shaded 3D；toon ramp；clean outline；flat lighting；limited palette | 游戏感古风、番外 | 禁写实皮肤词 |
| 游戏 CG | game cinematic CG；PBR materials；volumetric light；heroic framing；slow orbit | 片头、概念预告 | 过度炫技会压表演 |
| 微缩 / 移轴 3D | miniature look；tilt-shift shallow plane；toy-scale depth；soft top light | 趣味段落、城市全景 | 尺度感要统一，否则乱 |

---

## 四、手工 / 定格族

| 风格 | 六层锚点 | 适用 | 风险 / 禁用 |
|---|---|---|---|
| 黏土定格 | claymation；visible fingerprints and seams；staccato cadence；practical warm glow；tabletop set | 喜剧番外、寓言 | 不能要求细腻面部表演 |
| 剪纸 | cut-paper parallax；layered cardstock；hard shadow；flat color；slight paper wobble | 片头、寓言 | 动作幅度受限 |
| 布偶 | puppet fabric texture；visible seams；rod-joint motion；soft practical light | 儿童向、番外 | 恐怖谷风险 |
| 沙画 | backlit sand animation；grain edges；continuous morph；monochrome warm | 片头、回忆 | 细节不可读 |
| 立体书 / 纸艺 | pop-up book；folded paper planes；mechanical open/close；layered depth | 童话、广告 | 复杂交互易穿模 |

---

## 五、风格化 / 类型族

| 风格 | 六层锚点 | 适用 | 风险 / 禁用 |
|---|---|---|---|
| 赛博朋克 | neon noir city；wet pavement reflections；magenta and cyan practicals；fast lateral tracking；angular silhouettes | 现代支线、科幻 | 与古装不兼容 |
| 像素 / 低多边形 | pixel art / low-poly；flat shading；limited palette；grid-aligned motion | 彩蛋、游戏化 | 不用于正片 |
| 国风幻想 | Chinese fantasy；ink-and-mineral palette；silk and mist；motivated god rays；slow crane | 仙侠、梦境 | 写实正剧慎用，抢质感 |
| 暗调油画 · 伦勃朗 | 写实电影摄影暗调油画光感；深褐赭金暗红单点暖色；皮肤油润高光；单侧硬光深阴影；镜头缓稳 | 权谋高潮、夜审 | 暗部大需补面；光比 ≤1:6 |
| 蒸汽朋克 | brass and copper machinery；steam and gears；warm amber palette；practical firelight | 奇幻、概念片 | 金属反射要写清楚 |
| 废土 | desaturated dust palette；rust and rubble；harsh sun and haze；handheld urgency | 末世、动作 | 与精致古装冲突 |
| 蒸汽波 / 复古未来 | chrome and gradient grids；pink-teal neon；VHS artifacts；slow zoom | 现代番外、MV | 正剧禁用 |
| 黑暗童话 | storybook darkness；muted jewel tones；candlelight；eerie stillness | 悬疑番外、梦境 | 恐怖谷，儿童向慎用 |

---

## 六、美术画风流派（与媒介族正交叠加）

> 按艺术流派分类，可与上述媒介族叠加。**只写视觉特征，不写艺术家姓名。**

### 古典绘画

| 流派 | 六层锚点 | 适用 | 风险 |
|---|---|---|---|
| 古典油画 | oil painting；visible brush texture；chiaroscuro；deep warm palette；smooth varnished surface | 权谋高潮、肖像、梦境 | 毛孔失效，正剧慎用 |
| 印象派 | impressionist brushwork；broken color；visible dabs；light as subject；soft focus edges | 花园、春日、抒情 | 权谋戏失去压迫感 |
| 文艺复兴 | renaissance composition；geometric perspective；balanced symmetry；earth tones；gold leaf accents | 宗教、宫廷、神话 | 过于庄严，日常戏慎用 |
| 巴洛克 | baroque drama；extreme chiaroscuro；dynamic diagonal；rich jewel tones；ornate detail | 权力高潮、夜审、仪式 | 暗部过黑，竖屏糊 |
| 点彩 | pointillism；dots of pure color；optical mixing；bright daylight；no outline | 番外、实验段 | 细节不可读 |
| 表现主义 | expressionism；distorted forms；vivid non-natural color；emotional brushwork；aggressive composition | 极端情绪、崩溃、幻觉 | 过度使用会疲劳 |

### 东方装饰

| 流派 | 六层锚点 | 适用 | 风险 |
|---|---|---|---|
| 浮世绘 | ukiyo-e woodblock；flat color planes；bold outline；asymmetric composition；misty perspective | 片头、梦境、寓言 | 与写实皮肤不兼容 |
| 水墨 | ink wash；rice paper；dry brush；negative space；monochrome + one accent | 片头、梦境、回忆 | 亮底不发光，不适用夜戏 |
| 工笔重彩 | gongbi on silk；mineral pigments；fine line；flat gold ground；silk texture | 片头、人物志、海报 | 皮肤写实度低 |
| 新艺术 | art nouveau；flowing organic lines；floral motifs；muted gold and green；stylized form | 装饰、番外 | 过于装饰化 |
| 装饰艺术 | art deco；geometric patterns；bold symmetry；black gold chrome；streamlined | 现代支线、片头 | 与古装不兼容 |

### 现代当代

| 流派 | 六层锚点 | 适用 | 风险 |
|---|---|---|---|
| 波普 | pop art；bold primary colors；halftone dots；commercial print；flat shading | 彩蛋、现代番外 | 与宫廷写实不兼容 |
| 超现实 | surrealism；impossible perspective；dreamlike juxtaposition；muted dream palette；detailed rendering | 梦境、幻境、心理戏 | 需明确动机 |
| 立体主义 | cubism；multiple viewpoints；geometric fragmentation；muted earth palette；flattened space | 实验段、心理外化 | 身份难识别 |
| 极简主义 | minimalism；large empty space；limited palette；clean geometry；understated | 禅意段、留白戏 | 信息密度低，需配声音 |
| 迷幻 | psychedelic；swirling patterns；fluorescent color；optical distortion；dreamlike flow | 幻境、药物、神游 | 正剧禁用，仅番外 |

---

## 七、IP 安全改写（不写片名/导演/艺术家）

| 用户原话 | 安全改写 |
|---|---|
| 像某古装大片的质感 | 写实电影摄影，低饱和朱红石青，烛火动机光，真实织物与木石表面 |
| 像某导演的油画感 | 暗调油画光感，单侧硬光，深褐赭金，皮肤油润高光 |
| 像某日漫 | 手绘 2D 赛璐璐，绘景背景，on twos，有限色板 |
| 像某游戏 CG | 写实 CG，PBR 材质，体积光，英雄构图，缓慢环绕 |

---

## 八、选型规则

1. **一集一个基准风格**：正剧写实为王；风格只服务场景，不服务炫技。
2. 只有回忆、梦境、番外才换媒介；换媒介就要重做参考图与定妆。
3. 同一集**最多一个附属质感**（如「写实 + 局部油画光」），不要三四种混用。
4. 2D / 定格 / 水墨一律**不写镜头与景深词**。
5. 写实风格必须**保留缺陷**：烛焰跳、浮尘、风、烟、汗与泪的真实反光，否则会假。
6. 风格族与负面词必须匹配（见 SKILL.md「风格差异速记」）。

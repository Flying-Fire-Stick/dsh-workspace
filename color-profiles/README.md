# 外接显示器 (SGT0000 / HDMI 1080p@240) 色域配置套件

## 一、这台屏的色域实际情况

数据来源：显示器 EDID（注册表 `Enum\DISPLAY\SGT0000\...\Device Parameters\EDID`），
不是分光计实测，具体见文末「局限」。

| 项目 | EDID 声明值 |
|---|---|
| 红原色 R | x=0.6396  y=0.3301 |
| 绿原色 G | x=0.2598  y=0.6504 |
| 蓝原色 B | x=0.1504  y=0.0596 |
| 白点 | x=0.3135  y=0.3291（≈6460 K，接近 D65） |
| 伽马 | 2.20 |
| 色域面积 | 0.129713 |

对比标准（1931 xy 三角形面积比）：

| 标准 | 本屏占该标准面积 |
|---|---|
| sRGB / Rec.709 | **115.8 %** |
| DCI-P3 | 85.3 % |
| Adobe RGB | 85.8 % |
| BT.2020 | 61.2 % |

解读：R、B 两支原色几乎就是 sRGB 的值，只有 G 比 sRGB 更宽（sRGB 的 G 是 0.30/0.60），
所以它是一块**比 sRGB 略宽、够不到 DCI-P3 的面板**，不是广色域屏。

另外 EDID 的 CEA 扩展里标了 BT.2020 色度标志和 417 nit 峰值亮度，
但 HDR 静态元数据只声明了 SDR 传输函数（无 PQ / HLG），所以那个 HDR 标记不可信。

## 二、套件内容

| 文件 | 用途 | 色域 | γ |
|---|---|---|---|
| `SGT0000-sRGB-g2.2.icm` | **建议默认**，网页/办公/普通创作 | sRGB 标准原色 | 2.2 |
| `SGT0000-EDID-Native-g2.2.icm` | 广色域内容、想用面板全色域时 | EDID 声明原色（≈116 % sRGB） | 2.2 |
| `SGT0000-EDID-Native-g2.4.icm` | 暗室看视频（BT.1886 取向） | EDID 声明原色 | 2.4 |
| `build_profiles.py` | 生成器，改参数可重出（需 Python + 无第三方依赖） | — | — |
| `install-profiles.ps1` | 一次性安装 + 关联（**需管理员**） | — | — |
| `switch-profile.ps1` | 日常切换关联（不需要管理员） | — | — |

三个 `.icm` 都是 ICC v2.1、`mntr`/RGB/XYZ 矩阵+曲线型、640 字节左右：
白点按媒体白点写（与 Microsoft 的 sRGB 配置文件习惯一致），三原色色料经
Bradford 适应到 D50 PCS，并附 `chad` 矩阵。

## 三、安装

配置文件和关联是分开的两件事：

1. **安装文件**（进系统色彩目录）需要管理员，只需一次：

   ```
   右键 install.cmd →「以管理员身份运行」
   ```

   或在管理员 PowerShell 中：

   ```powershell
   cd <本目录>
   powershell -ExecutionPolicy Bypass -File .\install-profiles.ps1
   powershell -ExecutionPolicy Bypass -File .\install-profiles.ps1 -Profile SGT0000-EDID-Native-g2.2.icm
   ```

2. **切换关联**不需要管理员，也不用重装：

   ```
   双击 switch.cmd                          # 列出可选配置
   switch.cmd -Profile SGT0000-EDID-Native-g2.2.icm
   switch.cmd -Revert                       # 撤销，回到系统默认(sRGB 假设)
   ```

   或 `powershell -ExecutionPolicy Bypass -File .\switch-profile.ps1 -List` 等。

> 系统默认执行策略是 Restricted，直接双击 `.ps1` 会被拒绝执行，
> 所以套件里带了 `.cmd` 启动器（内部用 `-ExecutionPolicy Bypass`，不修改系统策略）。

关联写在当前用户范围（`HKCU\...\ICM\ProfileAssociations\Display\{monitor类GUID}\0003`），
不改动其他用户的设置，也不影响内置屏。

## 四、必须知道的两点

**1. 现在 HDR 是开着的，开着的时候这套配置基本不生效。**
高级颜色 / HDR 模式下，桌面合成走 Windows 自己的 BT.2020+PQ 管线，
色彩管理子系统不再套用显示器 ICC 关联。要做颜色相关的工作，先把
`设置 → 系统 → 显示 → HDR` 关掉，再依赖这些配置。

**2. 没有实测，这不是"校准"，只是"声明"。**
本套配置由 EDID 声明的原色和白点推导，没有用色度计测量面板实际输出。
它能做的只是让色彩管理软件（Photoshop、浏览器、看图工具等）知道
"这块屏大概是什么色域"，从而正确换算；它**不会**修正面板的个体偏差、
色温漂移、伽马误差。

如果以后用校色仪（DisplayCAL / Calibrite 等）实测，直接用实测 profile 覆盖
关联即可，本套件不冲突。

**还有一层风险**：这台屏被识别成 `Generic PnP Monitor`，EDID 里厂商写的是
`SGT`、产品码 `0x0000`、名称直接写 `HDMI`、序列号 `0x01010101`——典型的
转接器 / HDMI 延长器 / KVM 透传的通用 EDID，未必来自面板本身。
若它的原色数据是转接器编的，那么「原生色域」版反而会让画面**偏淡**
（色彩管理按更宽的色域去换算，实际更窄的面板就显不出饱和）。
所以默认给的是 sRGB 版：它至少不会比 Windows 的默认假设更差。

判断方法：切到原生版后看大面积纯绿/纯红是否明显变淡。
变淡 → 说明面板没这么宽，用 sRGB 版；变艳/更准 → 保留原生版。

## 五、撤销

```
switch.cmd -Revert
```

如需彻底移除文件（管理员）：

```powershell
Remove-Item "$env:WINDIR\System32\spool\drivers\color\SGT0000-*.icm"
```

## 六、本机验收记录

安装与关联已在 2026-11-24 完成，证据如下：

| 检查项 | 结果 |
|---|---|
| 三个 .icm 已进系统色彩目录 | 是，且与工作区源文件 SHA256 完全一致 |
| `InstallColorProfileW` 注册 | 三个均返回 True |
| 注册表关联（当前用户，键 `0003`） | `ICMProfile = SGT0000-sRGB-g2.2.icm` |
| WCS 回读（`WcsGetDefaultColorProfile`） | `ok=True`，返回 `SGT0000-sRGB-g2.2.icm` |
| LittleCMS 结构校验 + sRGB 往返变换 | 三个文件均通过 |

WCS 的设备名是 `MONITOR\SGT0000\5&16cc1ae1&0&UID4354`，
不是 `\\.\DISPLAY1`——用 GDI 名字查询会一直返回失败，这不代表配置没生效。

另注：在本机 DSH 沙箱会话里运行切换脚本会被注册表权限拦下（并有明确报错），
这属于预期行为；从桌面双击 `switch.cmd` 即可正常切换。

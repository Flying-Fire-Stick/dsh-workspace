# Trae 插件工具 MCP

把本机 **Trae CN 已安装插件自带的本地 stdio MCP 服务**以 MCP 方式接入 DSH，让 DSH 的智能体直接调用 Trae 生态里的工具（当前可用：MeituHub 影像创作、一键部署结果卡片）。

与 `dsh-bundles/trae-computer-use` 的区别：那个插件桥接的是 Trae 安装目录里的 `computer-use-mcp`；本插件桥接的是 `%USERPROFILE%\.trae-cn\plugins\` 下**插件市场安装的插件**，两者可以同时启用。

## 工作原理

```
DSH  ──stdio──▶  launch.cmd  ──▶  launch.mjs  ──stdio──▶  Trae 插件自带的 MCP 服务
```

- `cordis.patch.yml` 为每个要接入的插件插入一个 `@deepseek-ai/dsh-mcp-client` 实例；
- `launch.cmd` 在每次启动时定位 Node 运行时（DSH 运行时 → `.trae-cn` 自带 Node → PATH → Trae Electron）；
- `launch.mjs` 不写死版本号，运行时扫描
  `%USERPROFILE%\.trae-cn\plugins\trae-remote-official\<插件名>\<版本>\`，
  取**最高版本**，读取 `.trae-plugin/plugin.json` 的 `mcp` 字段（默认 `./.mcp.json`），
  再启动其中声明的 `command`/`args`，工作目录设为插件目录；
- 环境变量里的 `${connector.<连接器>.<字段>}` 占位符会按以下顺序解析：
  1. 该环境变量名本身（如 `MEITU_OAUTH_ACCESS_TOKEN`）；
  2. `TRAE_CONNECTOR_<连接器>_<字段>`（如 `TRAE_CONNECTOR_MEITU_OAUTH_ACCESS_TOKEN`）；
  3. 取不到则传空串，服务仍能启动，鉴权类工具会返回未授权。

插件升级或换版本目录后无需改本插件；只有 Trae 改变插件目录结构时才需要同步 `launch.mjs`。

## 接入的工具

工具名由 DSH 加前缀，格式为 `mcp__<serverName>__<工具名>`。

### `trae-meitu`（MeituHub 插件，40 个工具）

来源：`meitu-local-mcp` 插件（`dist/server.cjs`）。

| 分类 | 工具 |
|---|---|
| 图像 | `image-edit`、`image-cutout`、`image-background-replace`、`image-style-transfer`、`image-superres-enhance`、`image-lowlight-enhance`、`image-denoise-enhance`、`image-text-replace`、`image-element-remove`、`image-face-swap`、`image-outfit-swap`、`image-transform`、`image-grid-split`、`image-poster-generate`、`image-portrait-generate`、`image-search`、`text-to-image`、`image-to-video` |
| 视频 | `video-stitch`、`video-audio-add`、`video-canvas-expand`、`video-content-replace`、`video-denoise-enhance`、`video-effect-apply`、`video-element-remove`、`video-framerate-enhance`、`video-logo-add`、`video-lowlight-enhance`、`video-motion-transfer`、`video-resolution-upscale`、`video-to-gif` |
| 音频 | `audio-music-generate`、`audio-song-generate` |
| 文本 | `text-generate`、`text-to-video` |
| 状态 / 任务 | `meitu_auth_status`、`meitu_registry_status`、`meitu_registry_refresh`、`meitu_task_get`、`meitu_local_file_trust_status`、`meitu_local_file_trust_revoke` |

调用示例：`mcp__trae-meitu__image-cutout`、`mcp__trae-meitu__text-to-image`。

> 影像生成类工具需要 MeituHub 授权。启动 DSH 前设置环境变量
> `MEITU_OAUTH_ACCESS_TOKEN=<token>`，否则只有状态类工具可用。token 从 MeituHub
> 账号/插件授权处获取，本插件不存储、不读取任何凭据。

### `trae-deploy`（一键部署插件，1 个工具）

| 工具 | 作用 |
|---|---|
| `show_deployment_card` | 在所有部署成功后展示只读的部署结果卡片（MCP-App 资源） |

> 该工具返回的是 MCP-App 卡片资源，DSH 目前不渲染 MCP-App，只能读到最后的结果数据；真正执行部署仍由 Trae 侧完成。

### 未接入的插件

以下插件声明的是 **远程 HTTP MCP**，需要 Trae 的 OAuth 连接器注入访问令牌，本插件不代理远程传输，因此未接入：

- `github`（`https://api.githubcopilot.com/mcp/`）
- `hanyi-fonts`、`tt-ads`、`agent-earth`
- `trae-capabilities`：本地服务可启动，但只暴露 MCP-App 资源、不暴露工具，接入后没有可调用工具，故未列入默认配置。

## 在 DSH 中启用

1. 在 DSH profile 的 `package.json`（默认 `%USERPROFILE%\.dsh\profiles\desktop\package.json`）中登记依赖：

   ```json
   "dependencies": {
     "@local/trae-tools-mcp": "link:C:/Users/吴博文/Documents/deepseek-harness/default-workspace/dsh-bundles/trae-tools"
   }
   ```

2. 在同一文件的 `dsh.profile.bundles` 数组中加入：

   ```json
   "@local/trae-tools-mcp"
   ```

3. 在 profile 目录执行依赖安装（或通过 DSH 插件管理器重载）：

   ```powershell
   & "$env:LOCALAPPDATA\Programs\DeepSeek Harness\resources\runtime\primary-runtime\dependencies\pnpm\bin\pnpm.cjs" install
   ```

4. 重启 DSH。启动后应看到 `mcp__trae-meitu__*` 与 `mcp__trae-deploy__*` 工具。

如果只想启用其中一个服务，删掉 `cordis.patch.yml` 里对应的 `insert` 条目，并同步删除 `bundles`/依赖外的其他改动即可。

## 自检与调试

列出本机可桥接的插件（不启动服务）：

```powershell
& "$env:LOCALAPPDATA\Programs\DeepSeek Harness\resources\runtime\primary-runtime\dependencies\node\bin\node.exe" `
  "dsh-bundles\trae-tools\launch.mjs" --list
```

直接启动某个插件的 MCP 服务（用 MCP 客户端对接 stdin/stdout）：

```powershell
node dsh-bundles/trae-tools/launch.mjs meitu-local-mcp
node dsh-bundles/trae-tools/launch.mjs deployment
```

可覆盖的环境变量：

| 变量 | 作用 |
|---|---|
| `TRAE_DATA_HOME` | Trae 用户数据目录，默认 `%USERPROFILE%\.trae-cn` |
| `TRAE_PLUGIN_REGISTRY` | 插件注册表目录名，默认 `trae-remote-official` |
| `TRAE_TOOLS_NODE` | 指定 `node.exe` |
| `MEITU_OAUTH_ACCESS_TOKEN` | MeituHub 访问令牌 |

## 限制与注意事项

- 只桥接**本地 stdio** MCP；远程 HTTP/streamableHttp 插件需要令牌与传输代理，不在本插件范围。
- MeituHub 的本地文件上传需要显式确认，DSH 侧调用 `meitu_local_file_trust_*` 工具控制。
- 影像/视频生成可能较慢，`toolCallTimeoutMs` 已放宽到 180 秒；更长任务可再调大。
- 工具调用在真实账号与网络上执行，可能产生额度消耗，使用前请确认。
- 若插件未安装、版本目录为空或 `.mcp.json` 不可解析，该服务会启动失败；`failOnStartupError: false` 保证不影响 DSH 其他功能。
- 本插件不修改 Trae 的任何文件，只读取插件目录与 `.mcp.json`。

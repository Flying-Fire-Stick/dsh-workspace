# AGENTS.md · 工作区说明

本仓库是 **AI 视频 / 漫剧提示词库**（`ai-video-prompts/`）与 **DSH 本地插件**（`dsh-bundles/`）。

## 当用户涉及 AI 视频 / 漫剧 / 角色 / 分镜提示词时

1. **先读方法手册**：`ai-video-prompts/docs/ai-video-prompt-playbook.md`；
2. **分镜类任务**：再读 `ai-video-prompts/templates/漫剧分镜提示词模板-v2.md`，用 v2 字段（起止时长、动作起→止、运镜四要素、转场、音效、负面、质检）；
3. **默认参数**：Seedance 2.5、9:16、24fps、单切 2–8 秒；
4. **一致性**：角色/道具/空间/风格用编号锚点（C1/P1/S1/STYLE-x），原样复用；
5. **输出**：给可直接复制的完整提示词（锚点内联、无占位符），中文为主、重要内容附英文；
6. **交付文件**：放 `ai-video-prompts/projects/<项目名>/`，同时给 `.md` 与 `.txt`，并更新对应 README 与总目录。

## 通用约定

- 不编造数据（价格、效果率、出图张数），需要时标「占位，需实测」；
- 不提交密钥、令牌、大文件（>50MB）、`_work/` 临时目录；
- 提交信息用中文，前缀 `feat:` / `fix:` / `docs:` / `chore:`；
- 不擅自修改仓库外文件（如 `D:\素材`），需要引用时先询问；
- 已有文件不删除内容，除非用户明确要求。

## 参考资料

- 方法与模板：`ai-video-prompts/docs/`、`ai-video-prompts/templates/`
- 已有项目：`ai-video-prompts/projects/dinv-chongsheng/`（《嫡女重生》第一集）
- 角色库：`ai-video-prompts/characters/`

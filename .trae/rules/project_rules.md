# 项目规则 · dsh-workspace

> Trae 会读取本文件（`.trae/rules/*.md`）作为项目级规则。修改仓库时请遵守。

## 仓库信息

- 远程：`git@github.com:Flying-Fire-Stick/dsh-workspace.git`（SSH）
- 主分支：`main`，已配置 SSH key（Windows OpenSSH）
- 提交前先 `git pull --rebase`，保持线性历史

## 目录说明

| 目录 | 内容 |
|---|---|
| `ai-video-prompts/` | AI 视频 / 漫剧提示词库：`docs/` 方法论文档、`prompts/` 分类提示词、`templates/` 模板、`projects/` 具体项目、`characters/` 角色提示词 |
| `dsh-bundles/` | DeepSeek Harness 本地插件（Trae MCP 接入等） |

## Git 规范

- 提交信息用中文，前缀：`feat:` / `fix:` / `docs:` / `chore:` / `refactor:`
- 一次提交只做一件事，不把无关改动混在一起
- 不 `force push` `main`
- 不提交：密钥/令牌、`_work/`、临时文件、大于 50MB 的文件
- 提交前自检：`git status`、`git diff --check`，确认没有误改

## 内容规范

- 提示词以中文为主，重要内容附英文版
- 漫剧相关默认：竖屏 9:16、24fps、Seedance 2.5 优先、角色锚点编号（C1/C2、P1、S1、STYLE-x）
- 文档之间保持链接有效，新增文件要更新对应 README

## 协作边界

- 不擅自修改仓库外的文件（如 `D:\素材`），需要引用时先询问
- 不删除已有文件内容，除非用户明确要求
- 生成内容不编造无法验证的数据（价格、效果率等需标注占位）

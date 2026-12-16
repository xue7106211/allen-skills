# OpenCode Commands

`commands/` 存放 [OpenCode](https://opencode.ai/docs/commands/) 自定义 slash command 的 Markdown 提示词，随本仓版本管理，**不是** Agent Skill（不要在该目录放 `SKILL.md`）。

说明文档放在本文件（`docs/opencode-commands.md`），而不是 `commands/` 内：OpenCode 会发现目录下每一个 `.md`，若把 README 放进去会多出假命令 `/README`。

## 命名规则

- 每个 `.md` 文件对应一条命令，文件名（去掉扩展名）即命令名。例如 `code-review.md` → `/code-review`。
- 子目录形成命名空间：`team/review.md` → `/team/review`。

## Frontmatter 与占位符

可选 YAML frontmatter（正文是提示词模板，不要把 `template` 写进 frontmatter）：

| 字段 | 说明 |
|---|---|
| `description` | 命令列表与发现时展示的说明 |
| `agent` | 运行时选用的 agent |
| `model` | 模型覆盖（`provider/model` 或带 `#variant`） |
| `subagent` | `true` 在后台子会话运行；`false` 强制当前会话 |

正文占位符：

- `$ARGUMENTS`：完整参数字符串
- `$1`、`$2`、…：按位置解析的参数（引号可把多词合成一段）

## 本机 symlink 安装

OpenCode 从 `~/.config/opencode/commands/` 加载全局命令。若该目录已有本地文件，先挪进本仓对应路径，再链过去：

```bash
# 若 ~/.config/opencode/commands 已存在且非 symlink，先把其中的 .md 迁入本仓 commands/，再删除或改名旧目录
ln -s ~/allen-skills/commands ~/.config/opencode/commands
```

若本仓克隆路径不同，把 `~/allen-skills` 换成实际路径。项目级命令也可放在某个仓库的 `.opencode/commands/`；本仓这份面向「跨项目共用」的全局命令。

官方文档：<https://opencode.ai/docs/commands/>

## 安全

**切勿**在 command 文件中写入 API key、token、密码或其他密钥；提示词会进会话与版本库历史。

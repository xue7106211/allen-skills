# Commands（OpenCode + Cursor）

`commands/` 存放自定义 slash command 提示词，随本仓版本管理，**不是** Agent Skill（不要在该目录放 `SKILL.md`）。同一份 Markdown 可同步到 OpenCode 与 Cursor。

说明文档放在本文件，而不是 `commands/` 内：OpenCode 会发现目录下每一个 `.md`，若把 README 放进去会多出假命令 `/README`。

| 工具 | 全局目录 | 本仓调用名 | 官方说明 |
|---|---|---|---|
| [OpenCode](https://opencode.ai/docs/commands/) | `~/.config/opencode/commands/` | `/c/code-review`（保留子目录） | [Commands](https://opencode.ai/docs/commands/)（[#json](https://opencode.ai/docs/commands/#json) / [Fields](https://opencode.ai/docs/commands/#fields)） |
| Cursor / Grok Build | `~/.cursor/commands/` | `/c-code-review`（扁平 `c-…`，打 `/c` 可筛） | [Changelog 1.6](https://cursor.com/changelog/1-6)（Agent 输入框键入 `/`） |

差异（写模板时要知道）：

- OpenCode：支持 `$ARGUMENTS` / `$1`…，以及 frontmatter 的 `agent` / `model` / `subagent`。
- Cursor：命令是整段 Markdown 插入对话；**文档未提供** `$ARGUMENTS` 展开。本仓模板保留 `$ARGUMENTS` 给 OpenCode，并注明若未展开则以「命令后同条消息里的文字」为准。
- Cursor 正把部分工作迁向 Skills（`disable-model-invocation: true` 可模拟「仅手动 / 调用」）；本仓仍用 commands 文件，便于与 OpenCode 共用一份源。

## 命名与发现

- **本仓约定**：源文件在 `commands/c/`；OpenCode → `/c/...`，Cursor → `/c-...`。
- OpenCode：仅发现 `.md`；子目录即命名空间（`c/code-review.md` → `/c/code-review`）。也可写在项目 `.opencode/commands/`。
- Cursor：项目级 `.cursor/commands/`，个人级 `~/.cursor/commands/`；本仓同步到个人级。扁平文件名即命令名。

## 本仓命令

| 文件 | OpenCode | Cursor | 说明 |
|---|---|---|---|
| `commands/c/clarify-options.md` | `/c/clarify-options` | `/c-clarify-options` | 先问清偏好，再给出 3 版方案 |
| `commands/c/code-review.md` | `/c/code-review` | `/c-code-review` | 用中文审查代码，聚焦缺陷与可改进点 |
| `commands/c/restate-goal.md` | `/c/restate-goal` | `/c-restate-goal` | 用自己的话复述我的目标与要解决的问题 |

## 撰写规格（对齐 OpenCode Fields / JSON）

OpenCode 支持两种等价定义方式：

1. **Markdown（本仓采用）**：YAML frontmatter 放元数据；**正文 trimmed 后即 `template`**。
2. **JSON / JSONC**：在配置的 `commands` 下声明；**必须有 `template` 字段**。

Markdown 与 JSON 接受同一套字段，唯一差别是：**Markdown 禁止把 `template` 写进 frontmatter**——正文就是模板。

| 字段 | 是否必需 | 行为 |
|---|---|---|
| `template` | **仅 JSON 必需** | 提示词模板。Markdown 用正文提供，勿写入 frontmatter。 |
| `description` | 否 | 命令列表与发现时展示的说明。 |
| `agent` | 否 | 运行时选用的 agent。 |
| `model` | 否 | 模型覆盖，格式 `provider/model` 或 `provider/model#variant`。 |
| `subagent` | 否 | `true`：后台子会话；`false`：强制当前会话；省略则按 agent 的 `mode`。 |
| `subtask` | 否 | **已弃用**，`subagent` 的别名；两者皆有时以 `subagent` 为准。本仓新命令不要写 `subtask`。 |

### Markdown 示例（推荐形态）

```markdown
---
description: Review code for correctness
---

Review $ARGUMENTS. Report bugs first.
```

等价 JSON（[#json](https://opencode.ai/docs/commands/#json)）：

```json
{
  "$schema": "https://opencode.ai/config.json",
  "commands": {
    "review": {
      "description": "Review code for correctness",
      "template": "Review $ARGUMENTS. Report bugs first."
    }
  }
}
```

### 占位符与参数

- `$ARGUMENTS`：完整参数字符串（原样）。
- `$1`、`$2`、…：按位置解析；引号可把多词合成一段；最高编号的占位符会吃掉「该位及之后全部」；缺省位为空字符串。
- 模板中**没有** `$ARGUMENTS` / `$1`… 时：非空参数会追加在正文后空一行（fallback）。
- 存储的模板**不会**展开 `@path`；附件请在调用时通过 composer 附加。

### 正文（template）撰写约定

- 正文 = 提交给模型的用户提示词模板；保持可直接当作 JSON `template` 字符串阅读。
- 优先短模板 + `$ARGUMENTS`（或 `$1`/`$2`）；需要结构化输出时用简短条目，避免把元数据写进正文。
- `description` 只放 frontmatter，用一句话说明「列表里看到什么」。
- 默认不写 `agent` / `model` / `subagent`，除非该命令明确需要固定 agent、模型或后台子会话。
- 需要插入 shell 输出时用 `` !`command` ``（先展开占位符再执行）；勿把不信任参数塞进 shell 块。本仓全局命令慎用。
- **切勿**写入 API key、token、密码或其他密钥。

## 同步到本机（OpenCode + Cursor）

本仓是权威来源。用脚本把每个 `.md` **分别**链到两个全局目录（不整目录替换，本地独有文件保留）：

```bash
# 在本仓根目录执行（或先 export REPO=~/allen-skills）
bash scripts/sync-commands.sh
```

效果：

- OpenCode：`~/.config/opencode/commands/c/code-review.md` → `/c/code-review`
- Cursor：`~/.cursor/commands/c-code-review.md` → `/c-code-review`

若曾用旧的 `/a/...` 或顶层文件名，删掉对应陈旧 symlink 以免混淆。

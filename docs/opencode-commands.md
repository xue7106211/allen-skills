# OpenCode Commands

`commands/` 存放 [OpenCode](https://opencode.ai/docs/commands/) 自定义 slash command，随本仓版本管理，**不是** Agent Skill（不要在该目录放 `SKILL.md`）。

说明文档放在本文件，而不是 `commands/` 内：OpenCode 会发现目录下每一个 `.md`，若把 README 放进去会多出假命令 `/README`。

官方文档：<https://opencode.ai/docs/commands/>（字段与 JSON 形态见 [#json](https://opencode.ai/docs/commands/#json) / [Fields](https://opencode.ai/docs/commands/#fields)）。

## 命名与发现

- 仅发现 `.md` 文件；文件名（去掉扩展名）即命令名。例如 `code-review.md` → `/code-review`。
- 子目录形成命名空间：`team/review.md` → `/team/review`。
- **本仓约定**：所有命令放在 `commands/a/` 下，统一快捷前缀 `/a/...`（打 `/a` 即可筛出本仓命令）。
- 全局目录：`~/.config/opencode/commands/`；项目目录：`.opencode/commands/`（项目优先于全局）。
- Markdown 与 JSON 配置共用同一 registry；同名后者覆盖前者。

## 本仓命令

| 文件 | 命令 | 说明 |
|---|---|---|
| `commands/a/clarify-options.md` | `/a/clarify-options` | 先问清偏好，再给出 3 版方案 |
| `commands/a/code-review.md` | `/a/code-review` | 用中文审查代码，聚焦缺陷与可改进点 |
| `commands/a/restate-goal.md` | `/a/restate-goal` | 用自己的话复述我的目标与要解决的问题 |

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

## 同步到本地 OpenCode

本仓是这些命令的来源。安装时把本仓每个 `.md` 链到本地 OpenCode 全局目录；不要把本地已有命令迁入本仓，也不要把 `~/.config/opencode/commands` 整目录换成指向本仓的 symlink。

```bash
REPO=~/allen-skills   # 换成你的克隆路径
TARGET=~/.config/opencode/commands
mkdir -p "$TARGET"
# 保留相对路径（含 a/ 前缀命名空间），使 /a/code-review 可用
while IFS= read -r -d '' f; do
  rel="${f#"$REPO"/commands/}"
  mkdir -p "$TARGET/$(dirname "$rel")"
  ln -sfn "$f" "$TARGET/$rel"
done < <(find "$REPO/commands" -type f -name '*.md' -print0)
```

同名路径用本仓版本覆盖；本地独有的 `.md` 保留。若本地仍链着旧的顶层 `code-review.md` 等，可手动删掉以免与 `/a/...` 并存混淆。

项目级命令也可放在某个仓库的 `.opencode/commands/`；本仓这份面向「跨项目共用」的全局命令。

# allen-skills

Allen 的 Agent Skills monorepo。带 `SKILL.md` 的顶层目录是独立 skill，可用 Skills CLI 按需安装。`commands/`、`docs/`、`scripts/` 不是 skill。**本仓是权威来源（canonical source）**；下列 Legacy 独立仓库已迁入本 monorepo，并已在 GitHub 归档。文档索引见 [`docs/index.md`](docs/index.md)。

## Skills

| Directory | Name | 说明 |
|---|---|---|
| `design-clone/` | `design-clone` | 高保真网页复刻（Design DNA + Surface Recon） |
| `sync-repo-docs/` | `sync-repo-docs` | 仓库文档与引用依赖全局同步 |
| `frontend-code-learning/` | `frontend-code-learning` | 设计师转型设计工程师的前端/AI Coding 学习讲解 |
| `repo-code-learning-mentor/` | `repo-code-learning-mentor` | 以真实仓库为教材的学习地图与循序讲解 |
| `writing-weekly-report/` | `writing-weekly-report` | 多源素材整理为本周完成周报（表达契约 + 飞书门闩） |
| `git-commit/` | `git-commit` | 安全分析真实 diff，生成中文 Conventional Commit 并完成本地提交 |
| `obsidian-memory-learning/` | `obsidian-memory-learning` | 用理解、主动回忆与间隔复习学习 Obsidian 知识库 |
| `allen-writing-skill/` | `allen-writing-skill` | 撰写、改写和审查小而可控的 Agent Skill |
| `interface-bts/` | `interface-bts` | 把一次真实 UI 交互画成 A4「幕后」规格海报（时长、曲线、尺寸从运行中的组件读取；vendored from nomanjack/interface-bts） |
| `stageshow/` | `stageshow` | 用 React 做逼真产品 UI 插画/光标动效演示（kit + examples + film 校验；vendored from benjitaylor/skills） |
| `unslop/` | `unslop` | 把 AI 味的 vibecoded UI 改成有自身性格的设计（CC BY 4.0，作者 Damir Sokolovsky；自动同步自 heydamir/unslop） |
| `impeccable/` | `impeccable` | 前端界面设计、评审与打磨（polish / audit / critique 等子命令；Apache 2.0，作者 Paul Bakaus；自动同步自 pbakaus/impeccable） |
| `preflight/` | `preflight` | 上线前扫描项目就绪度（配置、安全、SEO、密钥、CI；MIT，作者 Jon C. Phillips；自动同步自 preflightsh/preflight） |

### Related

- `frontend-code-learning` ↔ `repo-code-learning-mentor`：前者讲概念与机制，后者带你吃透某个具体仓库。

## Install

```bash
# 列出仓库内 skill
npx skills add xue7106211/allen-skills -l

# 安装全部
npx skills add xue7106211/allen-skills --all

# 按需安装
npx skills add xue7106211/allen-skills --skill design-clone sync-repo-docs
npx skills add xue7106211/allen-skills --skill frontend-code-learning repo-code-learning-mentor
npx skills add xue7106211/allen-skills --skill writing-weekly-report git-commit
npx skills add xue7106211/allen-skills --skill obsidian-memory-learning
npx skills add xue7106211/allen-skills --skill allen-writing-skill
npx skills add xue7106211/allen-skills --skill interface-bts
npx skills add xue7106211/allen-skills --skill stageshow
npx skills add xue7106211/allen-skills --skill unslop
npx skills add xue7106211/allen-skills --skill impeccable
npx skills add xue7106211/allen-skills --skill preflight
```

## OpenCode Commands

`commands/` 存放 [OpenCode](https://opencode.ai/docs/commands/) 自定义 slash command 提示词（Markdown），**不是** skill，不会被 `npx skills add` 当作 skill 安装。说明文档在 `docs/opencode-commands.md`，不放进 `commands/`，避免被发现成假命令 `/README`。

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

同名路径用本仓版本覆盖；本地独有的 `.md` 保留。本仓命令统一挂在 `/a/...` 下，见 `docs/opencode-commands.md`。

## 上游同步（Upstream sync）

`upstreams.json` 登记需要跟随上游更新的 vendored skill（仓库、分支、子路径、已同步 commit）。这些目录由脚本整体镜像，**不要在本仓直接修改**，下次同步会覆盖。

- 自动：`.github/workflows/sync-upstream.yml` 每天 09:00（北京时间）检查上游，有变化时开或更新 `chore/sync-upstream` PR，PR 描述附 compare 链接。也可在 Actions 页手动触发。
- 手动：`bash scripts/sync-upstream.sh [skill ...]`，依赖 `git`、`jq`、`rsync`。
- 新增条目：在 `upstreams.json` 加一项后运行脚本，并在上方 Skills 表登记。
- 结构检查脚本是 `scripts/check-structure.sh`。CI（`.github/workflows/ci.yml`）在 Ubuntu 上运行它（`main` 的 push 与 pull request）；上游同步 workflow 开 PR 前也会跑同一检查。脚本使用 `mapfile`，需要 Bash 4+；macOS 自带的 Bash 3.2 跑不了。根目录没有 `package.json`，因此没有 npm test / lint / build。

## Legacy 仓库迁移

下列独立仓库**已迁入本 monorepo**，并已在 GitHub **归档（archived）**。请勿再向旧仓提交；安装与更新一律以本仓为准。

| Legacy 仓库 | 状态 | 本 monorepo 中的位置 |
|---|---|---|
| [design-clone](https://github.com/xue7106211/design-clone) | 已迁移并归档 | `design-clone/` |
| [sync-repo-docs](https://github.com/xue7106211/sync-repo-docs) | 已迁移并归档 | `sync-repo-docs/` |
| [skill-learn-repo](https://github.com/xue7106211/skill-learn-repo) | 已迁移并归档 | `repo-code-learning-mentor/`（目录名与 skill `name` 对齐） |

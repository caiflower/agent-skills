# agent-skills

个人维护的跨 Agent 通用 Skills 合集，遵循开放 [Agent Skills](https://agentskills.io/) 规范，兼容 Antigravity、Claude Code、Codex、Cursor、Gemini CLI 等工具。

## 目录结构

```text
agent-skills/
├── README.md
├── scripts/
│   └── install-local.sh       # 本地开发/多机同步用：一键软链到各 Agent 全局目录
└── skills/
    └── exec-report/
        ├── SKILL.md           # 向上汇报文档编写与精简规范
        └── references/
            └── templates.md   # 4 类汇报场景模板
```

## Skill 清单

| 名称 | 说明 |
| :--- | :--- |
| [`exec-report`](./skills/exec-report/SKILL.md) | 面向老板/管理层的汇报文档编写与精简（结论先行、结果导向、裁剪排查过程、支持故障/进展/方案/极简 4 类模板） |

## 安装方式

### 方式一：通过 `skills` CLI 从 GitHub 安装（推荐，跨机器）

```bash
npx skills add <your-github-username>/agent-skills
```

### 方式二：本地仓库软链（适合本地开发调试）

```bash
./scripts/install-local.sh
```

脚本会将 `skills/*` 软链到 `~/.agents/skills/`，并同步软链到 `~/.claude/skills/` 和 `~/.codex/skills/`，修改本地仓库即时生效。

## 新增 Skill

在 `skills/<skill-name>/` 下新建 `SKILL.md`（包含 `name` 和 `description` 的 YAML frontmatter），重新运行 `./scripts/install-local.sh` 即可在所有本地 Agent 中生效。
